# F-FUNC-02: Zero-Input Function Acceptance

ID: F-FUNC-02
Title: Icarus rejects zero-input functions while Verilator and Yosys accept them
Category: functions and front end
Language mode: IEEE 1364-2005

## Minimal case

`corpus/func_07_zero_arg_acceptance/sources/tb.v`

```verilog
function [7:0] constant_function;
  begin
    constant_function = 8'ha5;
  end
endfunction
```

## Observed results

- Icarus: rejected with "Functions must have at least one input port."
- Verilator: accepted and returned `A5`.
- Yosys: accepted the front-end input.

## Classification and confidence

Classification: front-end subset difference.
Confidence: L3.

## Lean implication

Callable declarations need an acceptance result before their body semantics.
A function type cannot assume every legal-looking callable has an input port.

## Raw evidence

`results/latest/cases/func_07_zero_arg_acceptance/`
