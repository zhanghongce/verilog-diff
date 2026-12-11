"""Command-line interface for the Verilog common-subset checker."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys

from .analyzer import COMMON_SUBSET_URL, AnalysisResult, Finding, analyze_files


def _color(text: str, code: str, enabled: bool) -> str:
    return f"\x1b[{code}m{text}\x1b[0m" if enabled else text


def _print_finding(finding: Finding, color: bool) -> None:
    severity = finding.severity.upper()
    severity_color = "31" if finding.severity == "error" else "33"
    location = f"{finding.file}:{finding.line}:{finding.column}"
    print(
        f"{_color(severity, severity_color, color)} "
        f"{finding.code} {location}: {finding.message}"
    )
    if finding.feature:
        print(f"  feature: {finding.feature}")
    if finding.mismatch:
        print(f"  potential mismatch: {finding.mismatch}")
    if finding.fix:
        print(f"  subset fix: {finding.fix}")
    if finding.snippet:
        print(f"  source: {finding.snippet}")
    print()


def _print_text(result: AnalysisResult, args: argparse.Namespace) -> None:
    color = sys.stdout.isatty() and not args.no_color
    verdict_color = {
        "IN_SUBSET": "32",
        "REVIEW_REQUIRED": "33",
        "OUT_OF_SUBSET": "31",
    }[result.verdict]
    print(f"Verdict: {_color(result.verdict, verdict_color, color)}")
    print(f"Language: {result.language}")
    if result.top:
        print(f"Top module: {result.top}")
    print(f"Files: {len(result.files)}")
    print(
        f"Findings: {result.error_count} error(s), "
        f"{result.warning_count} warning(s)"
    )
    print()

    visible = [
        item
        for item in result.findings
        if item.severity == "error" or not args.errors_only
    ]
    for finding in visible[: args.max_findings]:
        _print_finding(finding, color)
    if len(visible) > args.max_findings:
        print(f"... {len(visible) - args.max_findings} finding(s) omitted\n")

    if args.tools:
        print("Tool probes (non-executing):")
        for tool in result.tool_results:
            status_color = "32" if tool["status"] == "passed" else "31"
            print(
                f"  {tool['name']}: "
                f"{_color(tool['status'], status_color, color)}"
                + (
                    f" - {tool['summary']}"
                    if tool.get("summary")
                    else ""
                )
            )
        print()

    if result.verdict == "IN_SUBSET":
        print(
            "No known mismatch-pattern findings. This is a conservative "
            "static result for the tested common subset."
        )
    elif result.verdict == "REVIEW_REQUIRED":
        print(
            "The source is not rejected outright, but it contains "
            "context-sensitive features not guaranteed by the common subset."
        )
    else:
        print(
            "The source uses at least one construct outside the verified "
            "common subset."
        )
    print(f"Reference: {COMMON_SUBSET_URL}")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="check_subset",
        description=(
            "Check synthesizable Verilog against the conservative three-tool "
            "subset verified by this repository."
        ),
    )
    parser.add_argument("files", nargs="+", type=Path, help="Verilog source files")
    parser.add_argument(
        "--language",
        choices=("1364-2005", "1800-2012"),
        default="1364-2005",
        help="language mode (default: 1364-2005)",
    )
    parser.add_argument("--top", help="top module name")
    parser.add_argument(
        "--tools",
        action="store_true",
        help="run non-executing Icarus compile, Verilator lint, and Yosys check probes",
    )
    parser.add_argument(
        "--tool",
        action="append",
        choices=("iverilog", "verilator", "yosys"),
        help="limit --tools to a tool; repeatable",
    )
    parser.add_argument(
        "-I",
        "--include",
        action="append",
        default=[],
        type=Path,
        help="include directory passed to tool probes",
    )
    parser.add_argument(
        "-D",
        "--define",
        action="append",
        default=[],
        help="macro definition passed to tool probes",
    )
    parser.add_argument(
        "--tool-timeout",
        default=45,
        type=int,
        help="seconds per tool probe (default: 45)",
    )
    parser.add_argument("--json", action="store_true", help="emit JSON")
    parser.add_argument(
        "--errors-only",
        action="store_true",
        help="hide warnings in text output",
    )
    parser.add_argument(
        "--max-findings",
        default=50,
        type=int,
        help="maximum findings printed in text mode (default: 50)",
    )
    parser.add_argument("--no-color", action="store_true", help="disable ANSI color")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    missing = [str(path) for path in args.files if not path.is_file()]
    if missing:
        parser.error("file(s) not found: " + ", ".join(missing))
    if args.tool_timeout <= 0:
        parser.error("--tool-timeout must be positive")
    if args.max_findings < 0:
        parser.error("--max-findings must be nonnegative")

    try:
        result = analyze_files(
            args.files,
            language=args.language,
            top=args.top,
            run_tools=args.tools,
            tools=args.tool,
            include_dirs=args.include,
            defines=args.define,
            timeout=args.tool_timeout,
        )
    except (OSError, UnicodeError, ValueError) as exc:
        print(f"check_subset: {exc}", file=sys.stderr)
        return 2

    if args.json:
        json.dump(result.to_dict(), sys.stdout, indent=2)
        sys.stdout.write("\n")
    else:
        _print_text(result, args)

    return 0 if result.verdict == "IN_SUBSET" else 1


if __name__ == "__main__":
    raise SystemExit(main())
