# F-FRONT-02: Language Modes and Unsupported Constructs

ID: F-FRONT-02  
Title: Language-mode enforcement and accepted subsets differ by tool  
Category: frontend  
Language modes: IEEE 1364-2005 and IEEE 1800-2012  

## Minimal cases

- `front_03_sv_logic_1364`: `logic` declarations under Verilog-2005 mode.
- `front_04_sv_logic_2012`: the same construct under SystemVerilog-2012 mode.
- `front_02_fork_join`: fork/join.
- `front_05_simulation_only_task`: `$finish`.

## Observed results

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| `logic` in 1364-2005 | Rejected | Rejected | Rejected |
| `logic` in 1800-2012 | Accepted | Accepted | Accepted |
| fork/join in 1364-2005 | Accepted | Unsupported | Parse error |
| `$finish` testbench | Accepted | Accepted | Rejected during read |

Icarus accepted one `logic` declaration only when invoked with `-g2012`.
All three tools rejected it in the explicit 1364-2005 profile. This is evidence
that language mode must be recorded; it is not evidence of a semantic defect.

## Normative reference

- IEEE 1364-2005 defines Verilog syntax and does not include the tested
  SystemVerilog `logic` declaration.
- IEEE 1800-2012 includes that declaration.
- fork/join and simulation system tasks are outside the RTL subset Yosys is
  being used to synthesize.

## Classification and confidence

Classification: intentionally unsupported feature and mode-dependent front end.  
Confidence: L3.

## Lean implication

Front-end acceptance must be an explicit outcome. The Lean parser should not
pretend that every valid IEEE source is accepted by every tool profile.

## Raw evidence

`results/latest/cases/front_03_sv_logic_1364/`  
`results/latest/cases/front_04_sv_logic_2012/`  
`results/latest/cases/front_02_fork_join/`  
`results/latest/cases/front_05_simulation_only_task/`
