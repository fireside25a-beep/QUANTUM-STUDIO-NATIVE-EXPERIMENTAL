# Native benchmark observations

Wall-clock timings include launch and marshalling. Exact complexity claims follow the Lean theorems rather than finite timings.

| Forced bits | Baseline leaves | Baseline ms | Pruned leaves | Pruned ms |
|---:|---:|---:|---:|---:|
| 12 | 4,096 | 2.181 | 1 | 0.525 |
| 16 | 65,536 | 43.310 | 1 | 0.746 |
| 18 | 262,144 | 191.291 | 1 | 0.478 |

Large optimized unit family:

| Variables | Marked bits | Leaves | Time ms |
|---:|---:|---:|---:|
| 9 | 8 | 1 | 0.490 |
| 13 | 12 | 1 | 0.525 |
| 17 | 16 | 1 | 0.746 |
| 19 | 18 | 1 | 0.478 |
| 33 | 32 | 1 | 1.662 |
| 129 | 128 | 1 | 0.683 |
| 2048 | 2047 | 1 | 1.881 |

Nonunit adverse family (native pruned path):

| Free bits | Leaves | Time ms |
|---:|---:|---:|
| 4 | 16 | 0.719 |
| 8 | 256 | 0.560 |
| 12 | 4,096 | 2.656 |
| 16 | 65,536 | 39.526 |
| 18 | 262,144 | 164.512 |
