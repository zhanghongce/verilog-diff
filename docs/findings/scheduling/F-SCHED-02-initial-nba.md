# F-SCHED-02: Nonblocking Assignment in an Initial Block

ID: F-SCHED-02  
Title: Verilator converts initial-block NBA behavior to immediate updates  
Category: scheduling  
Language mode: IEEE 1364-2005

## Minimal cases

- `proc_01_nba_ordering`
- `proc_02_nba_strobe`
- `sched_03_multiple_nba`

## Observed results

For `a <= 1; b <= a;`, Icarus reports active-region `a=0 b=0` and settled
`a=1 b=0`. Verilator reports `a=1 b=1` in both observations.

For multiple pending updates to one variable, Icarus reports active `0` and
settled `1`; Verilator reports `1` in both regions.

Verilator emitted `INITIALDLY`, warning that the nonblocking assignment was
treated as an immediate delayed assignment in an initial block.

## Normative reference

IEEE 1364-2005 assignment scheduling and nonblocking update regions. Verilator
4.038 `INITIALDLY` diagnostic.

## Classification and confidence

Classification: intentional tool-specific scheduling behavior.  
Confidence: L4.

## Lean implication

Nonblocking assignment should be a deferred effect in the common model.
A Verilator compatibility profile may collapse that effect in initial blocks,
but this must remain visible.

## Raw evidence

`results/latest/cases/proc_01_nba_ordering/`  
`results/latest/cases/proc_02_nba_strobe/`  
`results/latest/cases/sched_03_multiple_nba/`
