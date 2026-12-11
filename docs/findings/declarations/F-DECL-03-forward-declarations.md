# F-DECL-03: Use Before Explicit Declaration

ID: F-DECL-03
Title: Wires, regs, functions, and tasks may be referenced before their module-item definitions
Category: declarations
Language mode: IEEE 1364-2005

## Minimal cases

- `decl_03_use_before_wire_decl`
- `decl_04_use_before_reg_decl`
- `decl_05_forward_function_call`
- `decl_06_forward_task_call`

## Observed results

All three tools accepted and evaluated each case:

| Reference before definition | Result |
|---|---:|
| 8-bit wire `temporary` used before declaration | `A5` |
| 8-bit reg `temporary` used in an earlier always block | `A6` |
| Function called before its function definition | `5A` |
| Task called before its task definition | `5A` |

Module-item declaration order is therefore flexible in these tested contexts.
This is an ordinary explicit forward reference, not an implicit declaration.

## Classification and confidence

Classification: agreement.
Confidence: L4.

## Lean implication

Elaboration should build a module-scope symbol environment before resolving
module-item bodies. It should not parse module items with a strict
declare-first symbol table.

## Raw evidence

`results/latest/cases/decl_03_use_before_wire_decl/`
`results/latest/cases/decl_04_use_before_reg_decl/`
`results/latest/cases/decl_05_forward_function_call/`
`results/latest/cases/decl_06_forward_task_call/`
