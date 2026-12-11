# F-ARITH-02: Shift Context, Signedness, and Boundary Agreement

ID: F-ARITH-02
Title: Shift context widens the left operand, but logical versus arithmetic right shift depends on its signedness
Category: arithmetic
Language mode: IEEE 1364-2005

## Minimal cases

- `arith_03_shift_context`
- `arith_04_shift_boundaries`
- `arith_11_unknown_operations`

## Context observations

All three tools agreed on the known-value cases.

| Expression assigned to 16 bits | Result |
|---|---:|
| `8'hff << 8` | `ff00` |
| `{8'b0, (8'hff << 8)}` | `0000` |
| `$signed(8'h80) >>> 1` | `ffc0` |
| `{8'b0, ($signed(8'h80) >>> 1)}` | `00c0` |
| `8'h80 >> 1` | `0040` |
| `$signed(8'h80) >> 1` | `7fc0` |
| `$signed(4'b1000) >>> 1` | `fffc` |

The assignment context widens the left operand before shifting. For
`$signed(8'h80) >>> 1`, `80` first becomes signed 16-bit `ff80`, then shifts
arithmetically to `ffc0`. For `$signed(8'h80) >> 1`, the same sign extension
occurs but the logical shift produces `7fc0`. Inside a concat, the self-
determined 8-bit context applies first, producing `00c0`.

## Shift boundaries

For the tested expressions, all tools agreed:

- Logical left/right shifts by 8, 9, or 32 produce zero.
- Arithmetic right shifts by 8 or 9 produce all ones for `$signed(8'ha5)`.
- A negative shift amount produces zero for logical shifts and all ones for
  arithmetic right shift.

## Unknown shift amount

Icarus propagates X for `<<`, `>>`, and `>>>` when the shift amount is X.
Verilator's two-state model treats that amount as zero in this variable-based
probe, returning the unshifted value.

## Classification and confidence

Classification:

- Known-value shifts: agreement.
- Unknown shift amount: two-state versus four-state divergence.

Confidence: L3.

## Lean implication

The shift relation needs:

- A context-determined, width-aware left operand.
- Separate logical and arithmetic right-shift definitions.
- A signedness decision based on the extended left operand.
- Unknown-count behavior for four-state profiles.

## Raw evidence

`results/latest/cases/arith_03_shift_context/`
`results/latest/cases/arith_04_shift_boundaries/`
`results/latest/cases/arith_11_unknown_operations/`
