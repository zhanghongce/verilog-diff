# F-LOOP-06: Timed Forever Loop

ID: F-LOOP-06
Title: A timed forever loop toggles a simulator output but Yosys accepts synthesis with an unconnected output
Category: loops and synthesis
Language mode: IEEE 1364-2005

## Minimal case

`loop_15_forever_delay` contains:

```verilog
always begin
  #5 q = ~q;
end
```

## Observed results

- Icarus: at time 7, `q=1` after the first delayed toggle.
- Verilator lint: accepted while warning that the delay is ignored.
- Yosys synthesis: accepted without an error.
- Yosys evaluation: could not evaluate `q` because the synthesized output was
  left unconnected.

The Yosys design JSON contained output `q` as a wire with no cell driving it.
This is a particularly important "synthesis accepts it" behavior: acceptance
did not imply a usable hardware implementation matching simulation.

## Classification and confidence

Classification: synthesis interpretation hazard.
Confidence: L3.

## Lean implication

Synthesis acceptance must include a connectivity/realizability obligation.
Reporting only "accepted" would incorrectly equate an unconnected Yosys output
with the Icarus toggling behavior.

## Raw evidence

`results/latest/cases/loop_15_forever_delay/`
