# SwiftMiner benchmark on Swift Collections

## Extraction and inlining follow-up · 14 December 2026

The updated detector matched **12 additional cases** across the same 140 published parent and commit pairs. It retained every previous match. The gains came from seven extractions and five inlinings.

| Cases with a match | Baseline replay | Updated miner | Change |
| --- | ---: | ---: | ---: |
| `extractFunction` | 3/10 | **10/10** | +7 |
| `inlineFunction` | 0/10 | **5/10** | +5 |
| Other 12 types | 117/120 | 117/120 | 0 |
| **All cases** | **120/140 (85.71%)** | **132/140 (94.29%)** | **+12** |

SwiftMiner now resolves helper calls across files and extensions, expands each candidate call and compares the result with the full changed caller body. It also suppresses edits that the extraction or inlining fully explains. Total findings fell from 449 to 426.

The original evaluation recorded 119 matches. The baseline replay reached 120 because it processed SC-023 successfully after a mining error in the first run. The replay checked the helper name and refactoring type for extraction and inlining, and the expected type for other cases. The precision and F1 scores below apply only to the original evaluation.

[Implementation, validation and remaining misses](ExtractionInliningFollowup.md) · [Per-case comparison](Benchmarks/extraction-inlining-followup.csv) · [Case manifest](BENCHMARK_CASES.csv)

## Original evaluation

[One-page results summary](SWIFTMINER_RESULTS_SUMMARY.md)

This public research fork uses [Swift Collections 1.1.6](https://github.com/apple/swift-collections/tree/1.1.6). Upstream source and attribution are retained under the [Apache License 2.0 with the Runtime Library Exception](LICENSE.txt). Files touched for the benchmark carry a modification notice.

The benchmark consists of 140 behavior-preserving refactoring cases across 14 types. SwiftMiner detected **119 of 140** expected refactorings, giving **85.00% recall**, **99.17% precision**, and **91.54% F1** across the targeted types. Precision across all 448 emitted findings was **86.83–87.05%**, with one unresolved finding. Precision for `inlineFunction` is undefined because there were no predictions of that type.

| SwiftMiner type | Expected | Correct findings | False positives | Recall | Precision |
| --- | ---: | ---: | ---: | ---: | ---: |
| `addDataType` | 10 | 10 | 0 | 100% | 100% |
| `extractFunction` | 10 | 3 | 0 | 30% | 100% |
| `extractType` | 10 | 10 | 0 | 100% | 100% |
| `fileRename` | 10 | 10 | 0 | 100% | 100% |
| `functionRename` | 10 | 10 | 0 | 100% | 100% |
| `inlineFunction` | 10 | 0 | 0 | 0% | — |
| `moveFunction` | 10 | 10 | 0 | 100% | 100% |
| `moveStruct` | 10 | 10 | 0 | 100% | 100% |
| `nameReplacement` | 10 | 9 | 1 | 90% | 90% |
| `refactorToTypeExtension` | 10 | 10 | 0 | 100% | 100% |
| `removeDataType` | 10 | 7 | 0 | 70% | 100% |
| `renameParameter` | 10 | 10 | 0 | 100% | 100% |
| `renameTypeAlias` | 10 | 10 | 0 | 100% | 100% |
| `structRename` | 10 | 10 | 0 | 100% | 100% |
| **Overall (micro-averaged)** | **140** | **119** | **1** | **85.00%** | **99.17%** |

Scores were measured with SwiftMiner revision `8667253311697eb042091e3e17abd1151fee8e3e`. Each published case has the same underlying source edits as its scored counterpart, with file notices added to the publication history. The [case manifest](BENCHMARK_CASES.csv) maps the scored hashes to the published hashes. To inspect a case, diff its published parent and commit. To measure detector performance on this publication history, score only the case pairs in the manifest and rerun SwiftMiner. The reported scores describe the scored commits.
