# F-TASK-03: Nonblocking Assignment to a Task Output

ID: F-TASK-03
Title: Icarus copies X back from a nonblocking task output while Verilator copies the updated value
Category: tasks
Language mode: IEEE 1364-2005

## Minimal case

```verilog
task add_one_nba;
  input [7:0] source;
  output [7:0] result;
  begin
    result <= source + 8'd1;
  end
endtask
```

The actual `output_value` starts at zero and the task is called with source 5.

## Observed results

| Observation | Icarus | Verilator |
|---|---:|---:|
| Immediately after call | `XX` | `06` |
| After delay | `XX` | `06` |

Icarus copied the task-output variable back before its pending nonblocking
assignment committed. Verilator treated the update as immediate in this
context.

## Classification and confidence

Classification: scheduling and copy-out interaction.
Confidence: L3.

## Lean implication

Task output variables and their NBA effects need precise region ordering.
Copy-out cannot be modeled merely as "copy after the body returns" without
tracking pending effects.

## Raw evidence

`results/latest/cases/task_04_nonblocking_output/`
