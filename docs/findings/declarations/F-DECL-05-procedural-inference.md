# F-DECL-05: Procedural Variables and Wire Outputs

ID: F-DECL-05
Title: Icarus and Verilator require procedural variables, while Yosys infers or reinterprets them
Category: declarations and procedural semantics
Language mode: IEEE 1364-2005

## Minimal cases

- `decl_08_output_without_reg`
- `decl_09_undeclared_procedural_lvalue`
- `decl_14_implicit_part_select`

## Wire output assigned in always

For ANSI `output [7:0] y` without `reg`:

- Icarus rejected assignment because `y` is a wire.
- Verilator rejected with `PROCASSWIRE`.
- Yosys accepted and evaluated `y=A5`.

## Undeclared procedural lvalue

For `hidden_variable = a` with no declaration:

- Icarus rejected the variable lookup.
- Verilator rejected the variable lookup.
- Yosys accepted, inferred a one-bit net, and evaluated `y=01`.

## Implicit part select

Assigning disjoint slices of an undeclared net did not widen it:

- Icarus rejected the part selects on an unresolved net.
- Verilator inferred width one and rejected the out-of-range selects.
- Yosys accepted parsing but its evaluator could not produce output.

## Classification and confidence

Classification: declaration-kind and implicit-inference divergence.
Confidence: L3.

## Lean implication

Net inference must be restricted by syntactic context. An identifier on a
procedural assignment left-hand side cannot automatically become a net in the
strict profiles, and an output's declaration kind must be retained.

## Raw evidence

`results/latest/cases/decl_08_output_without_reg/`
`results/latest/cases/decl_09_undeclared_procedural_lvalue/`
`results/latest/cases/decl_14_implicit_part_select/`
