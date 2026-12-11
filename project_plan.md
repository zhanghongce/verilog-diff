# Verilog Cross-Tool Semantics Exploration

## Project Plan

Status: Baseline A executed; next study cycle pending  
Source of scope: `project_scope.md`  
Prepared: 2026-12-11

Execution note: the initial 101-case Baseline A corpus, cross-tool report,
reproducible harness, and compile-checked Lean semantic scaffold have been
completed. Remaining items are version-sensitivity work and the deferred scope
listed in `docs/scope-matrix.md`.

## 1. Objective

Produce a reproducible, evidence-backed account of how Yosys, Icarus Verilog,
and Verilator interpret Verilog differently. Organize the findings so they can
directly inform a Lean model of Verilog semantics.

The project is successful when a reader can:

1. Find whether a language feature is accepted, rejected, warned about, or
   assigned behavior by each tool.
2. Reproduce every claimed difference from a small source case and recorded
   commands.
3. Distinguish specification-defined behavior, specification-permitted
   nondeterminism, tool limitations, and probable tool defects.
4. Identify the semantic choices a Lean model must expose, parameterize, or
   prove sound for a chosen tool profile.

## 2. Scope

### In scope

- Verilog as defined by IEEE 1364-2005, with selected SystemVerilog constructs
  added only when they materially affect the target RTL subset.
- Language acceptance, parsing, preprocessing, elaboration, simulation,
  synthesis, and diagnostic behavior.
- Four-state values, X/Z propagation, widths, signedness, expression contexts,
  assignments, events, scheduling, module connections, and synthesis-specific
  interpretation.
- Small executable probe cases, normalized observations, and minimized
  discrepancies.
- A Lean-facing semantic requirements document and a compile-checked skeleton
  for representative findings.

### Out of scope for this study

- Full IEEE 1364 or IEEE 1800 coverage.
- Analog/mixed-signal Verilog, full timing models, SDF, back-annotation,
  detailed ASIC library semantics, and complete RTL or gate-level timing.
- Commercial simulators or formal tools.
- UVM, verification IP, encrypted IP, and vendor-specific language extensions.
- Building the complete production Lean semantics. The final deliverable is
  the evidence and semantic interface needed to build it.
- Changing a tool's behavior or reporting defects upstream.

### Initial language target

The main matrix targets IEEE 1364-2005. A selected SystemVerilog subset is a
secondary matrix under IEEE 1800-2012 syntax/mode. Every result must state the
language mode actually used; "Verilog" alone is not a sufficient baseline.

## 3. Tool Baselines and Assumptions

The environment currently provides:

| Tool | Observed version | Primary role in this study |
|---|---|---|
| Yosys | 0.51+46, `f92ad7d90` | Parsing, elaboration, constant folding, synthesis |
| Icarus Verilog | 11.0 | Compilation and event-driven simulation |
| Verilator | 4.038 | Linting, compilation, and generated simulation |
| Lean | 4.35.0 | Semantic interface and representative formalization checks |

These versions form Baseline A and must remain pinned during the main study.
The installed Icarus and Verilator versions are relatively old, and Verilator
does not expose the same semantic surface as an interpreted event simulator.
Results will therefore be reported as version-specific observations rather
than timeless claims about all releases.

A later sensitivity pass may repeat high-value probes on newer tool releases.
Any refreshed results will be a separate matrix, not mixed into Baseline A.

The current directory is not a functioning Git worktree: `.git` exists but
`git status` fails. Establishing version control is a prerequisite for the
reproducible corpus and result history.

## 4. Semantic Model of the Investigation

The tools do not all perform the same operation, so the project will compare
them on explicit observation layers:

| Layer | Observation |
|---|---|
| Front end | Accepted syntax, preprocessing result, exit status, diagnostics |
| Elaboration | Parameter values, generated hierarchy, resolved widths and connections |
| Evaluation | Values and side effects during simulation or constant evaluation |
| Scheduling | Ordering of active events and nonblocking updates |
| Synthesis | Structural interpretation of procedural code, X handling, and inferred hardware |
| Interface | Port coercion, hierarchy names, timescale, and observable initialization |

Yosys will be studied as an elaborator/synthesizer. It will not be treated as
an equivalent simulator. When a runtime observation is needed for a Yosys
pipeline, the exported netlist may be simulated by Icarus, but the result will
be labeled as a composed Yosys-to-netlist pipeline rather than native Yosys
behavior.

## 5. Investigation Principles

- Use small, self-contained cases with one semantic question per case.
- Do not use one tool as the reference oracle for the standard.
- Record the standards clause or another precise normative source when one is
  available.
- Separate "does not support this construct" from "supports it with different
  semantics."
- Preserve exact commands, modes, versions, environment variables, inputs,
  outputs, warnings, and generated artifacts.
- Minimize every surprising result before promoting it to a finding.
- Treat nondeterminism as an observable semantic property, not as noise.
- Defer low-value probes through an explicit decision, not by silently
  dropping them.

### Finding confidence levels

| Level | Meaning |
|---|---|
| L0 | Documentary hypothesis only |
| L1 | Reproduced in one tool |
| L2 | Reproduced as a difference between at least two tools |
| L3 | Reproduced in all relevant modes and minimized |
| L4 | L3 plus specification classification and Lean implication reviewed |

The final report should normally promote only L2 or higher findings. L0 and L1
items may appear as open questions.

## 6. Work Breakdown

### W0: Scope and baseline freeze

Tasks:

- Initialize or attach the project to version control.
- Pin tool versions and create a machine-readable environment manifest.
- Define the IEEE 1364-2005 construct inventory and selected SystemVerilog
  extensions.
- Define accepted/rejected, diagnostic, elaboration, simulation, and synthesis
  outcomes.
- Agree on the probe priority rubric and review cadence.

Exit criteria:

- Baseline commands work from one documented environment.
- The scope matrix enumerates every area that is included or deferred.
- The evidence schema and finding template are reviewed.

### W1: Reproducible harness

Tasks:

- Implement a runner that accepts a case ID and invokes the three tools with
  versioned profiles.
- Capture exit status, stdout, stderr, elapsed time, normalized diagnostics,
  and generated artifacts for each run.
- Add compilation, simulation, lint-only, elaboration, synthesis, and
  netlist-export profiles where applicable.
- Normalize volatile paths, timestamps, temporary names, and build IDs without
  hiding semantic output.
- Emit a manifest containing tool versions, command lines, source hashes,
  configuration, random seeds, and result hashes.
- Add commands for one case, one category, and the full corpus.

Exit criteria:

- A known-good case and a known-bad case run through the complete matrix.
- Running from a clean directory produces the same normalized result.
- Unsupported operations produce a recorded outcome rather than aborting the
  whole corpus.

### W2: Survey and risk map

Tasks:

- Review tool manuals, `--help` output, and language-mode documentation.
- Run broad smoke probes to find missing syntax and divergent diagnostics.
- Classify candidate issues by semantic impact and likely value to a Lean
  model.
- Build a P0/P1/P2 backlog and remove duplicate probes.
- Select a pilot set covering values, expressions, assignment, scheduling,
  elaboration, and synthesis.

Exit criteria:

- Each planned semantic area has an owner and at least one probe.
- P0 cases are executable and visible in a coverage matrix.
- High-risk version-dependent questions are identified.

### W3: Deep differential investigation

Proceed in waves so dependent semantic questions are studied in order:

1. Parsing, preprocessing, language modes, and unsupported constructs.
2. Parameters, local parameters, constant functions, generate, hierarchy, and
   timescale.
3. Literals, width inference, signedness, extension, truncation, X/Z values,
   and operator evaluation.
4. Procedural assignments, blocking/nonblocking updates, event controls,
   initialization, and same-time scheduling.
5. Modules, ports, continuous assignments, net resolution, tri-state behavior,
   memories, tasks, and functions.
6. Synthesis-specific interpretation: latches, incomplete assignments, X as a
   don't-care, undriven signals, and non-synthesizable constructs.

For each probe:

- Write a minimal source case and a precise semantic question.
- Record the expected standard behavior or explicitly mark it as
  implementation-defined/undefined.
- Execute every applicable tool profile.
- Inspect elaborated or synthesized output when runtime output is insufficient.
- Minimize a discrepancy while retaining the difference.
- Write a finding with exact evidence and a recommended Lean treatment.

Exit criteria:

- No unresolved P0 coverage gaps remain.
- Every confirmed divergence has a minimal case and recorded commands.
- Results are separated by language mode and tool version.

### W4: Consolidation and Lean handoff

Tasks:

- Build a cross-tool feature and outcome matrix.
- Group findings by semantic mechanism rather than by tool.
- Define a minimum common semantic core and explicit variant points.
- Identify which differences require nondeterministic traces, profile
  parameters, or distinct tool semantics in Lean.
- Draft data types and interfaces for values, widths, expression contexts,
  events, assignments, elaboration, and observations.
- Encode and compile-check two or three representative cases in a Lean
  skeleton.
- Write a prioritized formalization roadmap with proof obligations and known
  gaps.

Exit criteria:

- Every accepted finding maps to a Lean concern or is marked irrelevant to the
  model.
- The Lean skeleton checks with the pinned Lean toolchain.
- Common behavior is not accidentally encoded as universal behavior.

### W5: Final validation

Tasks:

- Rerun the full corpus from clean build directories.
- Compare result manifests and investigate nondeterministic changes.
- Audit a sample of findings against their sources and raw evidence.
- Check every report table against the machine-readable results.
- Record deferred cases and residual uncertainty.
- Produce the final report and reproducibility instructions.

Exit criteria:

- A clean rerun succeeds or produces only documented, classified differences.
- All high-priority claims are reproducible from checked-in commands.
- The report does not overstate results beyond its tested versions and modes.

## 7. Probe Backlog

The first wave should prioritize the following questions:

| ID | Area | Question |
|---|---|---|
| VAL-01 | Literal sizing | How are sized and unsized literals widened, truncated, and sign-extended in context? |
| VAL-02 | X/Z truth tables | Which operators produce X versus a known result for each four-state input combination? |
| VAL-03 | Unknown equality | How do `==`, `===`, `!=`, and `!==` treat X/Z values? |
| VAL-04 | Signed arithmetic | How do signed division, modulo, comparison, and shifts treat negative values? |
| VAL-05 | Context width | Does assignment or enclosing operator context change the evaluated width? |
| VAL-06 | Initial register state | What value is observed before the first assignment, and can synthesis change it? |
| VAL-07 | Port coercion | Are port width and signedness converted consistently at module boundaries? |
| VAL-08 | Assign ordering | How are blocking assignments, nonblocking assignments, and same-time triggers ordered? |
| VAL-09 | Multiple drivers | How are multiple continuous or procedural drivers accepted and resolved? |
| VAL-10 | Case behavior | How do `case`, `casez`, and `casex` match X/Z and partially unknown values? |
| VAL-11 | Generate/parameters | When are overridden parameters and generate conditions elaborated? |
| VAL-12 | Synthesis of incomplete logic | How are partial assignments, latches, and X/don't-care values interpreted? |
| ELA-01 | Hierarchy | How do generate blocks and hierarchical names appear after elaboration? |
| ELA-02 | Timescale | How are time units resolved, inherited, and displayed? |
| EXPR-01 | Part selects | What happens for out-of-range or reversed selects? |
| PROC-01 | Functions/tasks | How are argument widths, locals, and repeated calls handled? |
| NET-01 | Tri-state/strength | Which strength and high-impedance cases survive evaluation or synthesis? |
| SIM-01 | Delays/events | Which delay, event-control, and zero-delay scheduling differences are observable? |

New probes require an ID and a one-sentence question before implementation.
Priority is based on prevalence in synthesizable RTL, semantic ambiguity, the
likelihood of tool divergence, and direct usefulness to a Lean model.

## 8. Planned Repository Layout

```text
project_scope.md
project_plan.md
README.md
docs/
  scope-matrix.md
  finding-schema.md
  report.md
  lean-semantics.md
corpus/
  <case-id>/
    case.json
    sources/
    README.md
harness/
  profiles/
  run_case
  run_category
  run_all
  normalize
  compare
results/
  latest/
    manifest.json
    <case-id>/
      <tool>-<profile>/
lean/
  README.md
  VerilogSemantics.lean
  Examples/
```

`case.json` should contain the question, category, language mode, source files,
top module, stimulus, applicable tool profiles, expected result, and
specification reference. Generated binaries, large waveforms, and transient
build products should not be committed; compact raw logs and result manifests
should be.

## 9. Finding Record

Each accepted finding will use this structure:

```text
ID:
Title:
Category:
Language mode:
Question:
Minimal case:
Normative reference:
Tool baselines and commands:
Observed front-end results:
Observed elaboration results:
Observed runtime results:
Observed synthesis results:
Classification:
Minimization notes:
Root-cause hypothesis:
Confidence:
Lean implication:
Open questions:
```

Allowed classifications:

- Agreement.
- Specification-defined divergence.
- Specification-permitted nondeterminism.
- Intentionally unsupported feature.
- Diagnostic-only difference.
- Elaboration difference.
- Synthesis interpretation difference.
- Probable tool defect.
- Unresolved.

## 10. Execution and Observation Rules

- Deterministic probes run at least three times.
- Scheduling-sensitive probes run multiple times with recorded seeds and
  varied source ordering where ordering is semantically relevant.
- Every result records the language mode even when a tool has a default.
- Every synthesis result records the Yosys command sequence and whether a
  library mapping was involved.
- A warning is not silently discarded, but warning text is normalized to allow
  comparison.
- Tool crashes and timeouts are first-class outcomes.
- A generated netlist is used only to explain an observed interpretation, not
  as a substitute for checking the source semantics.
- Raw logs remain available even when a human-readable summary is produced.

## 11. Deliverables

| Deliverable | Content |
|---|---|
| D1 Baseline manifest | Tool versions, environment, standards, profiles, and limitations |
| D2 Harness | One-command case/category/full-corpus execution with normalized evidence |
| D3 Probe corpus | Minimal cases with explicit semantic questions and coverage metadata |
| D4 Finding catalog | Structured L2+ records linked to raw results |
| D5 Cross-tool report | Feature/outcome matrix, categorized divergences, and reproduction guide |
| D6 Lean handoff | Semantic interface, representative compile-checked examples, and formalization roadmap |
| D7 Release snapshot | Clean rerun manifest, deferred-item list, and reviewed report |

## 12. Indicative Timeline

For one engineer working full time, the initial study is estimated at 7-8
weeks. Deep semantic investigation dominates the schedule; the Lean work in
this phase is an interface and validation skeleton, not a full formalization.

| Week | Milestone | Main output |
|---|---|---|
| 1 | M0 Scope frozen | Version-control setup, environment manifest, scope matrix |
| 2 | M1 Harness proven | Runner, templates, normalized pilot evidence |
| 3 | M2 Risk map | Survey results and prioritized P0/P1 backlog |
| 3-6 | M3 Core findings | Value/expression, scheduling, elaboration, and synthesis findings |
| 7 | M4 Lean handoff | Cross-tool matrix, semantic interface, compile-checked examples |
| 8 | M5 Validation | Clean rerun, evidence audit, final report |

The estimate excludes procurement, installation of a second current-tool
matrix, and any later full Lean formalization.

## 13. Acceptance Criteria

The project is complete when:

- Every in-scope semantic area in the scope matrix is covered, resolved as
  agreement, or explicitly deferred with a reason.
- All P0 probes have been executed and triaged.
- Every confirmed discrepancy has a minimized source case, exact commands, raw
  evidence, version/mode labels, and a classification.
- A clean full-corpus rerun produces the checked result manifest or explains
  every difference.
- The cross-tool report is internally consistent with the machine-readable
  result data.
- The Lean handoff identifies common semantics, tool-specific variants,
  nondeterministic choices, and the highest-risk modelling gaps.
- At least three representative findings are encoded and compile in Lean.
- Known limitations and untested areas are explicit in the final report.

## 14. Risks and Controls

| Risk | Control |
|---|---|
| Language scope expands without bound | Freeze the 1364-2005 base and require an explicit scope decision for each SystemVerilog addition |
| Tool versions are stale or differ from users' targets | Pin Baseline A and run a separate sensitivity matrix before making current-release claims |
| Yosys is compared incorrectly with simulators | Separate front-end, elaboration, simulation, and synthesis observations |
| Nondeterminism is mistaken for a mismatch | Use repeated seeded runs and classify sets of allowed outcomes |
| Diagnostics overwhelm semantic findings | Normalize messages but retain raw logs and classify diagnostic-only differences separately |
| Test cases are too large to diagnose | Require a one-question minimal case and minimize every promoted discrepancy |
| Findings are anecdotal | Require executable evidence, specification references, and a confidence level |
| Lean models accidentally encode one tool | Maintain variant/profile parameters and test representative divergences explicitly |
| Generated artifacts obscure the result | Commit manifests and compact logs; exclude transient binaries and large waveforms |
| Missing version history breaks reproducibility | Establish version control before corpus expansion |

## 15. Immediate Next Actions

1. Approve or amend the IEEE 1364-2005 base and selected SystemVerilog policy.
2. Decide whether Baseline A is only the current installed toolchain or should
   be replaced before data collection.
3. Initialize version control and record the environment manifest.
4. Create the scope matrix and finding template.
5. Implement the harness against the three pilot cases: literal sizing,
   nonblocking assignment ordering, and incomplete combinational assignment.

