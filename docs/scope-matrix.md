# Scope Matrix

Status values are `covered`, `partial`, or `deferred`.

| Area | Main probes | Status | Notes |
|---|---|---|---|
| Front end and language modes | `front_01` through `front_05` | covered | Macros, standards, subset acceptance |
| Declarations and implicit inference | `decl_01` through `decl_14` | covered | Forward refs, implicit nets, duplicates, port order |
| Loops | `loop_01` through `loop_15` | covered | Static/dynamic bounds, while/repeat/forever, controls, synthesis |
| Synthesis annotations | `annot_01` through `annot_09` | covered | full_case, parallel_case, translate, blackbox, lint controls |
| Literals, width, signedness | `val_01`, `val_04` | covered | More exhaustive width sweeps deferred |
| Deep arithmetic | `arith_01` through `arith_12` | covered | Extension, mixed sign, shifts, multiply, divide, power |
| Four-state values and operators | `val_02`, `val_03`, `val_05`, `val_06` | covered | Variables and constant expressions differ |
| Context-determined expressions | `val_01`, `expr_03`, `expr_04` | covered | Basic sizing and unknown control |
| Blocking/nonblocking scheduling | `proc_01`, `proc_02`, `sched_03` | covered | Active and settled observations |
| Same-time event ordering | `sched_01` | covered | Race relation demonstrated |
| Parameters and generate | `ela_01`, `ela_02`, `ela_04` | covered | Named and defparam overrides |
| Module ports and hierarchy | `ela_03`, `func_01` | covered | Width mismatch and function call |
| Nets, strengths, tri-state | `net_01` through `net_05` | covered | Z, strengths, wired nets |
| Multiple assignment and drivers | `driver_01` through `driver_09` | covered | Per-bit, procedural, tri-state, strength, hierarchy |
| Incomplete combinational logic | `synth_01`, `synth_02` | covered | Latch inference |
| Memories and functions | `mem_01`, `mem_02`, `func_01` through `func_07` | covered | Widths, lifetime, recursion, side effects |
| Tasks | `task_01` through `task_09` | covered | Copy semantics, outputs, timing, argument order, synthesis |
| Delays | `sched_02`, `synth_04` | covered | Timed versus erased |
| Timescale unit inheritance | None | deferred | Requires dedicated unit/precision probes |
| Recursive tasks on Yosys | One function recursion crash | partial | Task-specific Yosys recursion remains deferred |
| Full SystemVerilog subset | One representative case | deferred | Scope currently targets selected constructs |

