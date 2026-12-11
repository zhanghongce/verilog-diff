# F-ANNOT-01: full_case Directives

ID: F-ANNOT-01
Title: Yosys removes the annotated latch and assigns X to uncovered selects while simulations ignore full_case
Category: annotations and synthesis
Language mode: IEEE 1364-2005

## Minimal cases

- `annot_01_full_case_variants`
- `annot_06_full_case_block_comment`

The probes compare an unannotated case with `// synopsys full_case`,
`// synthesis full_case`, `/* synopsys full_case */`, and `(* full_case *)`.
The directive is placed after the `case (...)` header.

## Observed results

For `select=2`, which is outside the two explicit case items:

| Output | Icarus | Verilator | Yosys |
|---|---|---|---|
| Unannotated | X | 0 | Latch inferred |
| Annotated full_case | X | 0 | X for uncovered select |

Yosys's synthesized design contained one `$dlatch` for the unannotated output
but no latch for any of the annotated outputs.

Icarus ignored all directive comments and attributes for simulation behavior.
Verilator's default lint/simulation also ignored them and reported incomplete
case warnings.

## Classification and confidence

Classification: synthesis-directive behavior versus simulation comments.
Confidence: L4 for the tested placement and selector.

## Lean implication

Synthesis pragmas need to alter the synthesized result relation, particularly
for uncovered selector values, while a simulation interpretation can ignore
them.

## Raw evidence

`results/latest/cases/annot_01_full_case_variants/`
`results/latest/cases/annot_06_full_case_block_comment/`
