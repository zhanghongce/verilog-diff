# F-ARITH-03: Multiplication, Division, and Power Agreement

ID: F-ARITH-03
Title: Context width and signedness explain the tested multiplication, division, and basic power results
Category: arithmetic
Language mode: IEEE 1364-2005

## Minimal cases

- `arith_05_multiplication`
- `arith_06_division_edges`
- `arith_10_power`

## Multiplication

All three tools agreed.

| Case | Context multiply | Multiply in 8-bit concat | Wide operands | Signed multiply |
|---|---:|---:|---:|---:|
| `ff * ff` | `fe01` | `0001` | `fe01` | `0001` |
| `80 * 02` as bits | `0100` | `0000` | `0100` | `ff00` |

The assignment context widens both operands before multiplication. A concat
forces an 8-bit multiplication result which is then zero-extended. Signed
multiplication interprets `80` as -128.

## Division and modulo

All three tools agreed on:

- `-128 / -1` wrapping to `80` at 8 bits and `0080` at 16 bits.
- `-128 % -1` producing zero.
- `-1 / 2` truncating to zero and `-1 % 2` producing `ffff` when extended.
- Mixed signed/unsigned division becoming unsigned.

The minimum-negative divided by -1 case did not produce X in any tool.

## Power

The tools agreed on:

- `2 ** 3 = 8`.
- `2 ** 0 = 1`.
- A negative exponent produced zero in the tested width.
- `(-2 signed) ** 3 = -8`.
- `2 ** 3 ** 2 = 64`, showing the tested parse associates exponentiation from
  the right.

The unsigned unary-minus power case is different and is recorded separately in
F-ARITH-05.

## Classification and confidence

Classification: agreement for the tested values.
Confidence: L4.

## Lean implication

Multiplication and division must use expression width before extension.
Division must have a separate overflow/zero-denominator policy and must not
assume mathematical unbounded integers.

## Raw evidence

`results/latest/cases/arith_05_multiplication/`
`results/latest/cases/arith_06_division_edges/`
`results/latest/cases/arith_10_power/`
