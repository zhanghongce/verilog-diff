#!/usr/bin/env python3
"""Print a compact status and observation matrix from results/latest/index.json."""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
INDEX = ROOT / "results" / "latest" / "index.json"


def observations(profile: dict) -> str:
    values = profile.get("observations", [])
    if not values:
        return "-"
    if len(values) <= 3:
        return " | ".join(values)
    return " | ".join(values[:3]) + f" | ... (+{len(values) - 3})"


def main() -> int:
    with INDEX.open(encoding="utf-8") as stream:
        index = json.load(stream)

    for case_id, result in sorted(index.items()):
        print(f"\n{case_id}: {result.get('title', '')}")
        profiles = result.get("profiles", {})
        for name in (
            "iverilog-sim",
            "verilator-lint",
            "verilator-sim",
            "yosys-read",
            "yosys-eval",
            "yosys-synth",
        ):
            profile = profiles.get(name)
            if not profile:
                continue
            status = profile.get("status")
            details = observations(profile)
            if name == "verilator-lint" and "warning_count" in profile:
                details = f"{profile['warning_count']} warning(s)"
            if name == "yosys-synth" and profile.get("cell_summary"):
                cells = ", ".join(
                    f"{cell}={count}"
                    for cell, count in profile["cell_summary"].items()
                    if count
                )
                details = cells or "-"
            print(f"  {name:16} {status:18} {details}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
