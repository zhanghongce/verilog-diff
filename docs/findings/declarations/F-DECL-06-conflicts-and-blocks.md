# F-DECL-06: Duplicate, Conflicting, and Block-Local Declarations

ID: F-DECL-06
Title: Declaration duplicate enforcement differs, while declaration-after-statement is rejected by all tested tools
Category: declarations
Language mode: IEEE 1364-2005

## Minimal cases

- `decl_07_duplicate_wire`
- `decl_11_nonansi_port_order`
- `decl_12_conflicting_wire_reg`
- `decl_13_block_decl_after_statement`

## Observed results

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| Duplicate identical wire declarations | Rejected | Accepted | Accepted |
| Same name as both wire and reg | Rejected | Rejected | Accepted |
| Non-ANSI port declarations placed after a procedural body | Rejected | Accepted | Accepted |
| Local reg declaration after first block statement | Rejected | Rejected | Rejected |

The duplicate-wire difference is especially important: Verilator and Yosys
accepted two identical `wire [7:0] temporary` declarations, while Icarus
treated the second as a redeclaration error.

All tools still require block-local declarations before executable statements
in the tested Verilog-2005 mode.

## Classification and confidence

Classification: declaration-reuse and port-order divergence.
Confidence: L3.

## Lean implication

The front-end result type needs separate outcomes for duplicate compatible
declarations, conflicting declaration kinds, forward module-item references,
and invalid statement ordering.

## Raw evidence

`results/latest/cases/decl_07_duplicate_wire/`
`results/latest/cases/decl_11_nonansi_port_order/`
`results/latest/cases/decl_12_conflicting_wire_reg/`
`results/latest/cases/decl_13_block_decl_after_statement/`
