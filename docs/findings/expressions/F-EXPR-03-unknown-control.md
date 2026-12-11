# F-EXPR-03: Unknown Conditions in Ternary and Casex

ID: F-EXPR-03  
Title: Unknown control values lead to different ternary and casex outcomes  
Category: expressions and case behavior  
Language mode: IEEE 1364-2005

## Minimal cases

- `expr_04_x_ternary`
- `val_05_case_unknown`

## Observed results

Ternary:

- Icarus: `x ? 1010 : 0101` produces `xxxx`.
- Verilator: produces `0101`.

Case matching with selector `10xz` against pattern `1000`:

| Statement | Icarus | Verilator |
|---|---|---|
| `case` | default | default |
| `casez` | default | default |
| `casex` | known pattern | default |

The Verilator ternary result is consistent with selecting the false branch
after collapsing the condition to zero. The casex result is less direct and
needs a smaller follow-up probe before assigning a root cause.

## Classification and confidence

Classification:

- Ternary: tool-specific two-state evaluation.
- Casex: unresolved tool-specific behavior.

Confidence: L3 for the observations; root-cause confidence remains L1.

## Lean implication

Conditional semantics cannot require Boolean conditions. Unknown truth values
must support branch merging, and case matching needs a separate wildcard
policy.

## Raw evidence

`results/latest/cases/expr_04_x_ternary/`  
`results/latest/cases/val_05_case_unknown/`
