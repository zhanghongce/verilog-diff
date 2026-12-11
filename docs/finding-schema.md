# Finding Record Schema

Each accepted finding is recorded in `docs/findings/<category>/<id>.md` with
the following fields:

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

Only claims reproduced from `results/latest` or preserved historical result
artifacts should be promoted beyond open questions. A finding can explain a
tool design difference without asserting that the tool is defective.
