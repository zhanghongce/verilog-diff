# F-DRIVER-02: Multiple Tri-State Drivers

ID: F-DRIVER-02
Title: Verilator's tri-state conflict behavior is Boolean-OR-like while Icarus resolves X and Yosys takes the first driver
Category: drivers
Language mode: IEEE 1364-2005

## Minimal case

`corpus/driver_02_tristate_resolution/sources/dut.v`

```verilog
assign y = enable0 ? data0 : 1'bz;
assign y = enable1 ? data1 : 1'bz;
```

## Observed results

| Enabled drivers | Icarus | Verilator | Yosys |
|---|---|---|---|
| both disabled | Z | 0 | Z |
| 0 and Z | 0 | 0 | 0 |
| 1 and Z | 1 | 1 | 1 |
| 0 and 1 | X | 1 | 0 |
| 1 and 0 | X | 1 | 1 |
| 0 and 0 | 0 | 0 | 0 |
| 1 and 1 | 1 | 1 | 1 |

With both weak drivers disabled, Verilator's two-state output was zero rather
than Z. Under a two-state view, enabled conditional drivers behave like an OR
of their selected data values. Yosys selected the first enabled driver in the
conflict cases.

## Classification and confidence

Classification: value-domain and conflict-resolution divergence.
Confidence: L4.

## Lean implication

Net resolution cannot be encoded as a binary OR or as a left fold. It needs
the enabled driver set, including disabled/Z drivers, plus a profile-specific
resolution relation.

## Raw evidence

`results/latest/cases/driver_02_tristate_resolution/`
