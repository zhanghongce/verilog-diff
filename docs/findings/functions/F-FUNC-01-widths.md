# F-FUNC-01: Function Width, Signedness, and Default Arguments

ID: F-FUNC-01
Title: Signed return and argument extension agree across all three tools
Category: functions
Language mode: IEEE 1364-2005

## Minimal cases

- `func_01_argument_width`
- `func_02_signed_return_args`
- `func_05_default_input_width`

## Observed results

For `x=8'h88`:

| Function form | Result |
|---|---:|
| 8-bit unsigned argument returning 16-bit unsigned | `0088` |
| 8-bit signed argument returning 16-bit signed | `ff88` |
| 4-bit signed argument receiving `88` | `fff8` |

The 4-bit call truncates to `8` before signed extension. A function input
declared without a range is one bit, so passing `A5` produces `01`.

All three tools agreed on these cases.

## Classification and confidence

Classification: agreement.
Confidence: L4.

## Lean implication

Function arguments and return values require the same width and signedness
model as ordinary expressions. Call conversion happens before function-body
evaluation, and return extension happens at the call site.

## Raw evidence

`results/latest/cases/func_01_argument_width/`
`results/latest/cases/func_02_signed_return_args/`
`results/latest/cases/func_05_default_input_width/`
