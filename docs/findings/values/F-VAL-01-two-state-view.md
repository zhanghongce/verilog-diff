# F-VAL-01: Four-State Versus Two-State Variable Behavior

ID: F-VAL-01  
Title: Verilator's two-state variable view changes operator observations  
Category: values  
Language mode: IEEE 1364-2005  

## Minimal case

`corpus/val_02_xz_operators/sources/tb.v`

A four-bit variable is assigned `4'b10xz`, then used in bitwise, reduction, and
logical expressions.

## Observed results

| Expression | Icarus 11.0 | Verilator 4.038 |
|---|---|---|
| Variable `v` | `10xz` | `0000` |
| `~v` | `01xx` | `1111` |
| `v & 1111` | `10xx` | `0000` |
| `|v` | `1` | `0` |
| `!v` | `0` | `1` |

Verilator is not simply assigning the same four-state value and formatting it
differently. The changed X/Z representation changes downstream operator
results.

Constant-expression probes are more nuanced. `val_03_unknown_equality`
showed that both tools produced X for `==` on equal X/Z constants and agreed
on `===`/`!==`. A Lean model therefore needs an evaluated value semantics,
not only a broad "Verilator is two-state" label.

## Normative reference

IEEE 1364-2005 four-state logic values and operator semantics; Verilator 4.038
manual discussion of unknown states and its two-state implementation.

## Classification and confidence

Classification: intentional tool-specific value domain.  
Confidence: L3.

## Lean implication

Parameterize the value domain and include X/Z even when evaluating a
two-state-oriented Verilator profile. Preserve any tool-specific rule for
constant evaluation separately from variable storage.

## Open questions

Probe `--x-assign`, `--x-initial`, and newer Verilator unknown-state modes.
