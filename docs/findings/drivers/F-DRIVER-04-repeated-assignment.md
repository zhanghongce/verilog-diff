# F-DRIVER-04: Repeated Assignments Within One Process

ID: F-DRIVER-04
Title: Multiple blocking and nonblocking assignments in one process consistently use the last effective assignment
Category: drivers
Language mode: IEEE 1364-2005

## Minimal cases

- `driver_04_repeated_blocking`
- `driver_05_same_block_nba`

## Blocking assignments

All three tools agreed on:

- `y=0; y=a; y=~a` producing `~a`.
- `y=a; y=5a` producing `5a`.
- `y=0; y[3:0]=a[3:0]` preserving the upper zero bits.

## Nonblocking assignments

In one `posedge clk` block:

```verilog
q <= 8'h11;
q <= 8'h22;
q <= d;
```

Icarus and Verilator both produced `q=A5` when `d=A5`. Yosys inferred one
`$dff` from the same block.

## Classification and confidence

Classification: agreement.
Confidence: L4.

## Lean implication

Within one procedural process, assignment order is semantically significant.
The common semantics can model later blocking assignments as updating the
current state and later nonblocking assignments as replacing the pending
update for that target.

## Raw evidence

`results/latest/cases/driver_04_repeated_blocking/`
`results/latest/cases/driver_05_same_block_nba/`
