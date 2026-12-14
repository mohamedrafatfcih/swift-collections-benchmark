"""Replay SwiftMiner's published Swift Collections cases with two supplied CLIs."""
import argparse
import csv
import json
import re
import subprocess
import tempfile
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
TYPES = {
    "Add datatype refactoring.": "addDataType",
    "Extract function refactoring": "extractFunction",
    "Extract Type Refactoring": "extractType",
    "Rename File Refactoring": "fileRename",
    "Rename Function Refactoring": "functionRename",
    "Inline function refactoring": "inlineFunction",
    "Move Function Refactoring": "moveFunction",
    "Move Struct Refactoring": "moveStruct",
    "Name replacement refactoring.": "nameReplacement",
    "Refactor To Type Extension": "refactorToTypeExtension",
    "Remove datatype refactoring": "removeDataType",
    "Rename Parameter Refactoring": "renameParameter",
    "Rename Type Alias Refactoring": "renameTypeAlias",
    "Rename Struct Refactoring": "structRename",
}


def path(item):
    return item["locationInfo"]["filePath"]


def matches(finding, target):
    kind = target["refactoring_type"]
    if TYPES.get(finding["type"]) != kind:
        return False
    file, entity, detail = (target[k] for k in ("path", "entity", "detail"))
    if kind == "fileRename":
        return (finding["old_file"], finding["current_file"]) == (file, entity)
    if kind in ("inlineFunction", "extractFunction"):
        key = "oldContent" if kind == "inlineFunction" else "extracted_element"
        helper = finding[key]
        return (path(helper), helper["name"]) == (file, entity)
    if kind in ("refactorToTypeExtension", "extractType"):
        if kind == "extractType":
            owner = next(iter(finding["extractedType"].values()))["_0"]
            owner_name = owner["name"]
        else:
            owner = finding["currentContent"]
            owner_name = owner["dataType"]["name"]
        members = finding["movedFunctionNames"] + finding["movedVariableNames"]
        return (path(owner), owner_name) == (file, entity) and detail in members
    if kind in ("addDataType", "removeDataType"):
        side = "current" if kind == "addDataType" else "old"
        parent = finding[side + "Parent"]
        return (path(parent), parent["name"], finding[side + "Content"]["name"]) == (file, entity, detail)
    old, new = finding["oldContent"], finding["currentContent"]
    if kind in ("moveFunction", "moveStruct"):
        return (path(old), path(new), old["name"], new["name"]) == (file, entity, detail, detail)
    if kind == "nameReplacement":
        return (path(finding["oldParent"]), old, new) == (file, entity, detail)
    return (path(old), path(new), old["name"], new["name"]) == (file, file, entity, detail)


def score(findings, target):
    targeted = [f for f in findings if f["type"] in TYPES]
    hit = int(any(matches(f, target) for f in targeted))
    return hit, len(targeted) - hit, len(findings)


def git(*args):
    return subprocess.check_output(["git", "-C", str(REPO), *args])


def materialize(row, folder):
    parent, commit = row["published_parent"], row["published_commit"]
    if not all(re.fullmatch(r"[a-f0-9]{40}", oid) for oid in (parent, commit)):
        raise ValueError("Expect full Git object IDs")
    if git("rev-parse", commit + "^").decode().strip() != parent:
        raise ValueError(f"Unexpected parent for {row['case']}")
    # Disabling rename detection gives the union of old and new paths.
    paths = git("diff", "--no-renames", "--name-only", "-z", parent, commit, "--", "*.swift")
    paths = [p.decode() for p in paths.split(b"\0") if p]
    if not paths:
        raise ValueError(f"No changed Swift files for {row['case']}")
    for side, revision in [("before", parent), ("after", commit)]:
        directory = folder / side
        directory.mkdir()
        present = git("ls-tree", "-r", "--name-only", "-z", revision, "--", *paths)
        for raw in present.split(b"\0"):
            if not raw:
                continue
            name = raw.decode()
            if Path(name).is_absolute() or ".." in Path(name).parts:
                raise ValueError(f"Unexpected snapshot path {name}")
            destination = directory / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(git("show", revision + ":" + name))


def mine(binary, folder, output):
    subprocess.run([binary, "directories", folder / "before", folder / "after",
                    "--output", output], check=True, timeout=60)
    return json.loads(output.read_text(encoding="utf-8"))["refactorings"]


def canonical(findings):
    return sorted(json.dumps(f, sort_keys=True) for f in findings)


def read_csv(file):
    with file.open(encoding="utf-8", newline="") as stream:
        return list(csv.DictReader(stream))


def inputs():
    cases = read_csv(REPO / "BENCHMARK_CASES.csv")
    comparison = read_csv(REPO / "Benchmarks" / "extraction-inlining-followup.csv")
    expected_ids = {f"{prefix}-{n:03d}" for prefix, size in [("SC", 100), ("EX", 40)]
                    for n in range(1, size + 1)}
    for data in (cases, comparison):
        if len(data) != 140 or {row["case"] for row in data} != expected_ids:
            raise ValueError("Expected 140 distinct cases")
    if Counter(c["refactoring_type"] for c in cases) != Counter({t: 10 for t in TYPES.values()}):
        raise ValueError("Expected ten cases for each of the 14 types")
    comparisons = {row["case"]: row for row in comparison}
    for row in cases:
        other = comparisons[row["case"]]
        if any(row[k] != other[k] for k in ("refactoring_type", "published_parent", "published_commit")):
            raise ValueError(f"Case mismatch for {row['case']}")
        if row["scored_commit"] != row["published_commit"]:
            raise ValueError(f"Incorrect scored revision for {row['case']}")
    return cases, comparisons


def check_controls(folder, binaries, case, differences):
    # Both directories now contain the parent, apart from a comment and a blank line.
    for file in (folder / "after").rglob("*.swift"):
        source = folder / "before" / file.relative_to(folder / "after")
        file.write_bytes(b"// Negative control: comment and whitespace only\n\n" + source.read_bytes())
    for label, binary in binaries.items():
        control = mine(binary, folder, folder / (label + "-control.json"))
        if control:
            differences.append((case, label, "control", len(control)))


def run(args):
    cases, comparisons = inputs()
    binaries = {"baseline": args.baseline.resolve(), "enhanced": args.enhanced.resolve()}
    totals = {label: Counter() for label in binaries}
    audit = defaultdict(Counter)
    for entry in read_csv(HERE / "findings.csv"):
        for label in binaries:
            audit[entry["case"], label][entry["finding_type"]] += int(entry[label + "_count"])
    differences = []
    for row in cases:
        case = row["case"]
        comparison = comparisons[case]
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            materialize(row, folder)
            outputs = []
            for label, binary in binaries.items():
                findings = mine(binary, folder, folder / (label + ".json"))
                outputs.append(canonical(findings))
                hit, fp, count = score(findings, row)
                totals[label].update(tp=hit, fp=fp, findings=count)
                prefix = "baseline" if label == "baseline" else "updated"
                status = row["baseline_status" if label == "baseline" else "enhanced_status"]
                if status != ("detected" if hit else "missed"):
                    differences.append((case, label, "status", status, hit))
                measured = hit, fp, count
                expected = tuple(int(comparison[prefix + "_" + k]) for k in
                                 ("matching_findings", "target_fp", "total_findings"))
                if measured != expected:
                    differences.append((case, label, measured, expected))
                if Counter(f["type"] for f in findings) != +audit[case, label]:
                    differences.append((case, label, "finding types changed"))
            if outputs[0] != outputs[1] and row["refactoring_type"] not in ("inlineFunction", "extractFunction"):
                differences.append((case, "other findings changed"))
            if case.startswith("SC-") and 1 <= int(case[3:]) <= 10:
                check_controls(folder, binaries, case, differences)
    for label, counts in totals.items():
        tp, fp = counts["tp"], counts["fp"]
        precision = f"{tp/(tp+fp):.2%}" if tp + fp else "undefined"
        print(f"{label}  TP {tp}  FP {fp}  FN {len(cases)-tp}  "
              f"recall {tp/len(cases):.2%}  precision {precision}  "
              f"F1 {2*tp/(len(cases)+tp+fp):.2%}  findings {counts['findings']}")
    if differences:
        for difference in differences:
            print(*difference)
        raise SystemExit(1)
    print("All 140 paired results and 10 controls agree.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", required=True, type=Path)
    parser.add_argument("--enhanced", required=True, type=Path)
    run(parser.parse_args())
