# SwiftMiner benchmark on Swift Collections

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
