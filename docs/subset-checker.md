# Verilog Common-Subset Checker

## Usage

Check a source file with static rules:

```sh
./tools/check_subset design.v
```

Specify the language mode and top module:

```sh
./tools/check_subset design.v \
  --language 1364-2005 \
  --top top_module
```

Add non-executing compiler/linter/synthesis probes:

```sh
./tools/check_subset design.v --top top_module --tools
```

Produce machine-readable output:

```sh
./tools/check_subset design.v --top top_module --json
```

Multiple source files can be provided. `--tools` accepts `--tool iverilog`,
`--tool verilator`, or `--tool yosys` to limit the probes.

## Verdicts and exit status

| Verdict | Exit | Meaning |
|---|---:|---|
| `IN_SUBSET` | 0 | No known mismatch-pattern findings were detected |
| `REVIEW_REQUIRED` | 1 | Only context-sensitive warnings were found |
| `OUT_OF_SUBSET` | 1 | At least one definite excluded feature was found |

Input errors return exit status 2.

## What it reports

Every finding contains:

- A stable rule code.
- File, line, column, and source snippet.
- The feature outside or at risk in the common subset.
- The known cross-tool mismatch.
- A portable rewrite or safer source convention.

Examples include X/Z values, delays, initial blocks, multiple drivers,
runtime loop bounds, callable lifetime, implicit declarations, arithmetic edge
cases, and synthesis annotations.

## Tool probes

The checker does not simulate untrusted source. `--tools` performs:

- Icarus compile-only with the selected language mode.
- Verilator lint-only with the selected language mode.
- Yosys `read_verilog`, hierarchy, `proc`, `opt`, and `check -assert`.

This catches syntax, hierarchy, undriven-wire, combinational-loop, and
conflicting-driver problems without executing initial blocks or testbenches.

## Static-analysis limitations

The checker is conservative but intentionally lightweight:

- It is token/rule based rather than a complete Verilog elaborator.
- Included files are not recursively analyzed without tool probes.
- Macro expansion and generate elaboration are not fully evaluated.
- It does not prove that every register has an explicit reset.
- It does not prove task/function call arguments are side-effect free.
- Width and range checks cover simple constant selects and declarations.
- X/Z may be produced indirectly by arithmetic or undriven logic even when no
  X/Z literal appears.
- A clean result is not a formal proof of semantic equivalence.

When a file depends heavily on macros, includes, or generated hierarchy,
combine static checking with `--tools` and inspect the reported probes.

## Rule families

| Prefix | Area |
|---|---|
| `SUB-VALUE` | X/Z, literal sizing, and unknown values |
| `SUB-TIME` | Delays and timing |
| `SUB-INITIAL` | Initial behavior |
| `SUB-FRONTEND` | Language mode and unsupported syntax |
| `SUB-ANNOT` | Synthesis and lint annotations |
| `SUB-LOOP` | Loop bounds and controls |
| `SUB-FUNC` | Function support and lifetime |
| `SUB-TASK` | Task support and outputs |
| `SUB-DECL` | Declarations, ports, and implicit nets |
| `SUB-DRIVER` | Multiple drivers and races |
| `SUB-EXPR` | Arithmetic and indexing edge cases |
| `SUB-CASE` | Incomplete case behavior |
| `TOOL-*` | Compiler/linter/synthesis rejection |

## Tests

```sh
python3 -m unittest discover -s tools/tests -v
```

The fixtures exercise the safe core, hard exclusions, warning-only review, JSON
output, and all three tool probes.
