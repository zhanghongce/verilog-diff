# F-DECL-02: default_nettype none

ID: F-DECL-02
Title: Icarus and Verilator reject implicit nets under default_nettype none while Yosys still infers one
Category: declarations
Language mode: IEEE 1364-2005

## Minimal case

The same undeclared net appears under:

```verilog
`default_nettype none
```

## Observed results

- Icarus: rejected the undeclared `implicit_signal`.
- Verilator: rejected with "implicit disabled with `default_nettype`".
- Yosys: accepted and evaluated `y=01`.

The tested Yosys profile does not honor the directive as a prohibition. The
confirmed result is version/default-profile specific.

## Classification and confidence

Classification: front-end directive divergence.
Confidence: L3.

## Lean implication

Net-inference policy must include both the source directive and the tool
profile. The parser cannot assume that `default_nettype none` is universally
enforced.

## Raw evidence

`results/latest/cases/decl_02_default_nettype_none/`
