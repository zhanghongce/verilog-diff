# F-DRIVER-07: Unequal Drive Strengths

ID: F-DRIVER-07
Title: Icarus resolves supply-zero over strong-one while Verilator and Yosys reject the strength syntax
Category: drivers
Language mode: IEEE 1364-2005

## Minimal case

```verilog
assign (supply0, supply1) y = 1'b0;
assign (strong0, strong1) y = 1'b1;
```

## Observed results

- Icarus produced `y=0`: the stronger supply-zero driver wins.
- Verilator 4.038 rejected Verilog-1995 strength specifiers as unsupported.
- Yosys had a syntax error at the strength specification.

## Classification and confidence

Classification: strength-aware resolution versus unsupported feature.
Confidence: L3.

## Lean implication

If strengths are in scope, a driver must carry strength metadata and the
resolution relation must compare strengths. Tool profiles also need an
explicit unsupported-front-end outcome.

## Raw evidence

`results/latest/cases/driver_08_strength_conflict/`
