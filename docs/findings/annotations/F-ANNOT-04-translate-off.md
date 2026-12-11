# F-ANNOT-04: translate_off / translate_on

ID: F-ANNOT-04
Title: Yosys removes translate_off code, Icarus keeps both drivers, and Verilator selects the later driver
Category: annotations and synthesis
Language mode: IEEE 1364-2005

## Minimal case

```verilog
// synopsys translate_off
assign y = 1'b1;
// synopsys translate_on
assign y = 1'b0;
```

## Observed results

| Tool | Result |
|---|---|
| Icarus | `y=X` from two active drivers |
| Verilator generated simulation | `y=0` |
| Yosys | `y=0` after excluding translate_off code |

Icarus treats the directives as ordinary comments. Verilator's documentation
recommends preprocessor guards instead of translate_off/on and did not exclude
the code in this probe. Yosys recognized the region and removed the first
driver.

## Classification and confidence

Classification: synthesis-only directive behavior.
Confidence: L3.

## Lean implication

Front-end filtering must be represented as a preprocessing/elaboration result.
The same source token stream is not fed to every tool.

## Raw evidence

`results/latest/cases/annot_03_translate_off/`
