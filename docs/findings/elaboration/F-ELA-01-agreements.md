# F-ELA-01: Parameter, Generate, Defparam, and Port-Width Agreement

ID: F-ELA-01  
Title: Core elaboration cases agree despite different internal representations  
Category: elaboration  
Language mode: IEEE 1364-2005

## Minimal cases

- `ela_01_parameter_override`
- `ela_02_generate_loop`
- `ela_03_port_width_mismatch`
- `ela_04_defparam`

## Observed results

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| Named `WIDTH=8` override | A5 | A5 | 8-bit ports |
| Four-iteration reverse generate | B | B | Accepted |
| 8-bit actual to 4-bit ports | 05 | 05 | 05-shaped connection; cell ports resized to 4 |
| `defparam WIDTH=8` | A5 | A5 | Parameterized 8-bit module |

Yosys logged that it resized the mismatched instance ports from 8 to 4 bits.
The final top-level output had upper bits tied to zero. Runtime outputs agree,
but the elaboration mechanism is not identical.

## Classification and confidence

Classification: agreement with distinct elaboration mechanisms.  
Confidence: L3.

## Lean implication

Elaboration should expose port-width conversion and instance resizing as
explicit steps. Agreement on this probe does not justify erasing the
intermediate representations.

## Raw evidence

`results/latest/cases/ela_01_parameter_override/`  
`results/latest/cases/ela_02_generate_loop/`  
`results/latest/cases/ela_03_port_width_mismatch/`  
`results/latest/cases/ela_04_defparam/`
