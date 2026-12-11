# F-SCHED-01: Procedure and Continuous Delays

ID: F-SCHED-01  
Title: Icarus honors delays while Verilator erases them  
Category: scheduling  
Language mode: IEEE 1364-2005

## Minimal cases

- `sched_02_delay_ignored`
- `synth_04_delayed_continuous`

## Observed results

| Probe | Icarus 11.0 | Verilator 4.038 |
|---|---|---|
| Display after `#10` | Time 10 | Time 0 |
| Read delayed continuous assignment at time 2 | X | Not applicable; delay erased |
| Declared DUT input changed to 1 | Output changes after delay | Output changes immediately |

Verilator emitted `STMTDLY: Unsupported: Ignoring delay on this delayed
statement`. Its installed manual states that all delays are ignored, as in
synthesis.

## Normative reference

IEEE 1364-2005 delay-control and event scheduling semantics; Verilator 4.038
manual section "Time".

## Classification and confidence

Classification: intentional synthesis-oriented time semantics.  
Confidence: L4.

## Lean implication

Timed and delay-erased semantics require different execution relations. A
single trace model that silently drops delays cannot represent the Icarus
behavior.

## Raw evidence

`results/latest/cases/sched_02_delay_ignored/`  
`results/latest/cases/synth_04_delayed_continuous/`
