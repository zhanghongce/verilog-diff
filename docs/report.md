# Cross-Tool Verilog Semantics: Baseline A Report

Status: Initial study complete  
Baseline date: 2026-12-11  
Language target: IEEE 1364-2005 plus selected IEEE 1800-2012 probes

## Executive summary

The three tools cannot be treated as interchangeable implementations of one
semantic function. Across 110 executable probes, the study found differences in
front-end acceptance, value representation, initial state, expression edge
cases, event scheduling, net resolution, and synthesis interpretation.

The highest-impact result is that a legal source with conflicting continuous
drivers produced:

| Tool | Observation |
|---|---|
| Icarus Verilog 11.0 | X |
| Verilator 4.038 | 1 |
| Yosys 0.51+46 | constant 0 |

The tools also split on uninitialized storage, Z handling, division by zero,
out-of-range indexing, delays, and nonblocking updates in initial blocks.
The arithmetic extension also found Yosys sign-extension of unsized based
literals and a Verilator power-context difference.
The driver extension showed that repeated assignments inside one process are
consistent, while assignments from separate processes and multiple continuous
drivers remain highly tool-specific.
The callable extension found differences in static-local lifetime, recursion,
task output copy behavior, timing, and actual-argument evaluation order.
The declaration extension found different implicit-net and duplicate-
declaration policies.
The loop extension found simulation/synthesis subset differences and one
accepted Yosys synthesis with an unconnected timed-loop output.
The annotation extension found synthesis pragmas that change Yosys hardware
without changing default simulation behavior.
These are not all specification violations. Several reflect explicit tool
design choices, especially Verilator's synthesis-oriented two-state and
delay-free execution model.

## Baseline

| Component | Version |
|---|---|
| Yosys | 0.51+46, `f92ad7d90` |
| Icarus Verilog | 11.0 |
| Verilator | 4.038 |
| Lean | 4.35.0 |
| Python harness | 3.10.12 |

The complete machine-readable environment and command provenance are in
`results/latest/manifest.json`.

## Method

Each corpus directory contains:

- A `case.json` metadata file naming the language mode, top module, profiles,
  question, timeout, and repetition count.
- Minimal design and testbench sources.
- Optional direct Verilator port-harness metadata when RTL event sentinels are
  sensitive to evaluation order.

The harness executes Icarus simulation, Verilator lint and generated C++
simulation, and Yosys read/elaboration, combinational `eval`, or synthesis. It captures exit status,
normalized observations, diagnostics, source hashes, cell counts, module port
widths, and derived output connectivity. Deterministic probes run at least
three times; the explicit scheduling race ran ten times per simulator.

No profile in the final run had a harness error or timeout. One confirmed
Yosys front-end crash on recursive function evaluation is recorded as a tool
outcome rather than hidden as a harness failure.

## Coverage

| Category | Probes |
|---|---:|
| Front end | 5 |
| Declarations | 14 |
| Loops | 15 |
| Synthesis annotations | 9 |
| Values | 6 |
| Expressions | 4 |
| Procedural assignment | 2 |
| Scheduling | 3 |
| Nets and strengths | 5 |
| Elaboration | 4 |
| Memories | 2 |
| Synthesis-specific | 4 |
| Functions | 7 |
| Arithmetic | 12 |
| Multiple assignment and drivers | 9 |
| Tasks | 9 |
| Total | 110 |

## Key findings

### Front-end acceptance is profile-dependent

Each tool defines a different tool-identification macro. All three rejected a
SystemVerilog `logic` declaration in explicit IEEE 1364-2005 mode and accepted
it in IEEE 1800-2012 mode. Icarus accepted fork/join; Verilator and Yosys did
not. Yosys rejected a simulation testbench when the front end executed
`$finish`.

See:

- [F-FRONT-01](findings/frontend/F-FRONT-01-tool-macros.md)
- [F-FRONT-02](findings/frontend/F-FRONT-02-subset-and-modes.md)

### Four-state behavior changes observable values

For a variable assigned `4'b10xz`:

- Icarus printed `10xz`; bitwise and reduction operations propagated X/Z.
- Verilator printed `0000`; the same operations produced known 0/1 results.
- Uninitialized sequential storage was X in Icarus and 0 in Verilator.
- An unknown ternary condition produced `xxxx` in Icarus and selected the
  false branch in Verilator.

Constant expressions are nuanced: both tools produced X for `==` on equal X/Z
constants and agreed on `===`. The model should distinguish variable-state
representation from constant-expression evaluation.

See:

- [F-VAL-01](findings/values/F-VAL-01-two-state-view.md)
- [F-VAL-02](findings/values/F-VAL-02-uninitialized-register.md)
- [F-EXPR-03](findings/expressions/F-EXPR-03-unknown-control.md)

### Deep arithmetic probes

The arithmetic study tested extension, mixed signedness, logical and
arithmetic shifts, shift boundaries, multiplication, division, modulo, power,
ternary signedness, unary minus, and unknown operands.

All three tools agreed on several subtle rules:

- A signed whole vector sign-extends, but a part-select zero-extends.
- Mixed signed addition uses the narrower expression width before assignment
  extension.
- Assignment context widens the left operand before a shift.
- `>>>` is arithmetic, while `>>` is logical even after a signed operand has
  been sign-extended into a wider context.
- Multiplication operands widen with assignment context, but a concat forces
  self-determined multiplication width.
- Minimum signed divided by -1 wraps at the fixed width rather than producing
  X in the tested cases.
- Basic power, zero exponents, negative exponents, and right-associative
  exponentiation agreed.

Two arithmetic disagreements were confirmed:

1. Yosys extended `'h80000000` and `'hffffffff` to 64 bits with ones when bit
   31 was set. Icarus and Verilator zero-extended the same unsized based
   literals. Explicitly sized literals did not differ.
2. With a 16-bit target, `(-8'd2) ** 2` produced `0004` in Icarus and Yosys
   but `fc04` in Verilator. The explicit signed form `(-8'sd2) ** 2` agreed at
   `0004`.

Unknown shift amounts, addends, and denominators produced X in Icarus and
two-state-zero arithmetic in Verilator.

See:

- [F-ARITH-01](findings/arithmetic/F-ARITH-01-extension-context.md)
- [F-ARITH-02](findings/arithmetic/F-ARITH-02-shifts.md)
- [F-ARITH-03](findings/arithmetic/F-ARITH-03-multiply-divide-power.md)
- [F-ARITH-04](findings/arithmetic/F-ARITH-04-unsized-based-yosys.md)
- [F-ARITH-05](findings/arithmetic/F-ARITH-05-power-context.md)
- [F-ARITH-06](findings/arithmetic/F-ARITH-06-unknown-operands.md)

### Indexing and zero-denominator edge cases differ

- Division or modulo by runtime zero produced X in Icarus and zero in
  Verilator.
- Verilator returned `1` for bit 8 of 8-bit `A5`, while Icarus returned X.
- The same modulo-like behavior appeared for memory reads and writes at index
  four in a four-entry memory.

Negative signed division, modulo, arithmetic right shift, and negative shift
amounts agreed in the tested cases.

See:

- [F-EXPR-01](findings/expressions/F-EXPR-01-out-of-range.md)
- [F-EXPR-02](findings/expressions/F-EXPR-02-divide-zero.md)

### Scheduling differs for delays, initial NBAs, and races

| Source behavior | Icarus | Verilator |
|---|---|---|
| Display after `#10` | Time 10 | Time 0 |
| `a <= 1; b <= a;` in initial | `a=0,b=0` before NBA | `a=1,b=1` immediately |
| Two same-time initial writers | Final value 1 | Final value 0 |

The same-time race is allowed nondeterminism, but the observed schedules are
opposite. Verilator explicitly warned that delayed statements were ignored and
that initial-block NBAs were converted to immediate behavior.

See:

- [F-SCHED-01](findings/scheduling/F-SCHED-01-delays.md)
- [F-SCHED-02](findings/scheduling/F-SCHED-02-initial-nba.md)
- [F-SCHED-03](findings/scheduling/F-SCHED-03-same-time-race.md)

### Net and driver semantics differ materially

- Icarus represented disabled tri-state and undriven wires as Z.
- Verilator observed zero in the same cases.
- Verilator rejected `wand`, `wor`, and `pullup`; Icarus accepted them.
- Yosys accepted `wand`/`wor` but rejected the tested pull-up syntax.

Conflicting continuous drivers produced the three-way X/1/0 split. Multiple
`always` drivers produced 0 in both simulators and behavior equivalent to the
first assignment in Yosys.

See:

- [F-NET-01](findings/nets/F-NET-01-conflicting-drivers.md)
- [F-NET-02](findings/nets/F-NET-02-tristate-and-strength.md)

### Multi-assignment and multi-driver semantics

Repeated assignments within one process agreed across all tested tools:

- Repeated blocking assignments use the final effective assignment.
- Repeated nonblocking assignments to one target use the last pending update.
- Partial assignments after a full-vector assignment update only the selected
  bits.

Drivers from separate assignments or processes diverged:

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| Constant continuous `0,1` | X | Later driver 1 | First driver 0 |
| Enabled tri-state `0,1` | X | Boolean-OR-like 1 | First driver |
| Overlapping slice conflict | X in overlapping bits | Later slice | Evaluator assertion |
| Two-process NBA `0` then `1` | Final 0 | Final 1 | Output optimized to constant 0 |
| Top continuous 0 plus child output 1 | X | 1 | 0 |

For high-impedance pairs, Icarus resolved Z with the enabled value, while
Yosys selected the first driver even when it was Z. Verilator represented
fully disabled tri-state output as zero in its two-state model.

Verilator rejected explicit Verilog-1995 drive strengths. Yosys rejected the
same front-end syntax. Icarus accepted the source and selected a supply-strength
zero over a strong one.

See:

- [F-DRIVER-01](findings/drivers/F-DRIVER-01-constant-resolution.md)
- [F-DRIVER-02](findings/drivers/F-DRIVER-02-tristate-resolution.md)
- [F-DRIVER-03](findings/drivers/F-DRIVER-03-slice-drivers.md)
- [F-DRIVER-04](findings/drivers/F-DRIVER-04-repeated-assignment.md)
- [F-DRIVER-05](findings/drivers/F-DRIVER-05-cross-process-nba.md)
- [F-DRIVER-06](findings/drivers/F-DRIVER-06-multiple-always.md)
- [F-DRIVER-07](findings/drivers/F-DRIVER-07-strength-conflict.md)
- [F-DRIVER-08](findings/drivers/F-DRIVER-08-module-output-conflict.md)

### Function and task semantics

Basic callable agreement was strong:

- Signed function and task argument conversion.
- Signed return/output extension.
- Task input, output, inout, and aliased actual copying.
- Functions and tasks that read or modify module globals.
- Simple non-recursive tasks inside synthesizable combinational logic.

Important differences were found:

| Behavior | Icarus | Verilator | Yosys |
|---|---|---|---|
| Static function/task local across calls | `1,2,3` | `1,1,1` | Not a runtime oracle |
| Zero-input function | Rejected | Accepted | Accepted |
| Recursive automatic function | `120` | Unsupported | Eval crashed with `SIGSEGV` |
| Recursive automatic task | `120` | Unsupported | Not run |
| Unassigned task output | Unchanged or X depending on task | 0 | Not run |
| Nonblocking task output | Copied back as X | Updated value visible | Not run |
| Task `#5` completion time | 5 | 0 | Not a runtime oracle |
| Two side-effecting actual arguments | Left-to-right | Right-to-left | Not established |

The side-effecting argument result was especially clear: Icarus supplied
`first=1, second=2`, while Verilator supplied `first=2, second=1`. The final
counter was 2 in both tools.

See:

- [F-FUNC-01](findings/functions/F-FUNC-01-widths.md)
- [F-FUNC-02](findings/functions/F-FUNC-02-zero-arg.md)
- [F-FUNC-03](findings/functions/F-FUNC-03-static-auto.md)
- [F-FUNC-04](findings/functions/F-FUNC-04-recursion.md)
- [F-FUNC-05](findings/functions/F-FUNC-05-side-effects.md)
- [F-TASK-01](findings/tasks/F-TASK-01-copy-semantics.md)
- [F-TASK-02](findings/tasks/F-TASK-02-unassigned-output.md)
- [F-TASK-03](findings/tasks/F-TASK-03-nba-output.md)
- [F-TASK-04](findings/tasks/F-TASK-04-static-auto.md)
- [F-TASK-05](findings/tasks/F-TASK-05-delay.md)
- [F-TASK-06](findings/tasks/F-TASK-06-recursion.md)
- [F-TASK-07](findings/tasks/F-TASK-07-argument-order.md)
- [F-TASK-08](findings/tasks/F-TASK-08-synth-task.md)

### Declaration order and implicit inference

Ordinary explicit module-item order is flexible in the tested cases. All three
tools accepted:

- A wire referenced by an assignment before its declaration.
- A reg referenced by an `always` block before its declaration.
- A function called before its definition.
- A task called before its definition.

Implicit inference is much less consistent:

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| Basic undeclared continuous-assignment net | Scalar 0/1 | Scalar 0/1 | Scalar 0/1 |
| Implicit net with `default_nettype none` | Rejected | Rejected | Accepted, scalar |
| 8-bit module output connected to undeclared net | 1 bit, result `01` | 1 bit, result `01` | Eval missing value |
| Undeclared procedural assignment target | Rejected | Rejected | Inferred scalar net |
| Procedural assignment to output declared without `reg` | Rejected | Rejected | Accepted |

Declaration reuse and placement also differ:

| Case | Icarus | Verilator | Yosys |
|---|---|---|---|
| Duplicate identical wire declarations | Rejected | Accepted | Accepted |
| Same identifier as wire and reg | Rejected | Rejected | Accepted |
| Non-ANSI port declarations after procedural body | Rejected | Accepted | Accepted |
| Local declaration after first block statement | Rejected | Rejected | Rejected |

The basic implicit net is always one bit, not the 8-bit width of the signal
being assigned. `A5` therefore truncates to `01`.

See:

- [F-DECL-01](findings/declarations/F-DECL-01-implicit-scalar.md)
- [F-DECL-02](findings/declarations/F-DECL-02-default-nettype-none.md)
- [F-DECL-03](findings/declarations/F-DECL-03-forward-declarations.md)
- [F-DECL-04](findings/declarations/F-DECL-04-implicit-port-width.md)
- [F-DECL-05](findings/declarations/F-DECL-05-procedural-inference.md)
- [F-DECL-06](findings/declarations/F-DECL-06-conflicts-and-blocks.md)

### Loop execution and synthesis

Bounded loops that all tools accepted agreed in the tested cases:

| Loop | Result |
|---|---:|
| Eight-iteration combinational `for` reversing `96` | `69` |
| Constant sequential `for` assigning eight register bits | `96` |
| Constant `repeat(8)` | `69` |
| `while` inside a constant function | `69` |
| Combinational loop with nonblocking bit assignments | `69` |

Synthesis support diverged:

| Loop form | Icarus | Verilator | Yosys |
|---|---|---|---|
| `for` bounded by runtime input | Simulates | Simulates/lints | Rejected: nonconstant condition |
| `while` bounded by runtime input | Simulates | Simulates/lints | Rejected |
| Runtime-count `repeat` | Simulates | Simulates/lints | Rejected |
| Constant-condition `while` in `always` | Simulates | Simulates | Rejected outside constant functions |
| Named-block `disable` as loop exit | Simulates | Simulates | Syntax rejected |
| break/continue in 1800-2012 | `break` unsupported | Accepted | Rejected |
| do-while in 1800-2012 | Accepted | Accepted | Syntax rejected |
| Loop-local integer in `for` initializer | Accepted | Accepted | Accepted |

Verilator lint accepts the dynamic loops as simulation constructs; it is not a
synthesis success oracle. Yosys supports constant `for` and `repeat`, while
inside constant functions, but rejects the tested procedural `while`.

The most important accepted-synthesis difference is the timed `forever` loop:

- Icarus toggles `q` at simulation time.
- Verilator lint accepts it while warning that the delay is ignored.
- Yosys accepts synthesis, but the resulting output `q` has no driver and cannot
  be evaluated.

See:

- [F-LOOP-01](findings/loops/F-LOOP-01-bounded-agreement.md)
- [F-LOOP-02](findings/loops/F-LOOP-02-while-in-always.md)
- [F-LOOP-03](findings/loops/F-LOOP-03-dynamic-bounds.md)
- [F-LOOP-04](findings/loops/F-LOOP-04-disable.md)
- [F-LOOP-05](findings/loops/F-LOOP-05-sv-controls.md)
- [F-LOOP-06](findings/loops/F-LOOP-06-forever.md)

### Synthesis annotations and pragmas

Directive placement matters. For Yosys, `full_case` and `parallel_case`
directives were attached inside the case, after the `case (...)` header:

```verilog
case (select)
  // synopsys parallel_case
  ...
endcase
```

Both `// synopsys`, `// synthesis`, and `(* attribute *)` forms were tested.

Results:

| Annotation | Icarus | Verilator default | Verilator `--assert` | Yosys |
|---|---|---|---|---|
| `full_case` on uncovered select | Ignored, X | Ignored, 0 | Runtime failure | Removes latch, uncovered result X |
| `parallel_case` on overlapping patterns | First match | First match | Runtime failure | Annotated result X/don't-care |
| `translate_off` code | Kept, creating X from two drivers | Kept in tested simulation, later driver 0 | Same | Removed, result 0 |
| `(* blackbox *)` with a body | Executes inverter | Executes inverter | Executes inverter | Body removed; output cannot be evaluated |

Under `--assert`, Verilator aborts with an assertion failure when a full case
has a non-match or parallel patterns have multiple matches. Without `--assert`,
the directives do not change its simulated value.

Verilator-specific `lint_off WIDTH` and `lint_off DECLFILENAME` suppressed those
diagnostics while unrelated warnings remained and behavior stayed unchanged.

See:

- [F-ANNOT-01](findings/annotations/F-ANNOT-01-full-case.md)
- [F-ANNOT-02](findings/annotations/F-ANNOT-02-parallel-case.md)
- [F-ANNOT-03](findings/annotations/F-ANNOT-03-verilator-assert.md)
- [F-ANNOT-04](findings/annotations/F-ANNOT-04-translate-off.md)
- [F-ANNOT-05](findings/annotations/F-ANNOT-05-blackbox.md)
- [F-ANNOT-06](findings/annotations/F-ANNOT-06-verilator-lint.md)

### Incomplete logic retains state and infers hardware

Icarus retained prior values with X startup. Verilator retained prior values
starting from zero. Yosys inferred `$dlatch` for both an incomplete if and an
incomplete case. This connects runtime storage semantics to a synthesis
interpretation rather than treating "no assignment" as a fresh default.

See:

- [F-SYNTH-01](findings/synthesis/F-SYNTH-01-incomplete-logic.md)
- [F-SYNTH-02](findings/synthesis/F-SYNTH-02-multiple-always-delay.md)

## Agreements

The study also found a useful common core:

- Literal extension, truncation, and basic context sizing.
- Signed division, modulo, comparison, and arithmetic right shift.
- Mixed-sign comparison rules and ternary signedness propagation.
- Context-sensitive multiplication widths and power associativity.
- `===` and `!==` in the tested constant expressions.
- Named parameter overrides, defparam, and generate-loop elaboration.
- Function argument truncation and return-width extension.
- A port-width-mismatch example produced the same final value in all tools,
  while Yosys explicitly resized the instance ports.

See:

- [F-AGR-01](findings/agreements/F-AGR-01-core-expressions.md)
- [F-ELA-01](findings/elaboration/F-ELA-01-agreements.md)

## Semantic profiles

The Lean scaffold currently distinguishes:

| Axis | Icarus | Verilator | Yosys |
|---|---|---|---|
| Native event simulation | Yes | Generated C++ | No |
| Values | Four-state | Two-state variable view | RTLIL four-state representation |
| Initial storage | X | 0 | Not asserted |
| Delays | Timed | Ignored | Ignored |
| Out-of-range access | X | Modulo-like in probes | Not established |
| Division by zero | X | 0 | Not established |
| Initial-block NBA | Deferred | Immediate | Not a runtime oracle |
| Driver conflict | Four-state resolve | Last driver | First driver in probe |
| Unsized based extension | Zero | Zero | Sign when bit 31 is one |
| Unsigned unary power context | Self width | Widen before power | Self width |
| Enabled tri-state conflict | Four-state X | Boolean-OR-like 1 | First driver |
| Cross-process NBA 0/1 | First scheduled | Last scheduled | Constant first driver |
| Static callable locals | Persistent | Per-call reset | Not a runtime oracle |
| Actual-argument order | Left-to-right | Right-to-left | Not established |
| Recursive automatic callable | Supported | Unsupported | Probe crashed |
| Nonblocking task output copy | Before update | Immediate update | Not established |
| Implicit net under `default_nettype none` | Rejected | Rejected | Accepted scalar |
| Undeclared procedural lvalue | Rejected | Rejected | Inferred scalar |
| Duplicate identical wire declaration | Rejected | Accepted | Accepted |
| Same name as wire and reg | Rejected | Rejected | Accepted |
| Dynamic-bound procedural loops | Accepted | Accepted in simulation/lint | Rejected for synthesis |
| Named-block disable loop exit | Accepted | Accepted | Rejected |
| break/continue in 1800-2012 | `break` unsupported | Accepted | Rejected |
| do-while in 1800-2012 | Accepted | Accepted | Rejected |
| Timed `forever` loop | Toggles over time | Delay erased in lint | Accepted, output unconnected |
| `full_case` / `parallel_case` default | Ignored | Ignored | Synthesis attributes |
| `full_case` / `parallel_case` with `--assert` | Not applicable | Runtime assertion | Not a simulation mode |
| `translate_off` region | Kept as comments | Kept in tested simulation | Removed for synthesis |
| `(* blackbox *)` module | Body executes | Body executes | Blackbox interface |

These are observed profile points, not exhaustive claims about every construct
or release.

## Lean handoff

`lean/VerilogSemantics.lean` compiles with Lean 4.35.0 and proves twenty-three
representative profile inequalities: division by zero, out-of-range selection,
delay, initial storage, conflicting drivers, unsized based extension, and
unsigned unary-minus power context, plus tri-state and cross-process NBA
resolution, callable-local lifetime, actual-argument order, and nonblocking
task-output copy behavior, implicit-net policy, duplicate declarations, and
procedural lvalue inference, dynamic-loop support, named-block disable,
break/continue support, timed-forever realizability, case pragmas,
translate_off filtering, and blackbox handling.

The immediate modelling requirements are:

1. Width and signedness-aware values.
2. Four-state values with optional Z/strength metadata.
3. Profile-parameterized initial, delay, indexing, division, scheduling,
   driver-conflict, literal-extension, and power-context policies.
4. A deferred NBA effect in the general scheduler.
5. Race outcomes represented as allowed traces or sets.
6. Separate elaboration, execution, and synthesis interpretation layers.
7. Give automatic callables reentrant frames and static callables persistent
   storage.
8. Model actual-argument evaluation and task copy-back as effects with explicit
   ordering.
9. Build a declaration environment before resolving module-item bodies, while
   retaining profile-specific implicit-net and duplicate-declaration checks.
10. Separate runtime loop execution from synthesis unrolling and require an
    explicit realizability result for accepted synthesized loops.
11. Treat synthesis pragmas and attributes as interpretation-layer
    transformations with separate simulation and assertion behavior.

See [lean-semantics.md](lean-semantics.md).

## Limitations

- These results apply to Baseline A, not all tool releases.
- Verilator 4.038 is old and lacks several modern timing features.
- Yosys is not used as a native simulator; synthesis results are interpreted
  from logs, JSON, and connectivity.
- Exact standards-clause citations were not added because no local IEEE
  standards copy was available. Records identify the relevant language topic
  and avoid asserting a clause number.
- Timescale inheritance, task-specific Yosys recursion, formal properties,
  detailed strengths, and a broad SystemVerilog subset remain deferred.
- The out-of-range and conflict results are minimized observations, not a
  complete reverse-engineering of either tool's policy.

## Reproduction

From the project root:

```sh
./harness/run_all
./harness/compare.py
cd lean
lake build
```

The full result index is `results/latest/index.json`; the final manifest is
`results/latest/manifest.json`.
