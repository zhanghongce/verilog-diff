# F-DECL-04: Implicit Net Width at Port Connections

ID: F-DECL-04
Title: An implicit net connected to an 8-bit output remains one bit
Category: declarations and elaboration
Language mode: IEEE 1364-2005

## Minimal case

`corpus/decl_10_implicit_port_width/sources/dut.v`

An 8-bit source module output connects to undeclared `bus`, which is then
assigned to an 8-bit output.

## Observed results

- Icarus and Verilator inferred one-bit `bus` and produced `y=01`.
- Icarus explicitly warned that the 8-bit port received a one-bit connection
  and padded seven high bits.
- Yosys's evaluator reached "Missing value for bus" and returned no output
  value.

The implicit net does not acquire the connected port width in these examples.

## Classification and confidence

Classification: agreement on scalar inference; Yosys evaluation limitation on
the hierarchical implicit connection.
Confidence: L3.

## Lean implication

Implicit-net creation should occur before hierarchical width resolution and
default to width one. The connection-conversion step then truncates or
zero-extends according to direction.

## Raw evidence

`results/latest/cases/decl_10_implicit_port_width/`
