# F-DRIVER-05: Nonblocking Updates From Separate Processes

ID: F-DRIVER-05
Title: Separate processes scheduling 0 and 1 to one register produce different Icarus, Verilator, and Yosys results
Category: drivers
Language mode: IEEE 1364-2005

## Minimal case

`corpus/driver_06_cross_process_nba/sources/dut.v`

Two `always @(posedge start)` blocks schedule different nonblocking values for
the same register.

## Observed results

| Tool | Result |
|---|---|
| Icarus 11.0 | Final value 0 |
| Verilator 4.038 generated model | Final value 1 |
| Yosys 0.51+46 synthesis | Two `$dff` processes were generated, then the output optimized to constant 0 |

The source contains a same-time ordering race. Icarus and Verilator were
deterministic within their repeated runs but selected different winners.
Yosys did not reject the multiple procedural drivers.

## Classification and confidence

Classification: specification-permitted scheduling race plus synthesis
interpretation difference.
Confidence: L3.

## Lean implication

Cross-process nonblocking effects should produce a relation or trace set.
Synthesis must detect and report multiple procedural drivers rather than
silently selecting one optimized constant.

## Raw evidence

`results/latest/cases/driver_06_cross_process_nba/`
