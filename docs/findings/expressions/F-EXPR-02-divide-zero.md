# F-EXPR-02: Division and Modulo by Zero

ID: F-EXPR-02  
Title: Icarus returns X while Verilator returns zero for division by zero  
Category: expressions  
Language mode: IEEE 1364-2005

## Minimal case

`corpus/expr_01_divide_zero/sources/tb.v`

Unsigned division, unsigned modulo, and signed division are evaluated with a
runtime zero denominator.

## Observed results

| Operation | Icarus 11.0 | Verilator 4.038 |
|---|---|---|
| `10 / 0` | `xx` | `00` |
| `10 % 0` | `xx` | `00` |
| `-10 / 0` | `xx` | `00` |

## Normative reference

IEEE 1364-2005 arithmetic expression semantics. Exact unknown-result wording
remains to be checked against a local standards copy.

## Classification and confidence

Classification: tool-specific arithmetic edge-case behavior.  
Confidence: L3.

## Lean implication

Division and modulo need totalized semantics with a profile-selected
zero-denominator result. A Lean definition returning an arbitrary Nat is not a
faithful common model.

## Raw evidence

`results/latest/cases/expr_01_divide_zero/`
