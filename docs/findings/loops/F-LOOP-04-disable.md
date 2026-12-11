# F-LOOP-04: Named-Block Disable as Loop Exit

ID: F-LOOP-04
Title: Icarus and Verilator support named-block disable while Yosys rejects the syntax
Category: loops and procedural control
Language mode: IEEE 1364-2005

## Minimal case

`loop_08_disable_named_block` exits a loop using:

```verilog
disable reverse_scan;
```

## Observed results

- Icarus: `09`.
- Verilator generated model: `09`.
- Yosys: syntax error at the disable target.

The first four loop iterations execute; the remaining bits stay zero.

## Classification and confidence

Classification: unsupported synthesis construct.
Confidence: L3.

## Lean implication

Named procedural blocks need control-flow identities. Exiting a block is not
the same as exiting a loop, even when it is used to implement early loop exit.

## Raw evidence

`results/latest/cases/loop_08_disable_named_block/`
