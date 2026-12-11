# F-LOOP-01: Bounded Loop Agreement

ID: F-LOOP-01
Title: Constant for, repeat, and constant-function while loops produce the same results across tools
Category: loops
Language mode: IEEE 1364-2005

## Minimal cases

- `loop_01_constant_for_combinational`
- `loop_02_constant_for_sequential`
- `loop_04_repeat_constant`
- `loop_09_constant_function_while`
- `loop_14_nonblocking_combinational`

## Observed results

For input `A5` or `96` as used by each case:

- An eight-iteration constant `for` loop reversed `96` to `69` in Icarus,
  Verilator, and Yosys.
- A sequential constant loop updated all eight register bits.
- A constant `repeat(8)` loop produced `69`.
- A `while` loop inside a constant function produced `69` in all tools.
- A combinational loop containing nonblocking bit assignments produced `69`
  in the tested settled observation.

Verilator warned `COMBDLY` for the nonblocking combinational loop but the
observed result still matched.

## Classification and confidence

Classification: agreement.
Confidence: L3.

## Lean implication

Bounded loops can be represented as repeated effects or unrolled expressions.
The loop body keeps the same assignment and width semantics as straight-line
code.

## Raw evidence

`results/latest/cases/loop_01_constant_for_combinational/`
`results/latest/cases/loop_02_constant_for_sequential/`
`results/latest/cases/loop_04_repeat_constant/`
`results/latest/cases/loop_09_constant_function_while/`
`results/latest/cases/loop_14_nonblocking_combinational/`
