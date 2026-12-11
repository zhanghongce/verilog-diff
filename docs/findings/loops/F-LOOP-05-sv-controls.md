# F-LOOP-05: SystemVerilog Loop Controls

ID: F-LOOP-05
Title: break, continue, do-while, and loop-local declarations have different tool support
Category: loops and front end
Language modes: IEEE 1364-2005 and IEEE 1800-2012

## Minimal cases

- `loop_10_break_continue_1364`
- `loop_11_break_continue_2012`
- `loop_12_do_while_2012`
- `loop_13_for_init_decl_2012`

## Observed results

| Construct | Icarus | Verilator | Yosys |
|---|---|---|---|
| break/continue in 1364 mode | Rejected | Rejected | Rejected |
| break/continue in 1800-2012 | Rejected (`break` unsupported) | Accepted, result `09` | Rejected |
| do-while in 1800-2012 | Accepted, `69` | Accepted, `69` | Syntax rejected |
| `for (integer i=0; ...)` in 1800-2012 | Accepted, `69` | Accepted, `69` | Accepted, `69` |

Icarus 11.0 still did not support the tested `break` statement after enabling
SystemVerilog mode.

## Classification and confidence

Classification: mode-dependent front-end subset difference.
Confidence: L3.

## Lean implication

Loop-control AST nodes need parser-profile availability. `continue`, `break`,
`do-while`, and a loop-local declaration cannot be assumed to share one
accepted subset across tools.

## Raw evidence

`results/latest/cases/loop_10_break_continue_1364/`
`results/latest/cases/loop_11_break_continue_2012/`
`results/latest/cases/loop_12_do_while_2012/`
`results/latest/cases/loop_13_for_init_decl_2012/`
