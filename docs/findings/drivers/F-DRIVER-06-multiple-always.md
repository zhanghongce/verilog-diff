# F-DRIVER-06: Multiple Always Blocks on One Variable

ID: F-DRIVER-06
Title: Simulators select one always block while Yosys aliases one driver or loses the combined value
Category: drivers and synthesis
Language mode: IEEE 1364-2005

## Minimal cases

- `synth_03_multiple_always`
- `driver_07_exclusive_always`

## Conflicting unconditional drivers

For `always @* y=a` and `always @* y=~a`:

- Icarus produced `y=0` with `a=1`.
- Verilator produced `y=0`.
- Yosys reduced `y` to an alias of `a`, producing the opposite value.

## Mutually exclusive drivers

For one block assigning when `select` is true and another when it is false:

- Icarus and Verilator correctly produced `A5` then `5A`.
- Yosys accepted the design but its `eval` reported `Missing value for y`.

This second case is important because a conventional netlist mux would
preserve the apparent mutual exclusion, but Yosys did not synthesize that
combined behavior in this probe.

## Classification and confidence

Classification: tool-specific procedural-driver interpretation.
Confidence: L3.

## Lean implication

Multiple procedural drivers need source-process identity and a conflict policy.
A synthesis front end should not merge them as if they were ordered
assignments in one process.

## Raw evidence

`results/latest/cases/synth_03_multiple_always/`
`results/latest/cases/driver_07_exclusive_always/`
