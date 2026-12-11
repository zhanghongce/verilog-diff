# F-ARITH-05: Verilator Power Context After Unsigned Unary Minus

ID: F-ARITH-05
Title: Verilator produces a different 16-bit result for unsigned unary-minus followed by power
Category: arithmetic
Language mode: IEEE 1364-2005

## Minimal case

```verilog
assign y = (-8'd2) ** 2;
```

The assignment target is 16 bits.

## Observed results

| Expression | Icarus | Verilator | Yosys |
|---|---:|---:|---:|
| `(-8'd2) ** 2` | `0004` | `fc04` | `0004` |
| `-(8'd2 ** 2)` | `fffc` | `fffc` | `fffc` |
| `(-8'sd2) ** 2` | `0004` | `0004` | `0004` |
| `$signed(8'hfe) ** 2` | `0004` | `0004` | `0004` |
| `$signed(4'h8) ** 3` | `fe00` | `fe00` | `fe00` |
| `16'hfffe ** 2` | `0004` | `0004` | `0004` |

The divergence is limited to an unsigned unary-negated power base in a wider
assignment context.

Icarus and Yosys appear to evaluate the 8-bit unsigned power first and extend
the 8-bit result: `fe ** 2 mod 256 = 04`, then `0004`.

Verilator appears to extend the unsigned negated base to the 16-bit assignment
context before squaring: `fffe ** 2 mod 65536 = fc04`.

An explicitly signed unary base does not differ because sign extension
preserves the mathematical value -2 before squaring.

## Classification and confidence

Classification: expression-context interpretation difference.
Confidence: L4 for the observation; exact standards classification remains
open.

## Lean implication

Power needs explicit operand-context rules. The model cannot use one generic
operator-precedence tree and assume all tools propagate assignment width to
every power operand.

## Raw evidence

`results/latest/cases/arith_12_power_context/`
`results/latest/cases/arith_10_power/`
