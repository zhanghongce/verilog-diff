# Lean Semantic Handoff

## Purpose

The Lean model is not a claim that one Verilog semantics is universal. It is a
profile-parameterized semantic core plus explicit treatment of behavioral
differences discovered by the probe corpus.

The compile-checked skeleton is in `lean/VerilogSemantics.lean`. It currently
models:

- Four-state versus two-state-zero value domains.
- Unknown versus zero initial storage.
- Timed versus ignored delays.
- Unknown versus modulo out-of-range indexing.
- Unknown versus zero division-by-zero results.
- Deferred versus immediate initial-block nonblocking assignment.
- Four-state net resolution versus first-driver and last-driver behavior.
- Unsized based literal extension: zero versus sign.
- Power base context after unsigned unary minus.
- Four-state, Boolean-OR-like, and first-driver tri-state conflicts.
- First-process, last-process, and constant-first cross-process NBA behavior.
- Static-persistent versus per-call callable-local lifetime.
- Left-to-right versus right-to-left actual-argument evaluation.
- X versus immediate-visible nonblocking task outputs.
- Implicit-net policy, including acceptance under `default_nettype none`.
- Rejection versus scalar inference for undeclared procedural assignment
  targets.
- Duplicate-wire and conflicting wire/reg declaration policies.
- Dynamic-loop support, while-in-always support, named-block disable, and
  SystemVerilog break/continue/do-while availability.
- Timed `forever` behavior: simulation toggling versus Yosys acceptance with
  an unconnected output.
- `full_case`/`parallel_case` handling: ignored, assertion-checked, or
  converted into synthesis assumptions.
- `translate_off` filtering and blackbox module interpretation.

## Semantic axes

| Axis | Icarus 11.0 | Verilator 4.038 | Yosys 0.51+46 |
|---|---|---|---|
| Native simulation | Yes | Yes, generated C++ | No native full simulation profile used |
| Value domain | Four-state | Two-state-zero view | RTLIL four-state/symbolic representation |
| Uninitialized reg | X | 0 | No runtime initial value asserted |
| `#` delays | Timed | Ignored | Ignored for synthesis |
| Out-of-range select/read | X | Modulo-like alias | Not established |
| Division by zero | X | 0 | Not established |
| Initial-block NBA | Deferred region | Converted to immediate behavior | Not a simulation oracle |
| Conflicting continuous drivers | X resolution | Last driver in tested case | Constant 0 from first driver in tested case |
| Unsized based literal with bit 31 one | Zero-extend | Zero-extend | Sign-extend in probes |
| `(-8'd2) ** 2` widened to 16 bits | `0004` | `fc04` | `0004` |
| Enabled 0/1 tri-state conflict | X | 1 | First driver |
| Cross-process NBA scheduling 0 then 1 | 0 | 1 | Constant 0 synthesis |
| Static function/task local call sequence | `1,2,3` | `1,1,1` | Not modeled as runtime |
| Side-effecting actual order | Left-to-right | Right-to-left | Not established |
| Recursive automatic callable | Supported | Unsupported | Function probe crashed |
| Nonblocking task output | Copy occurs before update: X | Updated value visible | Not established |
| Implicit net under `default_nettype none` | Rejected | Rejected | Accepted as scalar in probe |
| Undeclared procedural lvalue | Rejected | Rejected | Inferred as scalar net |
| Duplicate identical wire declaration | Rejected | Accepted | Accepted |
| Same name as wire and reg | Rejected | Rejected | Accepted |
| Dynamic-bound procedural loops | Accepted | Accepted in simulation/lint | Rejected for synthesis |
| Constant while inside `always` | Accepted | Accepted | Rejected outside constant functions |
| Named-block disable as loop exit | Accepted | Accepted | Syntax rejected |
| break/continue in 1800-2012 | `break` unsupported | Accepted | Rejected |
| do-while in 1800-2012 | Accepted | Accepted | Syntax rejected |
| Timed `forever` loop | Toggles over time | Delay erased in lint | Accepted with unconnected output |
| `full_case` / `parallel_case` default | Ignored | Ignored | Synthesis attributes |
| `full_case` / `parallel_case` with `--assert` | Not applicable | Runtime assertion | Not a simulation mode |
| `translate_off` region | Kept as comments | Kept in tested simulation | Removed from synthesis |
| `(* blackbox *)` module | Body executes | Body executes | Body replaced by blackbox interface |
| `fork` / `join` | Accepted | Unsupported | Unsupported |
| `pullup` | Accepted and resolved | Unsupported | Unsupported by tested front end |

The Yosys row is deliberately narrow. Yosys elaborates and transforms the
design but does not provide the same runtime oracle as the two simulators.

## Modelling requirements

1. Represent width and signedness separately from raw bits.
2. Keep a four-state value type available even for two-state tool profiles.
3. Parameterize initial storage, delay, indexing, division-by-zero, scheduling,
   and driver-conflict policies.
4. Represent nonblocking assignment as a deferred effect in the general
   semantics; a profile may collapse it for Verilator compatibility.
5. Model races as sets or traces of allowed observations rather than choosing
   one scheduler order in the common semantics.
6. Keep elaboration/synthesis transforms in a distinct interpretation layer
   from event-driven execution.
7. Treat unsupported language constructs as an explicit front-end result, not
   an arbitrary semantic value.
8. Include observations such as X, Z, zero, and rejection as first-class
   semantic outcomes.
9. Keep unsized literal width and extension policy separate from operator
   context.
10. Treat power-base context as a profile property rather than assuming every
    tool widens a unary-negated base identically.
11. Track drivers per bit and retain source-process identity for procedural
    updates.
12. Separate static callable storage from automatic invocation frames.
13. Keep actual-argument evaluation order and task output copy-back timing
    explicit in the effect semantics.
14. Resolve module symbol declarations before module-item bodies, while keeping
    implicit-net inference and duplicate-declaration checks profile-specific.
15. Keep simulation loop execution separate from synthesis loop unrolling and
    realizability checks.
16. Apply synthesis pragmas as interpretation-layer transformations, not as
    ordinary comments visible only to a parser.

## Compile checks

The scaffold proves representative inequalities for:

- Division by zero: Icarus X versus Verilator zero.
- Out-of-range select: Icarus X versus Verilator modulo-like selection.
- Delay: Icarus observes 10 versus Verilator 0.
- Initial state: Icarus X versus Verilator zero.
- Conflicting continuous drivers: all three Baseline A profiles produce
  different values.
- Unsized based high-bit extension: Icarus zero versus Yosys sign.
- Unsigned unary-minus power context: Icarus `0004` versus Verilator `fc04`.
- Tri-state conflict: Icarus X, Verilator OR-like 1, Yosys first driver.
- Cross-process NBA: Icarus 0, Verilator 1, Yosys constant 0.
- Static callable local: Icarus persists `1,2,3`; Verilator repeats `1`.
- Side-effecting actual order: Icarus `1,2`; Verilator `2,1`.
- Nonblocking task output: Icarus X; Verilator immediate value.
- `default_nettype none`: Icarus/Verilator reject; Yosys accepts.
- Duplicate wire declaration: Icarus rejects; Verilator accepts.
- Undeclared procedural lvalue: Icarus rejects; Yosys infers a scalar net.
- Dynamic loop: Icarus/Verilator support; Yosys synthesis rejects.
- Named-block disable: Icarus/Verilator support; Yosys rejects.
- Verilator supports break/continue; tested Icarus/Yosys profiles do not.
- Timed forever: Icarus toggles; Yosys accepts with an unconnected output.
- `parallel_case` overlap: Icarus/Verilator select first match; Yosys makes the
  annotated result don't-care.
- `translate_off`: Icarus X, Verilator last-driver 0, Yosys filtered 0.
- blackbox: simulators execute the body; Yosys cannot evaluate the output.

Run:

```sh
cd lean
lake build
```

## Formalization backlog

The next model increment should add:

- A reusable width-inference algorithm covering every arithmetic operator.
- Signed extension, truncation, mixed-sign comparisons, and division overflow.
- A stratified event model with active, inactive, and NBA regions.
- A small abstract syntax with elaboration into width-aware expressions.
- Trace semantics for continuous assignments and net resolution.
- Explicit front-end acceptance and diagnostic outcomes.
- A translation-validation bridge for the executable probe corpus.
- Callable frames, static storage, argument modes, and copy-back scheduling.
- A declaration environment with forward resolution, inferred-net events, and
  duplicate/conflict diagnostics.
- A loop semantics parameterized by runtime execution versus bounded synthesis
  unrolling, with explicit unsupported-control outcomes.
- Annotation and pragma handling as a distinct preprocessing/elaboration layer.
