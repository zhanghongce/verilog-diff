# F-FRONT-01: Tool-Identifying Preprocessor Symbols

ID: F-FRONT-01  
Title: Tool-identifying preprocessor symbols select different code  
Category: frontend  
Language mode: IEEE 1364-2005  
Question: Which tool-identification macros are predefined?

## Minimal case

`corpus/front_01_preprocessor_tools/sources/tb.v`

The source selects `TOOL_ID` and a display string under `YOSYS`, `VERILATOR`,
and `__ICARUS__`.

## Baseline and commands

- Icarus Verilog 11.0
- Verilator 4.038
- Yosys 0.51+46, `f92ad7d90`
- `./harness/run_case front_01_preprocessor_tools`

## Observed front-end and runtime results

| Tool | Status | Observation |
|---|---|---|
| Icarus | Accepted | `tool_id=1 tool_name=iverilog` |
| Verilator | Accepted | `tool_id=2 tool_name=verilator` |
| Yosys | Accepted | `tool_id=3 tool_name=yosys` |

Raw evidence is under
`results/latest/cases/front_01_preprocessor_tools/`.

## Normative reference

Tool-defined macros are intentionally implementation extensions rather than a
single language-standard identity.

## Classification and confidence

Classification: expected front-end divergence.  
Confidence: L3.

## Lean implication

Preprocessing or feature-selection configuration must be part of the tool
profile. A Lean model cannot assume one shared macro environment.

## Open questions

Test the complete set of predefined symbols and command-line macro overrides
on newer releases.
