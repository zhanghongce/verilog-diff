# F-DRIVER-08: Top-Level and Submodule Output Drivers

ID: F-DRIVER-08
Title: Hierarchy does not remove the three-way conflict between continuous and submodule output drivers
Category: drivers and elaboration
Language mode: IEEE 1364-2005

## Minimal case

A top-level continuous assignment drives `y=0`, while an instantiated module
also drives the same net to 1.

## Observed results

| Tool | Result |
|---|---|
| Icarus | X |
| Verilator | 1 |
| Yosys | 0 |

The same X/1/0 pattern appears for two direct continuous assignments, so module
port connection does not normalize the disagreement.

## Classification and confidence

Classification: net-resolution divergence across hierarchy.
Confidence: L3.

## Lean implication

Hierarchical elaboration must retain output-driver contributions until net
resolution. Flattening that chooses a single connection loses behavior.

## Raw evidence

`results/latest/cases/driver_09_module_output_conflict/`
