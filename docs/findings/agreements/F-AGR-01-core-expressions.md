# F-AGR-01: Core Width and Signed Expression Agreement

ID: F-AGR-01  
Title: Tested width, signed arithmetic, shifts, and function widths agree  
Category: expressions, values, functions  
Language mode: IEEE 1364-2005

## Cases

- `val_01_literal_sizing`
- `val_03_unknown_equality`
- `val_04_signed_arithmetic`
- `expr_03_negative_shift`
- `func_01_argument_width`

## Observed agreements

- Assignment context extends `4'b1000` to `08` and `$signed(4'b1000)` to `f8`.
- A self-determined 4-bit addition wraps to 0; an 8-bit context produces `10`.
- `-7/3` is `-2`, `-7%3` is `-1`, and signed `>>> 1` of `-7` is `fc`.
- Shifts by `-1` produce zero for the tested unsigned right/left shifts and
  `ff` for arithmetic right shift of `-8`.
- A function taking 4 bits and returning 4 bits yields `05` when called with
  `A5` and assigned to 8 bits.
- `==` on equal X/Z constants produces X while `===` produces 1 in both
  simulators.

## Classification and confidence

Classification: agreement.  
Confidence: L3.

## Lean implication

These are good candidates for a common width-aware expression core. Agreement
here should still be accompanied by property tests over broader widths and
signedness combinations.
