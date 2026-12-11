# F-VAL-02: Uninitialized Sequential Storage

ID: F-VAL-02  
Title: An unclocked reg is X in Icarus and zero in Verilator  
Category: values  
Language mode: IEEE 1364-2005

## Minimal case

`corpus/val_06_uninitialized_reg/sources/dut.v`

```verilog
always @(posedge clk)
  q <= d;
```

`q` is read before the first clock edge.

## Observed results

- Icarus: `initial_register q=x`.
- Verilator generated model: `initial q=0`.
- Yosys: accepted and inferred one `$dff`; no runtime register value is
  asserted by this synthesis result.

## Classification and confidence

Classification: tool-specific initial value.  
Confidence: L3.

## Lean implication

Initial storage must not be implicit. The model needs an initialization policy
and a distinction between four-state unknown and two-state zero.

## Raw evidence

`results/latest/cases/val_06_uninitialized_reg/`
