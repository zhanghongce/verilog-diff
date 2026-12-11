# F-LOOP-02: While Loop in an Always Block

ID: F-LOOP-02
Title: Icarus and Verilator execute a while loop in combinational logic while Yosys rejects it
Category: loops and synthesis
Language mode: IEEE 1364-2005

## Minimal case

`loop_03_while_constant` implements byte reversal with a constant-bound
`while (i < 8)` inside `always @*`.

## Observed results

- Icarus: `69`.
- Verilator generated model: `69`.
- Yosys: `ERROR: While loops are only allowed in constant functions!`

The same while loop inside a constant function is accepted by Yosys and gives
`69` (F-LOOP-01).

## Classification and confidence

Classification: synthesis-subset difference.
Confidence: L3.

## Lean implication

The loop construct must retain its execution context. A while loop in a
synthesizable process and a while loop evaluated during constant elaboration
are not the same semantic category.

## Raw evidence

`results/latest/cases/loop_03_while_constant/`
