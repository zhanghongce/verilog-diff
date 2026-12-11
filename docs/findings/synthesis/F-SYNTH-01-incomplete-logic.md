# F-SYNTH-01: Incomplete Combinational Logic

ID: F-SYNTH-01  
Title: Missing assignments imply latches and expose X/zero initial differences  
Category: synthesis  
Language mode: IEEE 1364-2005

## Minimal cases

- `synth_01_incomplete_comb`
- `synth_02_case_no_default`

## Observed results

For an output assigned only when `a` is true:

| Tool | Observation |
|---|---|
| Icarus | Output starts X and retains the last selected value |
| Verilator | Output starts 0 and retains the last selected value |
| Yosys | Infers one `$dlatch` |

A four-way `case` with only two alternatives produces the same pattern. Yosys
infers a `$dlatch`, Icarus starts at X, and Verilator starts at zero.

## Normative reference

IEEE 1364-2005 procedural assignment behavior and event scheduling. Latch
inference is a synthesis interpretation, not a language-standard requirement.

## Classification and confidence

Classification: synthesis interpretation difference combined with the known
initial-value difference.  
Confidence: L4.

## Lean implication

The event semantics must retain prior values when no assignment executes.
Synthesis later recognizes the hold behavior as storage. Initialization must
remain profile-specific.

## Raw evidence

`results/latest/cases/synth_01_incomplete_comb/`  
`results/latest/cases/synth_02_case_no_default/`
