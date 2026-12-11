# F-ANNOT-05: Blackbox Attribute

ID: F-ANNOT-05
Title: Yosys honors blackbox by discarding the body, while simulators execute the existing implementation
Category: annotations, synthesis, and elaboration
Language mode: IEEE 1364-2005

## Minimal case

An inverter module has an executable body and an explicit:

```verilog
(* blackbox *)
module annotated_inverter(...);
```

Icarus and Verilator produced `y=0` for input `a=1`.
Yosys accepted the module as a blackbox and could not evaluate its output.

## Classification and confidence

Classification: elaboration/synthesis interpretation difference.
Confidence: L3.

## Lean implication

`blackbox` changes the module interpretation from a body semantics to an
uninterpreted interface. Simulation and synthesis profiles need different
elaboration results for the same attribute.

## Raw evidence

`results/latest/cases/annot_04_blackbox_attribute/`
