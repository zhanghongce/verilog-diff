# F-ARITH-04: Yosys Sign-Extends Some Unsized Based Literals

ID: F-ARITH-04
Title: Yosys sign-extends unsized based literals with bit 31 set while Icarus and Verilator zero-extend them
Category: arithmetic
Language mode: IEEE 1364-2005

## Minimal case

`corpus/arith_09_unsized_based_signbits/sources/dut.v`

```verilog
assign top_bit_one = 'h80000000;
assign all_ones = 'hffffffff;
assign unsized_plus_zero = 'h80000000 + 64'd0;
```

## Observed results

| Expression assigned to 64 bits | Icarus | Verilator | Yosys |
|---|---:|---:|---:|
| `'h7fffffff` | `000000007fffffff` | `000000007fffffff` | `000000007fffffff` |
| `'h80000000` | `0000000080000000` | `0000000080000000` | `ffffffff80000000` |
| `'hffffffff` | `00000000ffffffff` | `00000000ffffffff` | `ffffffffffffffff` |
| `32'h80000000` | `0000000080000000` | `0000000080000000` | `0000000080000000` |
| `'h80000000 + 64'd0` | `0000000080000000` | `0000000080000000` | `ffffffff80000000` |

An untyped parameter initialized from the same literal reproduces the Yosys
behavior, so this is not limited to a single direct assignment.

The comparison `'hffffffff < 64'sd0` is false in all tools. Yosys extends the
bit pattern with ones but still compares it as unsigned in this probe; the
problem is therefore an extension difference, not simply "Yosys treats the
literal as signed everywhere."

A literal carrying an explicit size does not differ.

## Normative reference

IEEE 1364-2005 unsized based-number sizing and signedness; clause-level
conformance review remains open.

## Classification and confidence

Classification: probable Yosys front-end width-extension difference.
Confidence: L4 for the observation; root cause remains a hypothesis.

## Lean implication

Literal syntax needs separate fields for declared width, effective width,
signedness, and missing-width extension policy. Unary parsing and expression
context must not collapse those distinctions.

## Raw evidence

`results/latest/cases/arith_09_unsized_based_signbits/`
