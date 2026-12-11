# F-SCHED-03: Same-Time Initial-Block Race

ID: F-SCHED-03  
Title: Two legal initial-block orders produce opposite final values  
Category: scheduling  
Language mode: IEEE 1364-2005

## Minimal case

`corpus/sched_01_two_initial_race/sources/tb.v`

One initial block writes `value = 0`; another writes `value = 1` at the same
simulation time. A nonblocking sentinel observes the result after the active
region.

## Observed results

- Icarus: `after_active value=1` in all 10 runs.
- Verilator: `after_active value=0` in all 10 runs.

Each tool was deterministic within this run set, but they selected different
orderings. The source does not define which writer wins.

## Normative reference

IEEE 1364-2005 permits indeterminate ordering between distinct processes
scheduled in the same region.

## Classification and confidence

Classification: specification-permitted nondeterminism with different observed
choices.  
Confidence: L3.

## Lean implication

Represent the race as a set or relation of allowed outcomes. If a tool profile
requires exact scheduling, model that order as an additional profile property
rather than as language-level determinism.

## Raw evidence

`results/latest/cases/sched_01_two_initial_race/`
