# F-ARITH-06: Unknown Arithmetic Operands

ID: F-ARITH-06
Title: Icarus propagates X through all tested arithmetic operators while Verilator collapses unknown variable inputs to zero
Category: arithmetic
Language mode: IEEE 1364-2005

## Minimal case

`corpus/arith_11_unknown_operations/sources/dut.v`

The shift amount, addend, and denominator are assigned X in an initial block.

## Observed results

| Operation | Icarus | Verilator |
|---|---:|---:|
| `8'h01 << X` | `xx` | `01` |
| `8'h01 >> X` | `xx` | `01` |
| `$signed(8'h80) >>> X` | `xx` | `80` |
| `8'h01 + X` | `xx` | `01` |
| `8'd10 / X` | `xx` | `00` |

This is consistent with Verilator's two-state-zero variable storage. It is an
arithmetic-level consequence of the previously recorded value-domain
difference.

## Classification and confidence

Classification: two-state versus four-state arithmetic behavior.
Confidence: L3.

## Lean implication

Every arithmetic operation needs an unknown-input case in the four-state
profile. Arithmetic over Lean `Nat` alone is insufficient.

## Raw evidence

`results/latest/cases/arith_11_unknown_operations/`
