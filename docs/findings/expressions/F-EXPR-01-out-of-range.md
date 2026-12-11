# F-EXPR-01: Out-of-Range Selection and Memory Access

ID: F-EXPR-01  
Title: Verilator aliases out-of-range indices where Icarus produces X  
Category: expressions and memories  
Language mode: IEEE 1364-2005

## Minimal cases

- `expr_02_out_of_range_select`
- `mem_01_out_of_range_index`
- `mem_02_out_of_range_write`

## Observed results

| Probe | Icarus 11.0 | Verilator 4.038 |
|---|---|---|
| `value[8]`, 8-bit `A5` | X | 1 |
| `value[11:8]` | XXXX | 0101 |
| Read `memory[4]` from `[0:3]` | XX | A5 |
| Write `memory[4]` with A5 at index 0 | A5 remains | A5 replaced by 77 |

The Verilator behavior is consistent with reducing an out-of-range index
modulo the addressed range in these cases. This description is empirical; the
report does not claim it is a complete Verilator indexing rule.

## Normative reference

IEEE 1364-2005 vector bit/part select and array indexing behavior. Exact
out-of-range clause review remains an open documentation task.

## Classification and confidence

Classification: tool-specific indexing implementation.  
Confidence: L3.

## Lean implication

Indexing policy must be profile-parameterized. Legal in-range indexing should
remain common; out-of-range behavior should be an explicit branch, not a
silently total lookup.

## Raw evidence

`results/latest/cases/expr_02_out_of_range_select/`  
`results/latest/cases/mem_01_out_of_range_index/`  
`results/latest/cases/mem_02_out_of_range_write/`
