# SwiftMiner results on Swift Collections

SwiftMiner detected **132 of 140** refactorings in Swift Collections 1.1.6. Across the 14 targeted types, recall was **94.29%**, precision was **99.25%** and F1 was **96.70%**.

SwiftMiner recovered **seven extractions and five inlinings**. All 120 cases outside those two groups produced identical findings in both builds after ignoring output order.

![Extraction retained 3 matches and recovered 7. Inlining recovered 5 and missed 5.](Evaluation/function-cases.svg)

| Measure | Baseline replay | Enhanced build |
| --- | ---: | ---: |
| Function extraction | 3/10 | **10/10** |
| Function inlining | 0/10 | **5/10** |
| Other 12 types | 117/120 | 117/120 |
| Recall | 120/140 (85.71%) | **132/140 (94.29%)** |
| Precision for the 14 types | 120/121 (99.17%) | **132/133 (99.25%)** |
| Micro F1 | 91.95% | **96.70%** |
| Missed cases | 20 | **8** |
| Types with at least one match | 13/14 | **14/14** |
| Cases processed without errors | 140/140 | 140/140 |
| Regenerated controls with findings | 0/10 | 0/10 |
| Findings across all types | 449 | 426 |
| Precision across all findings | 86.86–87.08% | 86.38–86.62% |

The [first evaluation](https://github.com/mohamedrafatfcih/swift-collections-benchmark/blob/9635b5e928a12f167f92a6593f01d0fbf4eb4e72/BENCHMARK.md) recorded 119 matches. SC-023 failed during that run and succeeded with both builds on replay. The detector changes account for **12 additional matches** relative to the replay baseline, a gain of **8.57 percentage points** calculated from the unrounded counts.

## What remains

Five inlinings, two type annotation removals and one local rename remain undetected. In SC-007, both builds also reported a name replacement when a tuple split into two bindings. Both names stayed the same. This was the only false positive among the 14 targeted types.

Precision across all findings fell slightly. The enhanced build emitted 34 fewer correct secondary findings as it grouped edits into extraction and inlining results. Across all types, 368 findings were confirmed correct and one call replacement was ambiguous. The precision range reflects the two possible outcomes for that finding.

[Full evaluation and scoring](BENCHMARK.md) · [All 140 cases](BENCHMARK_CASES.csv) · [Per-type results](Evaluation/metrics.csv) · [Detector changes](ExtractionInliningFollowup.md)
