# F-NET-02: High Impedance, Weak Drivers, and Wired Nets

ID: F-NET-02  
Title: Z and strength semantics are reduced or unsupported outside Icarus  
Category: nets  
Language mode: IEEE 1364-2005

## Minimal cases

- `net_02_tristate`
- `net_03_undriven_wire`
- `net_04_wired_logic`
- `net_05_pullup_strength`

## Observed results

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| Disabled tri-state | Z | 0 | Accepted; mux inferred |
| Undriven wire | `zzzzzzzz` | `00000000` | Not run |
| `wand`/`wor` | Wired AND=0, OR=1 | Unsupported | Wired reduction logic inferred |
| Strong 0 plus pull-up 1 | 0 | Unsupported | Parse rejected |

Icarus preserves Z and resolves drive strength. Verilator's two-state model has
no numeric Z observation and rejects explicit weak-driver primitives in the
tested release. Yosys accepts some generalized net constructs but not the
tested `pullup` syntax.

## Normative reference

IEEE 1364-2005 net types, high-impedance values, and drive-strength resolution.

## Classification and confidence

Classification: intentional value-domain limitation and unsupported feature.  
Confidence: L3.

## Lean implication

The value type needs Z and optional strength metadata. Net resolution should be
a separate semantic layer from bitwise Boolean operators.

## Raw evidence

`results/latest/cases/net_02_tristate/`  
`results/latest/cases/net_03_undriven_wire/`  
`results/latest/cases/net_04_wired_logic/`  
`results/latest/cases/net_05_pullup_strength/`
