# Verified Common Verilog Subset

## Definition

This is the conservative, tested subset for which the Baseline A tools accepted
the source and agreed on the observable result or synthesized structure:

- Icarus Verilog 11.0
- Verilator 4.038
- Yosys 0.51+46, using `read_verilog`, `proc`, and `opt`

Agreement here means version-specific agreement on the probe corpus. It is not
a claim that this is every agreed construct in IEEE 1364-2005.

The subset targets synthesizable RTL and uses only defined 0/1 runtime values.
It excludes constructs whose behavior depends on X/Z, timing, scheduling races,
initial contents, multiple drivers, or tool-specific pragmas.

## Common RTL Core

### Language and preprocessing

- IEEE 1364-2005 syntax.
- Tool-independent preprocessor use only.
- No reliance on `YOSYS`, `VERILATOR`, or `__ICARUS__`.
- No synthesis pragmas or blackbox attributes.

### Modules and declarations

- Modules with explicit top-level module names.
- ANSI-style ports with explicit directions and widths.
- `output reg` when an output is assigned procedurally.
- Explicit `wire` and `reg` declarations with explicit widths.
- One driver per net or packed-vector bit.
- Internal declarations before executable statements.
- One module definition per identifier.
- No reliance on implicit nets or conflicting wire/reg declarations.

Explicit wires, regs, functions, and tasks can be referenced before their
module-item definition in the tested tools, but declare-before-use remains the
safest source convention.

### Parameters and elaboration

- Integer parameters and localparams.
- Named parameter overrides.
- `defparam` in the tested simple-width case.
- `genvar` generate loops.
- Explicit port connections.

### Values and literals

- Known logic values 0 and 1.
- Packed vectors with explicit widths.
- Explicitly sized based literals such as `8'hA5`, `4'b0011`, and
  `8'sd12`.
- Unsized decimal integers in ordinary arithmetic.
- No unsized based literal whose bit 31 is significant.

### Expressions

- In-range bit-selects and part-selects.
- Concatenation.
- `$signed` and `$unsigned`.
- Signed and unsigned extension, truncation, and context sizing.
- Addition and multiplication with explicit widths.
- Division and modulo with nonzero denominators.
- Signed and unsigned comparison, including mixed-signed comparison.
- Equality and inequality on known 0/1 values.
- Ternary expressions with known conditions.
- Left shifts and logical/arithmetic right shifts with known counts.
- Shift counts equal to or greater than the operand width.
- Basic positive, zero, and negative-exponent power behavior.
- Two's-complement wraparound at fixed width.

### Combinational processes

- `always @*`.
- Blocking assignments.
- Complete `if`/`else` and `case` behavior.
- Multiple assignments within one process, where the final effective
  assignment wins.
- Constant-bound `for` loops.
- Constant `repeat` loops.
- `while` loops only inside constant functions.

### Sequential processes

- `always @(posedge clk)`.
- Nonblocking assignments to registers.
- Several nonblocking assignments within one process, where the last pending
  update to a target wins.
- Constant-bound `for` loops assigning packed-vector bits.
- No reliance on the initial value of a register.

### Functions

- Nonrecursive functions.
- At least one explicit input, as required by Icarus 11.0.
- Explicit return and input widths.
- Signed and unsigned function arguments.
- Signed and unsigned return extension.
- Functions defined before or after their call.
- Inputs without a range when scalar one-bit input behavior is intended.

### Tasks

- Nonrecursive, non-delayed tasks.
- Input and output arguments.
- Simple tasks called from combinational logic.
- Function and task definitions in module-item order.

The documented all-three task core is deliberately small. Extended
copy-in/copy-out, inout aliasing, and same-process scheduling are supported by
both simulators but were not established as a Yosys semantic oracle.

### Control flow

- `if`/`else`.
- Complete `case` and `casez` behavior on fully known selectors and patterns.
- An explicit `default` is recommended; incomplete case interpretation is
  outside the subset.
- Constant loop bounds.
- SystemVerilog `for (integer i = 0; ...)` when IEEE 1800-2012 mode is
  explicitly selected.

### Hierarchy

- Simple parent/child module instantiation.
- Explicit-width named port connections.
- Named parameter overrides.
- Generate hierarchy.

In-range port connections should be used in the core. The width-mismatch probe
agreed on final values but emitted different diagnostics and intermediate
resize behavior.

## Constructs Outside the Common Subset

### Value and arithmetic exclusions

| Excluded feature | Reason |
|---|---|
| X/Z variables | Icarus is four-state; Verilator collapses variable X/Z to zero in tested cases |
| Initial register values | Icarus observes X; Verilator observes 0 |
| Division/modulo by zero | Icarus X; Verilator 0 |
| Out-of-range selects/indices | Icarus X; Verilator behaves modulo-like in probes |
| Unsized based literals with bit 31 set | Yosys sign-extends; simulators zero-extend |
| Unsigned unary-minus base of `**` in wider context | Verilator `fc04`; Icarus/Yosys `0004` |
| Unknown ternary condition or case selector | Four-state branch merge differs from two-state selection |
| Shift/repeat counts containing X/Z | Icarus X propagation differs from Verilator two-state behavior |

### Process and timing exclusions

| Excluded feature | Reason |
|---|---|
| `#` delays | Icarus times them; Verilator erases them |
| Initial-block nonblocking semantics | Verilator converts initial NBAs to immediate behavior |
| Cross-process races | Tool-specific winner selection |
| Multiple continuous or procedural drivers | Four-state X versus first/last-driver policies |
| Tri-state buses and strengths | Z and strength support differs |
| `wand`, `wor`, `pullup` | Unsupported or interpreted differently |
| `fork`/`join` | Verilator and Yosys do not support the tested form |
| Simulation-only `$finish` in synthesis sources | Yosys rejects it as a front-end outcome |
| Timed `forever` loops | Icarus toggles; Verilator erases delay; Yosys may leave output unconnected |

### Callable exclusions

| Excluded feature | Reason |
|---|---|
| Zero-input functions | Icarus rejects; Verilator/Yosys accept |
| Static function/task locals | Icarus preserves; Verilator resets per call in probes |
| Recursive functions/tasks | Verilator rejects; Yosys function recursion crashed |
| Function/task side effects on module globals | Not established across all synthesis paths |
| Unassigned task outputs | Icarus unchanged or X; Verilator zero |
| Nonblocking assignment to task output | Icarus copies X; Verilator exposes updated value |
| Delayed tasks | Timing differs |
| Side-effecting actual arguments | Icarus evaluates left-to-right; Verilator right-to-left |

### Loop exclusions

| Excluded feature | Reason |
|---|---|
| Runtime-bounded `for`/`while`/`repeat` in synthesis | Yosys rejects dynamic bounds |
| `while` in `always` | Yosys only accepts while in constant functions |
| Named-block `disable` as loop exit | Yosys syntax rejection |
| `break`/`continue` | Icarus 11.0 rejects break; Yosys rejects both |
| `do-while` | Icarus/Verilator accept; Yosys rejects |

### Declaration exclusions

| Excluded feature | Reason |
|---|---|
| Implicit nets under `default_nettype none` | Icarus/Verilator reject; Yosys accepts |
| Undeclared procedural lvalues | Icarus/Verilator reject; Yosys infers scalar nets |
| Procedural assignment to output wire without `reg` | Icarus/Verilator reject; Yosys accepts |
| Duplicate wire declarations | Icarus rejects; Verilator/Yosys accept |
| Same identifier as wire and reg | Icarus/Verilator reject; Yosys accepts |
| Late non-ANSI port declarations | Icarus rejects; Verilator/Yosys accept |
| Declaration after a block statement | Rejected by all tested Verilog-2005 modes |

### Annotation exclusions

| Excluded feature | Reason |
|---|---|
| `full_case` | Simulation ignores; Yosys changes latch/don't-care interpretation |
| `parallel_case` | Simulation first-match; Yosys annotation produces don't-care on overlap |
| `translate_off/on` | Icarus/Verilator do not filter as Yosys does |
| `(* blackbox *)` with a body | Simulators execute body; Yosys removes it |
| Verilator `lint_off/on` | Diagnostic-only and tool-specific |

## Evidence Map

| Area | Representative agreement probes |
|---|---|
| Width and signed arithmetic | `arith_01`, `arith_02`, `arith_03`, `arith_05`, `arith_06` |
| Basic power | `arith_10`, excluding unsigned unary-minus context |
| Parameters/generate | `ela_01`, `ela_02`, `ela_04` |
| Assignment ordering within a process | `driver_04`, `driver_05` |
| Function width/signedness | `func_01`, `func_02`, `func_05` |
| Synthesizable task | `task_09` |
| Constant loops | `loop_01`, `loop_02`, `loop_04`, `loop_09` |
| Loop-local declaration in 1800-2012 | `loop_13` |

## Reasonable Extensions Requiring More Evidence

The following are likely safe in a larger common subset but were not promoted
without an explicit all-three evaluation probe:

- Bitwise and reduction operators over known 0/1 values.
- `casex` with selectors restricted to known 0/1 values.
- Explicit reset behavior for sequential registers.
- Signed and unsigned port declarations at hierarchy boundaries.
- Multi-bit parameter arithmetic beyond the tested widths.
- Verilator lint controls as diagnostic-only annotations.

## Scope of the Claim

This subset is intentionally narrower than "all legal synthesizable Verilog."
It is the safer checked region for the three Baseline A tools.

The next validation step should be a single end-to-end RTL smoke test containing
exactly the core listed above, followed by newer-tool sensitivity runs to see
which exclusions are stable across releases.

Use `./tools/check_subset design.v --tools` to check a provided source against
this subset; see `docs/subset-checker.md` for details and limitations.
