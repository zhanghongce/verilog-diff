# F-DECL-01: Basic Implicit Nets Are Scalar

ID: F-DECL-01
Title: An undeclared continuous-assignment net is inferred as one bit by all three tools
Category: declarations
Language mode: IEEE 1364-2005

## Minimal case

`corpus/decl_01_implicit_net_basic/sources/dut.v`

```verilog
assign y = implicit_signal;
assign implicit_signal = a;
```

`implicit_signal` is not declared.

## Observed results

For `a=A5`, all tools produced `y=01`.

Icarus and Verilator accepted with implicit-net warnings. Yosys used its
autowire behavior and emitted the same scalar result.

## Classification and confidence

Classification: agreement.
Confidence: L4.

## Lean implication

Front-end elaboration needs an inferred one-bit net declaration event and a
warning/diagnostic, not only a pre-populated symbol table.

## Raw evidence

`results/latest/cases/decl_01_implicit_net_basic/`
