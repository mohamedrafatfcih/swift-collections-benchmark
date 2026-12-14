# Extraction and inlining follow-up

Validated on 14 December 2026 against baseline SwiftMiner revision
`8667253311697eb042091e3e17abd1151fee8e3e`.

## Results

| Type | Fresh baseline | Updated miner | Follow-up target |
| --- | ---: | ---: | ---: |
| `extractFunction` | 3/10 | **10/10** | 5/10 |
| `inlineFunction` | 0/10 | **5/10** | 5/10 |

Extraction/inlining matches require the published case pair, expected type, and
expected helper name. Each successful case emits one matching finding.
The three previous extraction hits, SC-013 through SC-015, remain detected.

All 140 published case pairs were replayed with both executables. The other 120
cases have identical complete findings after ignoring output ordering. There are
120 cases with an expected-type finding in the fresh baseline and 132 in the
updated miner. Total emitted findings decrease from 449 to 426 as explained body
edits and helper additions/removals are consumed by extraction/inlining.
These counts do not constitute a new precision audit of all emitted findings.

The published report gives 119/140 for its earlier run. The fresh baseline here
processes SC-023 successfully, giving 120/140; this difference also occurs without
the patch and is not credited to these changes.

See [per-case results](Benchmarks/extraction-inlining-followup.csv), the public
[benchmark description](https://github.com/mohamedrafatfcih/swift-collections-benchmark/blob/swiftminer-benchmark/BENCHMARK.md), and
[published manifest](https://github.com/mohamedrafatfcih/swift-collections-benchmark/blob/swiftminer-benchmark/BENCHMARK_CASES.csv).

## Implementation

- Add a version-level pass before local declaration detection. It resolves helpers
  across files and extension blocks by owner, argument labels, and arity, with
  available file-level type aliases and explicitly typed receivers.
- Expand candidate calls using SwiftSyntax and require agreement with the entire
  changed caller body. This handles expression-only and call-name-only extraction,
  explicit/implicit returns, initializers, assignments, and nested call sites.
- Handle the exact `if condition { return a }; return b` to ternary rewrite.
- Reject ambiguous overloads, unrelated bodies, inaccessible file-scoped helpers,
  unknown receivers, and parameter substitutions that need shadowing analysis.
- Resolve all affected callers before consuming an accepted helper, and suppress
  the body edits fully explained by the transformation.
- Tighten the existing local helper lookup to check labels, arity, and ambiguity.

The comparison deliberately requires concrete matching syntax. It does not perform
general type inference or establish semantic equivalence of arbitrary expressions.

## Inlining cases

| Case | Helper | Result / remaining evidence |
| --- | --- | --- |
| SC-001 | `rightChild` | Detected: typed receiver, member qualification, and `Self` result. |
| SC-002 | `_emptySuffix` | Missed: call is inside a closure whose shorthand receiver becomes a named receiver. Closure bodies are skipped by this pass. |
| SC-003 | `findNext` | Missed: receiver comes from a tuple binding; its type is inferred rather than explicitly declared. |
| SC-004 | `firstNode` | Detected: terminal result becomes a variable initializer. |
| SC-005 | `_growCapacity` | Detected: return branches become a ternary. |
| SC-006 | `descendToLeftMostItem` | Detected in the changed function, including both nested call sites. Computed-property callers with inferred receiver types remain outside this pass. |
| SC-007 | `startFind` | Missed: tuple result is split into separate variable bindings. |
| SC-008 | `lastNode` | Detected: helper prefix and terminal result become statements plus an initializer. |
| SC-009 | `_finalizeModify` | Missed: affected call is in a subscript's `_modify` accessor, outside the parsed getter and function caller pool. |
| SC-010 | `debugLoadFactor` | Missed: the alias connecting the two extension owners is in an unchanged file outside the analyzed source set. Injecting that alias into an analyzed file makes the interpolation case detect. |

## Validation and replay

- All **170 tests** pass, including **13 new regression tests** and the existing
  extraction/inlining catalog fixtures.
- Ten regenerated comment/whitespace controls produce **zero findings** with both
  builds. The original ten control commits were not included in the published
  manifest; these are replacement controls, not a replay of those exact commits.
- All 140 published parent/commit pairs complete without a mining error.
- Input reconstruction used published changed Swift files and exact reverse
  patches. All 226 resulting changed-file blobs were verified against their Git
  blob hashes. Renamed paths were preserved.
- Extracted/inlined helper names were checked against the functions introduced or
  removed in each published patch. Other types were checked for expected-type
  presence and compared against the baseline's complete findings.

For a case in the CSV, materialize its changed Swift files at `published_parent`
and `published_commit` into separate directories, preserving repository-relative
paths, then run each executable with:

```sh
swift-miner directories /path/to/before /path/to/after --output result.json
```

Tests were run using the installed Xcode toolchain, Swift 6.4.2, and SwiftPM's
native build system. Build caches were redirected to writable temporary paths in
the restricted execution environment.
