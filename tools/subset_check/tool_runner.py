"""Non-executing acceptance probes for the subset checker."""

from __future__ import annotations

from pathlib import Path
import shutil
import subprocess
import tempfile
from typing import Any, Iterable


LANGUAGE_ARGS = {
    "1364-2005": {
        "iverilog": "2005",
        "verilator": "1364-2005",
        "yosys": [],
    },
    "1800-2012": {
        "iverilog": "2012",
        "verilator": "1800-2012",
        "yosys": ["-sv"],
    },
}


def _yosys_quote(value: str) -> str:
    if all(char.isalnum() or char in "_./-+=:" for char in value):
        return value
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def _run(
    name: str,
    command: list[str],
    cwd: Path,
    files: list[Path],
    timeout: int,
) -> dict[str, Any]:
    if shutil.which(command[0]) is None:
        return {
            "name": name,
            "status": "unavailable",
            "exit_code": None,
            "files": [str(path) for path in files],
            "command": command,
            "summary": f"{command[0]} not found",
            "diagnostics": [],
        }

    try:
        completed = subprocess.run(
            command,
            cwd=cwd,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=timeout,
            check=False,
        )
        output = completed.stdout
        exit_code = completed.returncode
        timed_out = False
    except subprocess.TimeoutExpired as exc:
        output = exc.stdout or ""
        if isinstance(output, bytes):
            output = output.decode(errors="replace")
        exit_code = None
        timed_out = True
    except OSError as exc:
        output = f"{type(exc).__name__}: {exc}"
        exit_code = None
        timed_out = False

    if timed_out:
        status = "timeout"
    elif exit_code is None:
        status = "crashed"
    elif exit_code == 0:
        status = "passed"
    elif exit_code < 0:
        status = "crashed"
    else:
        status = "failed"

    lines = [line.strip() for line in output.splitlines() if line.strip()]
    error_lines = [
        line
        for line in lines
        if "%Error" in line
        or line.startswith("ERROR:")
        or "error:" in line.lower()
        or "Assert " in line
    ]
    warning_lines = [
        line
        for line in lines
        if "%Warning" in line or line.startswith("Warning:")
    ]
    summary = error_lines[-1] if error_lines else (
        lines[-1] if status != "passed" and lines else ""
    )
    return {
        "name": name,
        "status": status,
        "exit_code": exit_code,
        "timed_out": timed_out,
        "files": [str(path) for path in files],
        "command": command,
        "summary": summary,
        "error_count": len(error_lines),
        "warning_count": len(warning_lines),
        "diagnostics": (error_lines + warning_lines)[:20],
        "output_tail": "\n".join(lines[-20:]),
    }


def run_tool_checks(
    files: list[Path],
    language: str,
    top: str | None,
    selected: Iterable[str] | None,
    include_dirs: list[Path],
    defines: list[str],
    timeout: int,
) -> list[dict[str, Any]]:
    tools = list(selected or ("iverilog", "verilator", "yosys"))
    invalid = set(tools) - {"iverilog", "verilator", "yosys"}
    if invalid:
        raise ValueError(f"unknown tool(s): {', '.join(sorted(invalid))}")
    if language not in LANGUAGE_ARGS:
        raise ValueError(f"unsupported language mode: {language}")

    results: list[dict[str, Any]] = []
    with tempfile.TemporaryDirectory(prefix="verilog-subset-check-") as temp:
        temp_path = Path(temp)
        if "iverilog" in tools:
            command = [
                "iverilog",
                f"-g{LANGUAGE_ARGS[language]['iverilog']}",
            ]
            if top:
                command.extend(["-s", top])
            for include in include_dirs:
                command.extend(["-I", str(include)])
            for define in defines:
                command.extend(["-D", define])
            command.extend(["-o", str(temp_path / "iverilog.out")])
            command.extend(str(path) for path in files)
            results.append(
                _run("iverilog", command, Path.cwd(), files, timeout)
            )

        if "verilator" in tools:
            command = [
                "verilator",
                "--lint-only",
                "-Wall",
                "-Wno-fatal",
                "--language",
                LANGUAGE_ARGS[language]["verilator"],
            ]
            if top:
                command.extend(["--top-module", top])
            for include in include_dirs:
                command.extend(["-I", str(include)])
            for define in defines:
                command.extend(["-D", define])
            command.extend(str(path) for path in files)
            results.append(
                _run("verilator", command, Path.cwd(), files, timeout)
            )

        if "yosys" in tools:
            read_parts = ["read_verilog"]
            read_parts.extend(LANGUAGE_ARGS[language]["yosys"])
            for include in include_dirs:
                read_parts.append(f"-I{_yosys_quote(str(include))}")
            for define in defines:
                read_parts.append(f"-D{_yosys_quote(define)}")
            read_parts.extend(_yosys_quote(str(path)) for path in files)
            hierarchy = (
                f"hierarchy -check -top {_yosys_quote(top)}"
                if top
                else "hierarchy -check -auto-top"
            )
            script = "; ".join(
                [
                    " ".join(read_parts),
                    hierarchy,
                    "proc",
                    "opt",
                    "check -assert",
                ]
            )
            command = ["yosys", "-Q", "-p", script]
            results.append(
                _run("yosys", command, Path.cwd(), files, timeout)
            )

    return results
