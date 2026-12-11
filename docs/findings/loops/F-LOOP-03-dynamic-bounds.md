# F-LOOP-03: Runtime-Bounded Loops

ID: F-LOOP-03
Title: Runtime-bounded for, while, and repeat loops simulate identically but are rejected by Yosys
Category: loops and synthesis
Language mode: IEEE 1364-2005

## Minimal cases

- `loop_05_dynamic_for`
- `loop_06_dynamic_while`
- `loop_07_dynamic_repeat`

## Observed results

With runtime count 5:

| Loop | Icarus | Verilator | Yosys |
|---|---:|---:|---|
| `for (i=0; i<count; i=i+1)` | `09` | `09` | Rejected: loop condition not constant |
| `while (i<count)` | `09` | `09` | Rejected: while outside constant function |
| `repeat(count)` | `09` | `09` | Rejected: repeat count not constant |

Verilator lint and generated simulation accept these loops, with an
`UNOPTFLAT` circular-feedback warning in the testbench. Verilator is being used
as a simulator here, not as a synthesis success oracle.

## Classification and confidence

Classification: simulation/synthesis subset divergence.
Confidence: L3.

## Lean implication

Dynamic loop bounds require a runtime loop relation. A synthesis interpretation
may additionally require statically bounded iteration, producing a rejection
or an unrolling obligation rather than a silent result.

## Raw evidence

`results/latest/cases/loop_05_dynamic_for/`
`results/latest/cases/loop_06_dynamic_while/`
`results/latest/cases/loop_07_dynamic_repeat/`
