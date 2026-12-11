# F-NET-01: Conflicting Continuous Drivers

ID: F-NET-01  
Title: Icarus resolves a 0/1 conflict to X, Verilator to 1, and Yosys to 0  
Category: nets  
Language mode: IEEE 1364-2005

## Minimal case

`corpus/net_01_multiple_driver/sources/dut.v`

```verilog
assign y = 1'b0;
assign y = 1'b1;
```

## Observed results

| Tool | Result |
|---|---|
| Icarus 11.0 | `y=x` |
| Verilator 4.038 generated model | `y=1` |
| Yosys 0.51+46 after `proc; opt` | Output is constant 0 |

Icarus's result matches four-state net resolution. Verilator selected the
later driver for this case. Yosys selected the earlier driver and optimized
the output to a constant. This is a three-way semantic difference.

## Normative reference

IEEE 1364-2005 continuous assignment and net-resolution semantics. Yosys is
being used here as a synthesis interpretation rather than a simulator.

## Classification and confidence

Classification: tool-specific conflict interpretation; possible danger for
synthesis/simulation equivalence.  
Confidence: L3.

## Lean implication

Driver conflicts need an explicit resolution policy. A common model should
retain all drivers and produce a relation of possible interpretations; tool
profiles may select first/last-driver or synthesis behavior.

## Raw evidence

`results/latest/cases/net_01_multiple_driver/`
