# F-ANNOT-06: Verilator Lint Controls

ID: F-ANNOT-06
Title: Verilator lint_off/lint_on suppress selected diagnostics without changing behavior
Category: annotations and diagnostics
Language mode: IEEE 1364-2005

## Minimal case

`annot_05_verilator_lint_control` surrounds a width-changing assignment with:

```verilog
/* verilator lint_off WIDTH */
...
/* verilator lint_on WIDTH */
```

It also suppresses `DECLFILENAME`.

## Observed results

- The `WIDTH` diagnostic was suppressed.
- `DECLFILENAME` was suppressed.
- Unrelated `STMTDLY` and `UNUSED` warnings remained.
- Icarus, Verilator, and Yosys all produced `y=05`.

## Classification and confidence

Classification: tool-specific diagnostic annotation.
Confidence: L3.

## Lean implication

Annotation handling has an observable diagnostic channel distinct from value
semantics. Diagnostics should not be discarded when they are the only effect
of a directive.

## Raw evidence

`results/latest/cases/annot_05_verilator_lint_control/`
