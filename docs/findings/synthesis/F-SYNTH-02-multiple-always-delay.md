# F-SYNTH-02: Conflicting Always Blocks and Delayed Assignment

ID: F-SYNTH-02  
Title: Yosys silently selects one interpretation where simulators diverge  
Category: synthesis  
Language mode: IEEE 1364-2005

## Minimal cases

- `synth_03_multiple_always`
- `synth_04_delayed_continuous`

## Multiple always blocks

For `always @* y = a` and `always @* y = ~a`:

- Icarus observed `y=0` with `a=1`.
- Verilator generated model observed `y=0`.
- Yosys accepted the design and produced `y` as an alias of `a`, hence `y=1`.

The Yosys result silently selected the first procedural assignment in this
experiment. The result is not proof of a general Yosys conflict policy.

## Delayed continuous assignment

For `assign #5 y = a`:

- Icarus observed X before the delay elapsed and 1 afterward.
- Verilator changed immediately because delays are ignored.
- Yosys optimized `y` to an alias of `a`.

## Classification and confidence

Classification: synthesis interpretation difference.  
Confidence: L3.

## Lean implication

Synthesis and simulation require different translations above the common AST.
The model should expose the selected interpretation of conflicting drivers
rather than hide it in optimization.

## Raw evidence

`results/latest/cases/synth_03_multiple_always/`  
`results/latest/cases/synth_04_delayed_continuous/`
