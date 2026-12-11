# F-ANNOT-02: parallel_case Directives

ID: F-ANNOT-02
Title: Yosys treats overlapping parallel_case patterns as don't-care while simulations retain first-match priority
Category: annotations and synthesis
Language mode: IEEE 1364-2005

## Minimal case

Two `casez` items match `select=3`:

```verilog
casez (select)
  // synopsys parallel_case
  2'b?1: y = a;
  2'b1?: y = b;
endcase
```

## Observed results

With `a=1`, `b=0`:

| Tool/profile | Result |
|---|---|
| Icarus | First match: `1` |
| Verilator default simulation | First match: `1` |
| Yosys, unannotated | First match: `1` |
| Yosys with `parallel_case` | X/don't-care |

The same result was observed for `/* synopsys parallel_case */` and
`(* parallel_case *)`.

## Classification and confidence

Classification: accepted synthesis behavior difference.
Confidence: L4 for the overlapping pattern.

## Lean implication

`parallel_case` is an assumption that overlapping matches are impossible. A
Lean synthesis interpretation must represent that assumption and its
don't-care consequence, rather than preserving the simulation priority tree.

## Raw evidence

`results/latest/cases/annot_02_parallel_case_variants/`
`results/latest/cases/annot_07_parallel_case_block_comment/`
