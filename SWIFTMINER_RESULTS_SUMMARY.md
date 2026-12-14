# SwiftMiner benchmark results

## Extraction and inlining follow-up

The [replay of all 140 cases](BENCHMARK.md) found **132 matches (94.29%)**, up from **120 (85.71%)** with the baseline build. Extraction improved from 3/10 to 10/10 and inlining from 0/10 to 5/10. SC-023 succeeded with both builds after a mining error in the original run. The precision and F1 scores below apply only to that first evaluation.

[Detector changes and remaining misses](ExtractionInliningFollowup.md) · [Per-case comparison](Benchmarks/extraction-inlining-followup.csv)

## Original evaluation

SwiftMiner detected **119 of 140** injected refactorings in Swift Collections 1.1.6. Across the 14 targeted types, it achieved **85.00% recall**, **99.17% precision**, and **91.54% F1**. The benchmark uses one intended refactoring per scored commit and ten cases per type. A detection had to match the commit, refactoring type, and affected source entity.

| Measure | Result |
| --- | ---: |
| Recall | **85.00%** (119/140 expected cases) |
| Precision for targeted types | **99.17%** (119/120 emitted findings of those types) |
| F1 for targeted types | **91.54%** (micro-averaged) |
| Precision across all emitted findings | **86.83–87.05%** (389 confirmed correct, 58 false positives, 1 unresolved out of 448) |
| Catalog coverage | **8.75%** (14/160 types tested) |
| Types with at least one correct detection | **13/14** |
| Commits with a mining record | **99.29%** (139/140) |
| Negative controls with any finding | **0/10** |

### Results by refactoring type

| Type | Detected | Precision | Recall | F1 |
| --- | ---: | ---: | ---: | ---: |
| `addDataType` | 10/10 | 100% | 100% | 100% |
| `extractFunction` | 3/10 | 100% | 30% | 46.15% |
| `extractType` | 10/10 | 100% | 100% | 100% |
| `fileRename` | 10/10 | 100% | 100% | 100% |
| `functionRename` | 10/10 | 100% | 100% | 100% |
| `inlineFunction` | 0/10 | Undefined | 0% | 0% |
| `moveFunction` | 10/10 | 100% | 100% | 100% |
| `moveStruct` | 10/10 | 100% | 100% | 100% |
| `nameReplacement` | 9/10 | 90% | 90% | 90% |
| `refactorToTypeExtension` | 10/10 | 100% | 100% | 100% |
| `removeDataType` | 7/10 | 100% | 70% | 82.35% |
| `renameParameter` | 10/10 | 100% | 100% | 100% |
| `renameTypeAlias` | 10/10 | 100% | 100% | 100% |
| `structRename` | 10/10 | 100% | 100% | 100% |

Of the 21 expected detections without a match, 20 occurred on processed commits and one `removeDataType` case ended in a CLI crash. Precision for `inlineFunction` is undefined because SwiftMiner emitted zero findings of that type. The one false positive among the targeted types was a `nameReplacement` finding on a tuple binding split.

The scores describe controlled edits in one repository using SwiftMiner revision `8667253`. The 10 whitespace and comment controls are separate from the scored cases. Conventional classification accuracy requires an enumerated set of true negatives. The benchmark reports recall as the overall detection rate.

[Benchmark methods and results](BENCHMARK.md) · [Case manifest](BENCHMARK_CASES.csv)
