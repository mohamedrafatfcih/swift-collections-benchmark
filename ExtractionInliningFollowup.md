# Function extraction and inlining

The enhanced SwiftMiner build found **15 of 20** intended refactorings in these two groups. It detected all ten extractions and five inlinings. Each match identified the expected helper in its source file exactly once.

[Full evaluation](BENCHMARK.md) · [Case manifest](BENCHMARK_CASES.csv) · [Comparison CSV](Benchmarks/extraction-inlining-followup.csv)

![Extraction retained 3 matches and recovered 7. Inlining recovered 5 and missed 5.](Evaluation/function-cases.svg)

| Type | Baseline | Enhanced | Goal | Precision | Recall | F1 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `extractFunction` | 3/10 | 10/10 | 5/10 | 100% | 100% | 100% |
| `inlineFunction` | 0/10 | 5/10 | 5/10 | 100% | 50% | 66.67% |

## What changed in SwiftMiner

SwiftMiner now resolves helper calls before comparing declarations locally. It checks the owner, argument labels and argument count across files and extension blocks. It also uses type aliases visible in the changed files and explicit receiver types.

The detector expands candidate calls with SwiftSyntax and compares the entire changed caller body. This handles expression-only extractions, explicit and implicit returns, assignments, initializers, nested calls and a specific two-return rewrite to a conditional expression. When the transformation explains the body edits, SwiftMiner suppresses the individual edits and reports the refactoring.

The detector checks all affected callers before consuming a helper. It rejects ambiguous overloads, inaccessible helpers, unresolved receivers and substitutions that would require shadowing analysis. Syntax matching alone cannot establish semantic equivalence for arbitrary code.

## Extraction cases

| Case | Helper | Baseline | Enhanced |
| --- | --- | --- | --- |
| SC-011 | `hasDataBelowImplementation` | Missed | Detected |
| SC-012 | `_isReachableImplementation` | Missed | Detected |
| SC-013 | `advanceToNextUnoccupiedBucketImplementation` | Detected | Detected |
| SC-014 | `grandParentImplementation` | Detected | Detected |
| SC-015 | `ascendImplementation` | Detected | Detected |
| SC-016 | `idealBucketImplementation` | Missed | Detected |
| SC-017 | `hasFreeSpaceImplementation` | Missed | Detected |
| SC-018 | `firstGrandchildImplementation` | Missed | Detected |
| SC-019 | `lastGrandchildImplementation` | Missed | Detected |
| SC-020 | `childBucketImplementation` | Missed | Detected |

## Inlining cases

| Case | Helper | Baseline | Enhanced | Evidence |
| --- | --- | --- | --- | --- |
| SC-001 | `rightChild` | Missed | Detected | The explicit receiver type and the `Self` result identify the helper. |
| SC-002 | `_emptySuffix` | Missed | Missed | The call is inside a closure that changes from a shorthand argument to a named parameter. The detector skips closure bodies. |
| SC-003 | `findNext` | Missed | Missed | The iterator comes from a tuple binding with an inferred type. |
| SC-004 | `firstNode` | Missed | Detected | The helper’s return value becomes a variable initializer. |
| SC-005 | `_growCapacity` | Missed | Detected | Two return branches become a conditional expression. |
| SC-006 | `descendToLeftMostItem` | Missed | Detected | The detector matched both nested calls in the changed function. Two computed properties still produce separate statement edits. |
| SC-007 | `startFind` | Missed | Missed | The tuple result splits into separate variable bindings. |
| SC-008 | `lastNode` | Missed | Detected | The helper’s assertion moves into the caller and its return value becomes an initializer. |
| SC-009 | `_finalizeModify` | Missed | Missed | The call is in a subscript’s `_modify` accessor, outside the analyzed callers. |
| SC-010 | `debugLoadFactor` | Missed | Missed | The alias connecting the extension owners is in an unchanged file outside the snapshot. |

## Validation

Across the [140 published cases](BENCHMARK_CASES.csv), matches rose from 120 to 132. None of the 120 cases outside extraction and inlining changed its findings. The enhanced build emitted 426 findings, down from 449. Both builds processed every case and produced zero findings on ten regenerated comment and whitespace controls.

The SwiftMiner test run passed 170 tests, including 13 new regression tests. The benchmark replay checked 226 changed Swift file blobs against the published Git hashes, preserved renamed paths and matched the target entities against the original case manifests. See [scoring and reproduction details](BENCHMARK.md#reproducing-the-evaluation).
