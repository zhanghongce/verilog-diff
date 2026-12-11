from __future__ import annotations

import json
from pathlib import Path
import subprocess
import sys
import unittest


ROOT = Path(__file__).resolve().parents[2]
FIXTURES = Path(__file__).resolve().parent / "fixtures"
CHECKER = ROOT / "tools" / "check_subset"


class SubsetCheckerTests(unittest.TestCase):
    def run_checker(self, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, str(CHECKER), *args],
            cwd=ROOT,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )

    def test_common_core_is_accepted(self) -> None:
        result = self.run_checker(
            str(FIXTURES / "common_core.v"),
            "--top",
            "common_core",
        )
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertIn("Verdict: IN_SUBSET", result.stdout)
        self.assertIn("0 error(s), 0 warning(s)", result.stdout)

    def test_excluded_features_are_reported(self) -> None:
        result = self.run_checker(
            str(FIXTURES / "excluded_features.v"),
            "--top",
            "excluded_features",
        )
        self.assertEqual(result.returncode, 1)
        self.assertIn("Verdict: OUT_OF_SUBSET", result.stdout)
        for code in (
            "SUB-DEFAULT-NETTYPE",
            "SUB-INITIAL",
            "SUB-INITIAL-DECL",
            "SUB-LOOP-DYNAMIC",
            "SUB-LOOP-INIT-DECL",
            "SUB-ANNOT-CASE",
            "SUB-TIME-DELAY",
        ):
            self.assertIn(code, result.stdout)
        self.assertIn("potential mismatch:", result.stdout)

    def test_warning_only_source_requires_review(self) -> None:
        result = self.run_checker(str(FIXTURES / "review_only.v"))
        self.assertEqual(result.returncode, 1)
        self.assertIn("Verdict: REVIEW_REQUIRED", result.stdout)
        self.assertIn("SUB-CASE-NO-DEFAULT", result.stdout)

    def test_json_output(self) -> None:
        result = self.run_checker(
            str(FIXTURES / "common_core.v"),
            "--json",
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        data = json.loads(result.stdout)
        self.assertEqual(data["verdict"], "IN_SUBSET")
        self.assertEqual(data["errors"], 0)
        self.assertEqual(data["warnings"], 0)
        self.assertEqual(data["reference"], "docs/common-subset.md")

    def test_tool_probes_on_common_core(self) -> None:
        result = self.run_checker(
            str(FIXTURES / "common_core.v"),
            "--top",
            "common_core",
            "--tools",
        )
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertIn("iverilog: passed", result.stdout)
        self.assertIn("verilator: passed", result.stdout)
        self.assertIn("yosys: passed", result.stdout)

    def test_known_agreement_cases_remain_in_subset(self) -> None:
        cases = [
            ("arith_01_extension_context", "sources/dut.v", "1364-2005"),
            ("arith_02_mixed_compare", "sources/dut.v", "1364-2005"),
            ("arith_05_multiplication", "sources/dut.v", "1364-2005"),
            ("ela_01_parameter_override", "sources/dut.v", "1364-2005"),
            ("func_02_signed_return_args", "sources/dut.v", "1364-2005"),
            ("loop_01_constant_for_combinational", "sources/dut.v", "1364-2005"),
            ("loop_04_repeat_constant", "sources/dut.v", "1364-2005"),
            ("loop_13_for_init_decl_2012", "sources/dut.v", "1800-2012"),
            ("task_09_synth_signed_args", "sources/dut.v", "1364-2005"),
            ("decl_05_forward_function_call", "sources/dut.v", "1364-2005"),
        ]
        for case, source, language in cases:
            with self.subTest(case=case):
                result = self.run_checker(
                    str(ROOT / "corpus" / case / source),
                    "--language",
                    language,
                    "--json",
                )
                self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
                self.assertEqual(json.loads(result.stdout)["verdict"], "IN_SUBSET")


if __name__ == "__main__":
    unittest.main()
