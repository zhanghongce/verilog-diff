# F-DRIVER-01: Constant and High-Impedance Driver Pairs

ID: F-DRIVER-01
Title: Continuous drivers are resolved four-state by Icarus, last-driver by Verilator, and first-driver by Yosys
Category: drivers
Language mode: IEEE 1364-2005

## Minimal case

`corpus/driver_01_constant_resolution/sources/dut.v`

Each output is a wire with two continuous assignments.

## Observed results

| Driver pair | Icarus | Verilator | Yosys |
|---|---|---|---|
| `0, 0` | 0 | 0 | 0 |
| `1, 1` | 1 | 1 | 1 |
| `0, 1` | X | 1 | 0 |
| `1, 0` | X | 0 | 1 |
| `Z, 0` | 0 | 0 | Z |
| `Z, 1` | 1 | 1 | Z |
| `Z, Z` | Z | 0 | Z |
| `0, Z` | 0 | 0 | 0 |

Icarus follows four-state net resolution. Verilator selected the later
assignment for both conflicting and high-impedance cases. Yosys selected the
first assignment and did not resolve a later strong driver against an earlier
Z in this probe.

## Classification and confidence

Classification:

- Icarus: four-state resolution.
- Verilator: last-driver model.
- Yosys: first-driver interpretation in the tested evaluation.

Confidence: L4 for the observation; the general Yosys policy requires more
probes.

## Lean implication

A driver set should be retained until an explicit resolution function is
chosen. Resolving each assignment immediately to one value loses information
needed for Icarus behavior.

## Raw evidence

`results/latest/cases/driver_01_constant_resolution/`
