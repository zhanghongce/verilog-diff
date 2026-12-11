# F-ARITH-01: Extension and Expression-Context Agreement

ID: F-ARITH-01
Title: Signed whole values extend differently from part-selects; mixed arithmetic uses expression width before assignment extension
Category: arithmetic
Language mode: IEEE 1364-2005

## Minimal cases

- `arith_01_extension_context`
- `arith_07_conditional_unary`

## Observed agreement

Icarus, Verilator, and Yosys agreed on all probes in these cases.

| Expression, with `s8=8'h80` | 16-bit result |
|---|---:|
| assign `s8` | `ff80` |
| assign `s8[7:0]` | `0080` |
| assign `$signed(s8[7:0])` | `ff80` |
| assign `$signed({s8})` | `ff80` |
| assign `s8 + 8'sd1` | `ff81` |
| assign `s8 + 8'h01` | `0081` |

This gives two useful rules:

1. A signed whole variable sign-extends into a wider assignment.
2. A part-select is unsigned even when the source variable is signed.

The mixed addition result is `0081`, not `ff81`. The addition is evaluated at
the 8-bit expression width before its 8-bit result is zero-extended into the
16-bit assignment because the expression's mixed operands make it unsigned.

Ternary and unary agreement:

- Both-signed ternary branches sign-extend: result `ff80`.
- A mixed-signed ternary zero-extends: result `0080`.
- `-a` in a 16-bit assignment context yields `ff80`.
- Re-contextualizing the unary result through concat forces 8-bit evaluation,
  producing `0080`.

## Classification and confidence

Classification: agreement.
Confidence: L4 for the tested values and widths.

## Lean implication

The expression model must carry width and signedness through every operator.
Extension cannot be attached only to the final assignment.

## Raw evidence

`results/latest/cases/arith_01_extension_context/`
`results/latest/cases/arith_07_conditional_unary/`
