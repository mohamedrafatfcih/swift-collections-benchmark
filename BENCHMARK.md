# SwiftMiner benchmark on Swift Collections

**Enhanced evaluation · 14 December 2026**

SwiftMiner detected **132 of 140** refactorings in Swift Collections 1.1.6. Across the 14 targeted types, recall was **94.29%**, precision was **99.25%** and F1 was **96.70%**.

[Summary](SWIFTMINER_RESULTS_SUMMARY.md) · [140 case results](BENCHMARK_CASES.csv) · [Metrics by type](Evaluation/metrics.csv) · [Finding review](Evaluation/findings.csv)

## Results by refactoring type

Each type has ten expected cases. The baseline column gives the number of true positives (TP) in the replay. The other columns describe the enhanced build. FP counts false positives and FN counts missed cases.

| Refactoring type | Baseline TP | Enhanced TP | FP | FN | Precision | Recall | F1 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `addDataType` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `extractFunction` | 3 | 10 | 0 | 0 | 100% | 100% | 100% |
| `extractType` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `fileRename` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `functionRename` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `inlineFunction` | 0 | 5 | 0 | 5 | 100% | 50% | 66.67% |
| `moveFunction` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `moveStruct` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `nameReplacement` | 9 | 9 | 1 | 1 | 90% | 90% | 90% |
| `refactorToTypeExtension` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `removeDataType` | 8 | 8 | 0 | 2 | 100% | 80% | 88.89% |
| `renameParameter` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `renameTypeAlias` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| `structRename` | 10 | 10 | 0 | 0 | 100% | 100% | 100% |
| **All 140 cases** | **120** | **132** | **1** | **8** | **99.25%** | **94.29%** | **96.70%** |

The enhanced detector recovered **7 extractions** and **5 inlinings** without losing any baseline matches. All 120 cases for the other types produced identical findings across builds after sorting. [How the detector changed](ExtractionInliningFollowup.md)

The [first evaluation](https://github.com/mohamedrafatfcih/swift-collections-benchmark/blob/9635b5e928a12f167f92a6593f01d0fbf4eb4e72/BENCHMARK.md) recorded 119 matches. SC-023 failed during that run and succeeded with both builds on replay. The detector changes account for **12 additional matches** relative to the replay baseline, a gain of **8.57 percentage points** calculated from the unrounded counts.

## Missed cases and false positives

| Type | Cases | What the detector missed |
| --- | --- | --- |
| `inlineFunction` | SC-002, SC-003, SC-007, SC-009, SC-010 | Calls in a closure, through an inferred receiver, across a split tuple binding, in a subscript accessor, or through an alias outside the changed files. |
| `removeDataType` | SC-027, SC-030 | The annotations on `value: Value` and `maybeOffset: Int?` were removed. |
| `nameReplacement` | SC-080 | The local binding `copied` became `copiedValue`. |

SC-007 split `(iterator, value)` into two bindings with the same names. SwiftMiner reported a rename to `iterator`. This counts as a false positive for `nameReplacement` and a missed `inlineFunction`. SC-080 is the separate missed rename.

## How the scores were calculated

The benchmark uses one intended refactoring per case. Both builds completed all 140 published parent and commit pairs. Each match requires the expected type, source path and affected entity. File renames require both paths. A case contributes at most one TP. Additional predictions of any of the 14 types count toward FP for the type predicted, even in cases targeting a different type.

- **Recall** is 132 / 140 = 94.29%.
- **Precision** is 132 / (132 + 1) = 99.25%.
- **Micro F1** is 264 / (264 + 1 + 8) = 96.70%.

Both builds produced zero findings on ten regenerated comment and whitespace controls. These controls use SC-001 through SC-010 parent snapshots and are separate from the 140 cases. The original control commits were absent from the published manifest.

### Precision across all emitted findings

| Build | Matched targets | Confirmed secondary | False positives | Unresolved | Total | Precision |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Baseline replay | 120 | 270 | 58 | 1 | 449 | 86.86–87.08% |
| Enhanced | 132 | 236 | 57 | 1 | 426 | **86.38–86.62%** |

A secondary finding describes a real additional edit, such as an added extension. A member that moved into an extension of the same type still exists, so a reported removal counts as a false positive. The enhanced build groups more edits into single refactorings. It emitted 34 fewer correct secondary findings and one fewer false positive. This explains why precision over all findings fell slightly while targeted precision rose.

The ambiguous finding in SC-007 maps `startFind(start)` to `bucketIterator(startingAt: start)`, which supplies only part of the old tuple. Counting it as incorrect gives 368/426. Counting it as correct gives 369/426. The [finding review](Evaluation/findings.csv) groups findings by case, emitted label and verdict. It carries forward previous review decisions for matching payloads after excluding source offsets and records the decisions for the remaining findings. These bounds reflect one unresolved judgment. Secondary changes lack exhaustive ground truth for recall or F1.

## Reading the data

- Case IDs `SC-001` through `SC-100` cover the original 100 cases across 10 refactoring types. IDs `EX-001` through `EX-040` cover the 40 expansion cases across four additional types. Both groups use the same scoring rules.
- [BENCHMARK_CASES.csv](BENCHMARK_CASES.csv) gives the enhanced result in `enhanced_status` and the paired baseline result in `baseline_status`. The replay scores `published_commit` against `published_parent`, so `scored_commit` equals `published_commit`. The first evaluation’s hash is retained in `original_scored_commit`.
- The target fields `path`, `entity` and `detail` identify the file and helper for extraction or inlining, the old and new names for renames, or the variable and annotation for type changes. File renames and moves use the old and new paths, with the moved symbol in `detail`. Extension and type extraction cases use the destination path, type and member.
- [Per-case comparison](Benchmarks/extraction-inlining-followup.csv) gives counts from both builds. `target_fp` is the subset of `false_positive` within the 14 tested types. The matching, secondary, false-positive and unresolved counts sum to the total emitted for each build.
- [Metrics](Evaluation/metrics.csv) lists both builds by type. Precision is undefined if a build emitted no predictions of a type.

## Reproducing the evaluation

Use a full checkout of this branch with its Git history, Python 3.9 or later, Git and both SwiftMiner executables. From the repository root run

```sh
python3 Evaluation/replay.py --baseline /path/to/baseline/swift-miner --enhanced /path/to/enhanced/swift-miner
```

The [replay script](Evaluation/replay.py) checks the parent hashes and materializes only changed Swift files, preserving renamed paths. It compares case results, counts by emitted label and controls with the saved evaluation. The secondary verdicts require source review. The script checks counts and cannot independently adjudicate them.

The baseline uses SwiftMiner revision `8667253311697eb042091e3e17abd1151fee8e3e`. The enhanced executable came from the local working tree with the [extraction and inlining changes](ExtractionInliningFollowup.md) applied to that revision. Both builds used Swift 6.4.2 on macOS. The enhanced source had no separate commit at evaluation time.

| SwiftMiner executable | SHA-256 |
| --- | --- |
| Baseline | `74d19251c819137dba54407a9a39872a593782acae5e1148f2f72cee87f2e296` |
| Enhanced | `a0d2a20b12f99ebdf5b4c605ca8754405d495118425b3292ea29bd5291b5d421` |

## Scope

This research fork uses [Swift Collections 1.1.6](https://github.com/apple/swift-collections/tree/1.1.6). The benchmark covers 14 of 160 catalog types (8.75%) in one project. The `moveFunction` and `extractType` groups depend on an unscored preparation commit that placed arithmetic in internal types. The upstream source and attribution are retained under the [Apache License 2.0 with the Runtime Library Exception](LICENSE.txt).
