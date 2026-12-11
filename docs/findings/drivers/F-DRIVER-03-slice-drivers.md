# F-DRIVER-03: Disjoint and Overlapping Slice Drivers

ID: F-DRIVER-03
Title: Disjoint slices combine, but overlapping bits expose X, last-driver, and Yosys evaluator failure
Category: drivers
Language mode: IEEE 1364-2005

## Minimal case

`corpus/driver_03_disjoint_overlap/sources/dut.v`

With `a=8'hA5`, `b=4'h3`:

- `y_disjoint[7:4] = a[7:4]`, `y_disjoint[3:0] = b`.
- `y_overlap = a`, then `y_overlap[3:0] = b`.

## Observed results

| Output | Icarus | Verilator | Yosys |
|---|---|---|---|
| Disjoint slices | `a3` | `a3` | Evaluation aborted |
| Overlapping slices | `ax` | `a3` | Evaluation aborted |

The upper four bits of the overlap case remain `a`; only the overlapping lower
four bits conflict. Icarus reports X for the overlapping bits, while Verilator
selects the later slice driver.

Yosys's `eval` pass exited with:

```text
ERROR: Assert `current_val[i].wire != NULL || current_val[i] == value[i]' failed
```

This is an evaluator limitation/crash on the minimally overlapping driver case.
It should not be interpreted as a successful synthesis result.

## Classification and confidence

Classification:

- Icarus: four-state per-bit resolution.
- Verilator: later per-bit driver.
- Yosys: tool evaluator failure.

Confidence: L3.

## Lean implication

Driver tracking must be per bit or per sliced interval, not per whole signal.
Disjoint assignments remain composable, while overlaps require conflict
resolution.

## Raw evidence

`results/latest/cases/driver_03_disjoint_overlap/`
