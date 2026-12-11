#!/usr/bin/env python3
"""Execute versioned Verilog probes against the supported tool profiles."""

from __future__ import annotations

import argparse
from collections import Counter
import hashlib
import json
import os
import re
import shlex
import shutil
import subprocess
import sys
import time
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
CORPUS = ROOT / "corpus"
RESULTS = ROOT / "results" / "latest"
MANIFEST_PATH = RESULTS / "manifest.json"
INDEX_PATH = RESULTS / "index.json"

LANGUAGE_FLAGS = {
    "1364-1995": {"iverilog": "1995", "verilator": "1364-1995", "yosys": None},
    "1364-2001": {"iverilog": "2001", "verilator": "1364-2001", "yosys": None},
    "1364-2005": {"iverilog": "2005", "verilator": "1364-2005", "yosys": None},
    "1800-2005": {"iverilog": "2005-sv", "verilator": "1800-2005", "yosys": "-sv"},
    "1800-2009": {"iverilog": "2009", "verilator": "1800-2009", "yosys": "-sv"},
    "1800-2012": {"iverilog": "2012", "verilator": "1800-2012", "yosys": "-sv"},
}

DEFAULT_PROFILES = [
    "iverilog-sim",
    "verilator-lint",
    "verilator-sim",
    "yosys-synth",
]


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def run_process(
    command: list[str],
    cwd: Path,
    timeout: int,
    log_path: Path,
    env: dict[str, str] | None = None,
) -> dict[str, Any]:
    started = time.monotonic()
    try:
        completed = subprocess.run(
            command,
            cwd=cwd,
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=timeout,
            check=False,
        )
        timed_out = False
        exit_code: int | None = completed.returncode
        stdout = completed.stdout
        stderr = completed.stderr
    except subprocess.TimeoutExpired as exc:
        timed_out = True
        exit_code = None
        stdout = exc.stdout or ""
        stderr = exc.stderr or ""
        if isinstance(stdout, bytes):
            stdout = stdout.decode(errors="replace")
        if isinstance(stderr, bytes):
            stderr = stderr.decode(errors="replace")
    except OSError as exc:
        timed_out = False
        exit_code = None
        stdout = ""
        stderr = f"{type(exc).__name__}: {exc}\n"

    elapsed = round(time.monotonic() - started, 3)
    log_path.parent.mkdir(parents=True, exist_ok=True)
    with log_path.open("w", encoding="utf-8") as stream:
        stream.write(f"$ {shlex.join(command)}\n\n")
        stream.write("--- stdout ---\n")
        stream.write(stdout)
        if stdout and not stdout.endswith("\n"):
            stream.write("\n")
        stream.write("--- stderr ---\n")
        stream.write(stderr)
        if stderr and not stderr.endswith("\n"):
            stream.write("\n")
        stream.write(
            f"--- result: exit={exit_code!r} timeout={timed_out} "
            f"elapsed={elapsed}s ---\n"
        )

    return {
        "command": command,
        "cwd": str(cwd),
        "exit_code": exit_code,
        "timed_out": timed_out,
        "stdout": stdout,
        "stderr": stderr,
        "elapsed_seconds": elapsed,
        "log": str(log_path.relative_to(RESULTS)),
    }


def normalize_text(text: str, replacements: list[tuple[str, str]]) -> str:
    ansi = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
    text = ansi.sub("", text)
    for old, new in replacements:
        text = text.replace(old, new)
    text = re.sub(r"\b20\d\d-\d\d-\d\d(?:[ T]\d\d:\d\d:\d\d(?:\.\d+)?)?\b",
                  "<TIMESTAMP>", text)
    text = re.sub(r"(?m)^\s*\d+:\s*", "", text)
    return text


def extract_observations(text: str) -> list[str]:
    observations: list[str] = []
    for line in text.splitlines():
        marker = re.search(r"\bOBS(?:\[[^\]]+\])?\s+(.*)$", line)
        if marker:
            observations.append(marker.group(1).rstrip())
    return observations


def process_status(result: dict[str, Any], accepted_codes: set[int] | None = None) -> str:
    if result["timed_out"]:
        return "timeout"
    if result["exit_code"] is None:
        return "tool-error"
    if result["exit_code"] < 0:
        return "crashed"
    accepted = {0} if accepted_codes is None else accepted_codes
    if result["exit_code"] in accepted:
        return "accepted"
    return "rejected"


def compact_process(result: dict[str, Any], replacements: list[tuple[str, str]]) -> dict[str, Any]:
    stdout = normalize_text(result["stdout"], replacements)
    stderr = normalize_text(result["stderr"], replacements)
    # Compiler diagnostics often echo source lines containing "OBS"; runtime
    # observations must come from stdout to avoid turning those echoes into data.
    observations = extract_observations(stdout)
    return {
        "status": process_status(result),
        "exit_code": result["exit_code"],
        "timed_out": result["timed_out"],
        "elapsed_seconds": result["elapsed_seconds"],
        "log": result["log"],
        "observations": observations,
        "stdout_tail": "\n".join(stdout.splitlines()[-20:]),
        "stderr_tail": "\n".join(stderr.splitlines()[-20:]),
    }


def tool_versions() -> dict[str, dict[str, Any]]:
    commands = {
        "yosys": ["yosys", "-V"],
        "iverilog": ["iverilog", "-V"],
        "verilator": ["verilator", "--version"],
        "lean": ["lean", "--version"],
        "python": [sys.executable, "--version"],
    }
    versions: dict[str, dict[str, Any]] = {}
    for name, command in commands.items():
        try:
            completed = subprocess.run(
                command,
                text=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                timeout=20,
                check=False,
            )
            lines = [line for line in completed.stdout.strip().splitlines() if line]
            meaningful = [
                line for line in lines if not line.startswith("warning: failed to query")
            ]
            versions[name] = {
                "available": completed.returncode == 0,
                "version": meaningful[0] if meaningful else "",
            }
        except (OSError, subprocess.TimeoutExpired) as exc:
            versions[name] = {"available": False, "error": str(exc)}
    return versions


def load_case(case_dir: Path) -> dict[str, Any]:
    with (case_dir / "case.json").open(encoding="utf-8") as stream:
        metadata = json.load(stream)
    case_id = metadata.get("id", case_dir.name)
    if case_id != case_dir.name:
        raise ValueError(f"{case_dir}: id must match directory name, got {case_id!r}")
    metadata["id"] = case_id
    metadata["directory"] = str(case_dir)
    metadata["sources"] = metadata.get("sources", ["sources/tb.v"])
    metadata["language"] = metadata.get("language", "1364-2005")
    metadata["top"] = metadata.get("top", "tb")
    metadata["profiles"] = metadata.get("profiles", DEFAULT_PROFILES)
    metadata["timeout"] = int(metadata.get("timeout", 90))
    metadata["repeat"] = int(metadata.get("repeat", 3))
    if metadata["language"] not in LANGUAGE_FLAGS:
        raise ValueError(f"{case_id}: unsupported language mode {metadata['language']!r}")
    return metadata


def resolve_sources(case: dict[str, Any]) -> list[Path]:
    case_dir = Path(case["directory"])
    sources = [(case_dir / source).resolve() for source in case["sources"]]
    missing = [str(path) for path in sources if not path.is_file()]
    if missing:
        raise FileNotFoundError(f"{case['id']}: missing sources: {', '.join(missing)}")
    return sources


def iverilog_profile(case: dict[str, Any], profile_dir: Path) -> dict[str, Any]:
    sources = resolve_sources(case)
    build = profile_dir / "build"
    build.mkdir(parents=True, exist_ok=True)
    output = build / "sim.vvp"
    language = LANGUAGE_FLAGS[case["language"]]["iverilog"]
    compile_command = [
        "iverilog",
        f"-g{language}",
        "-s",
        case["top"],
        "-o",
        str(output),
        *map(str, sources),
    ]
    compile_result = run_process(
        compile_command,
        Path(case["directory"]),
        case["timeout"],
        profile_dir / "compile.log",
    )
    replacements = [
        (str(ROOT), "<ROOT>"),
        (str(Path(case["directory"]).resolve()), "<CASE>"),
        (str(profile_dir.resolve()), "<PROFILE>"),
    ]
    result: dict[str, Any] = {
        "profile": "iverilog-sim",
        "language_mode": case["language"],
        "compile": compact_process(compile_result, replacements),
        "runs": [],
    }
    if compile_result["exit_code"] != 0:
        result["status"] = process_status(compile_result)
        return result

    repeats = max(case["repeat"], 1)
    for index in range(repeats):
        run_result = run_process(
            ["vvp", "-n", str(output)],
            Path(case["directory"]),
            case["timeout"],
            profile_dir / f"run-{index + 1}.log",
        )
        result["runs"].append(compact_process(run_result, replacements))
    result["status"] = (
        "accepted"
        if all(run["status"] == "accepted" for run in result["runs"])
        else "simulation-failed"
    )
    result["observations"] = unique_observations(result["runs"])
    result["deterministic"] = runs_are_deterministic(result["runs"])
    return result


def verilator_lint_profile(case: dict[str, Any], profile_dir: Path) -> dict[str, Any]:
    sources = resolve_sources(case)
    language = LANGUAGE_FLAGS[case["language"]]["verilator"]
    extra_args = [str(arg) for arg in case.get("verilator_extra_args", [])]
    command = [
        "verilator",
        "--lint-only",
        "-Wall",
        "-Wno-fatal",
        *extra_args,
        "--language",
        language,
        "--top-module",
        case["top"],
        *map(str, sources),
    ]
    result = run_process(
        command,
        Path(case["directory"]),
        case["timeout"],
        profile_dir / "lint.log",
    )
    replacements = [
        (str(ROOT), "<ROOT>"),
        (str(Path(case["directory"]).resolve()), "<CASE>"),
        (str(profile_dir.resolve()), "<PROFILE>"),
    ]
    compact = compact_process(result, replacements)
    warnings = [
        line
        for line in (compact["stdout_tail"] + "\n" + compact["stderr_tail"]).splitlines()
        if "%Warning" in line or "Warning-" in line
    ]
    compact.update(
        {
            "profile": "verilator-lint",
            "language_mode": case["language"],
            "warning_count": len(warnings),
            "warnings": warnings[-20:],
        }
    )
    return compact


def verilator_sim_profile(case: dict[str, Any], profile_dir: Path) -> dict[str, Any]:
    harness = case.get("verilator_harness")
    if harness and harness.get("sources"):
        case_dir = Path(case["directory"])
        sources = [(case_dir / source).resolve() for source in harness["sources"]]
    else:
        sources = resolve_sources(case)
    build = profile_dir / "build"
    build.mkdir(parents=True, exist_ok=True)
    top = harness.get("top", case["top"]) if harness else case["top"]
    main_cpp = profile_dir / "sim_main.cpp"
    if harness:
        phases = harness.get("stimulus", [])
        output_widths = harness.get("output_widths", {})
        steps = int(harness.get("settle_steps", 3))
        phase_code: list[str] = []
        for index, phase in enumerate(phases):
            label = str(phase.get("label", f"phase_{index}")).replace('"', "")
            for port, value in phase.get("set", {}).items():
                phase_code.append(f"    top->{port} = {int(value)};")
            phase_code.append("    for (int i = 0; i < {0}; ++i) top->eval();".format(steps))
            for output in phase.get("outputs", output_widths):
                width = int(output_widths[output])
                digits = max(1, (width + 3) // 4)
                phase_code.append(
                    f'    std::printf("OBS {label} {output}=%0*llx\\n", '
                    f"{digits}, static_cast<unsigned long long>(top->{output}));"
                )
        body = "\n".join(phase_code) or "    top->eval();"
        main_source = f"""#include "V{top}.h"
#include "verilated.h"
#include <cstdio>

double sc_time_stamp() {{
    return 0.0;
}}

int main(int argc, char** argv) {{
    Verilated::commandArgs(argc, argv);
    V{top}* top = new V{top};
{body}
    top->final();
    delete top;
    return 0;
}}
"""
    else:
        main_source = f"""#include "V{top}.h"
#include "verilated.h"

double sc_time_stamp() {{
    return 0.0;
}}

int main(int argc, char** argv) {{
    Verilated::commandArgs(argc, argv);
    V{top}* top = new V{top};
    unsigned long steps = 0;
    while (!Verilated::gotFinish() && steps < 1000000) {{
        top->eval();
        ++steps;
    }}
    top->final();
    delete top;
    return Verilated::gotFinish() ? 0 : 2;
}}
"""
    main_cpp.write_text(main_source, encoding="utf-8")
    language = LANGUAGE_FLAGS[case["language"]]["verilator"]
    extra_args = [str(arg) for arg in case.get("verilator_extra_args", [])]
    command = [
        "verilator",
        "--cc",
        "--exe",
        "--build",
        "-Wno-fatal",
        "-O1",
        *extra_args,
        "--language",
        language,
        "--top-module",
        top,
        "--Mdir",
        str(build),
        "-o",
        "sim",
        str(main_cpp),
        *map(str, sources),
    ]
    compile_result = run_process(
        command,
        Path(case["directory"]),
        case["timeout"],
        profile_dir / "compile.log",
    )
    replacements = [
        (str(ROOT), "<ROOT>"),
        (str(Path(case["directory"]).resolve()), "<CASE>"),
        (str(profile_dir.resolve()), "<PROFILE>"),
    ]
    result: dict[str, Any] = {
        "profile": "verilator-sim",
        "language_mode": case["language"],
        "compile": compact_process(compile_result, replacements),
        "runs": [],
    }
    executable = build / "sim"
    if compile_result["exit_code"] != 0 or not executable.is_file():
        result["status"] = process_status(compile_result)
        return result

    repeats = max(case["repeat"], 1)
    for index in range(repeats):
        run_result = run_process(
            [str(executable)],
            Path(case["directory"]),
            case["timeout"],
            profile_dir / f"run-{index + 1}.log",
        )
        result["runs"].append(compact_process(run_result, replacements))
    result["status"] = (
        "accepted"
        if all(run["status"] == "accepted" for run in result["runs"])
        else "simulation-failed"
    )
    result["observations"] = unique_observations(result["runs"])
    result["deterministic"] = runs_are_deterministic(result["runs"])
    return result


def yosys_profile(
    case: dict[str, Any],
    profile_dir: Path,
    profile_name: str,
    default_mode: str,
) -> dict[str, Any]:
    if case.get("yosys_sources"):
        case_dir = Path(case["directory"])
        sources = [(case_dir / source).resolve() for source in case["yosys_sources"]]
    else:
        sources = resolve_sources(case)
    build = profile_dir / "build"
    build.mkdir(parents=True, exist_ok=True)
    language_flag = LANGUAGE_FLAGS[case["language"]]["yosys"]
    read_parts = ["read_verilog"]
    if language_flag:
        read_parts.append(language_flag)
    if case.get("yosys_nosynthesis"):
        read_parts.append("-nosynthesis")
    read_parts.extend(shlex.quote(str(source)) for source in sources)
    script = [" ".join(read_parts)]
    mode = case.get("yosys_mode", default_mode)
    top = case.get("yosys_top", case["top"])
    if mode == "read":
        script.append("hierarchy -check")
    else:
        hierarchy_parts = ["hierarchy", "-check", "-top", shlex.quote(top)]
        for name, value in case.get("yosys_chparams", {}).items():
            hierarchy_parts.extend(["-chparam", shlex.quote(str(name)), shlex.quote(str(value))])
        script.extend(
            [
                " ".join(hierarchy_parts),
                "proc",
                "opt",
                "stat",
                f"write_json {shlex.quote(str(build / 'design.json'))}",
                f"write_rtlil {shlex.quote(str(build / 'design.rtlil'))}",
            ]
        )
    command = ["yosys", "-Q", "-p", "\n".join(script)]
    result = run_process(
        command,
        Path(case["directory"]),
        case["timeout"],
        profile_dir / "synth.log",
    )
    replacements = [
        (str(ROOT), "<ROOT>"),
        (str(Path(case["directory"]).resolve()), "<CASE>"),
        (str(profile_dir.resolve()), "<PROFILE>"),
    ]
    compact = compact_process(result, replacements)
    combined = normalize_text(result["stdout"] + "\n" + result["stderr"], replacements)
    cell_counts: Counter[str] = Counter()
    design_json_path = build / "design.json"
    design_parsed = False
    if design_json_path.is_file():
        try:
            with design_json_path.open(encoding="utf-8") as stream:
                design = json.load(stream)
            design_parsed = True
            for module in design.get("modules", {}).values():
                for cell in module.get("cells", {}).values():
                    cell_counts[str(cell.get("type", "unknown"))] += 1
            module_ports = {
                name: {
                    port_name: {
                        "direction": port.get("direction"),
                        "width": len(port.get("bits", [])),
                        "bits": port.get("bits", []),
                    }
                    for port_name, port in module.get("ports", {}).items()
                }
                for name, module in design.get("modules", {}).items()
            }
            module_outputs: dict[str, dict[str, str]] = {}
            for name, module in design.get("modules", {}).items():
                ports = module.get("ports", {})
                inputs = {
                    port_name: port.get("bits", [])
                    for port_name, port in ports.items()
                    if port.get("direction") == "input"
                }
                outputs: dict[str, str] = {}
                for port_name, port in ports.items():
                    if port.get("direction") != "output":
                        continue
                    bits = port.get("bits", [])
                    if bits and all(isinstance(bit, str) and bit in {"0", "1", "x", "z"} for bit in bits):
                        outputs[port_name] = "constant:" + "".join(map(str, bits))
                        continue
                    alias = next(
                        (input_name for input_name, input_bits in inputs.items() if bits == input_bits),
                        None,
                    )
                    outputs[port_name] = f"alias:{alias}" if alias else "logic"
                module_outputs[name] = outputs
        except (OSError, ValueError, TypeError):
            cell_counts = Counter()
            module_ports = {}
            module_outputs = {}
    else:
        module_ports = {}
        module_outputs = {}
    if not design_parsed:
        for cell in ("$dlatch", "$dff", "$adff", "$mux", "$mem"):
            cell_counts[cell] = len(
                re.findall(rf"(?:^|\s){re.escape(cell)}(?:\s|$)", combined)
            )
    compact.update(
        {
            "profile": profile_name,
            "language_mode": case["language"],
            "mode": mode,
            "top": top,
            "cell_summary": dict(sorted(cell_counts.items())),
            "module_ports": module_ports,
            "module_outputs": module_outputs,
            "design_json": str(design_json_path.relative_to(RESULTS))
            if design_json_path.is_file()
            else None,
            "design_rtlil": str((build / "design.rtlil").relative_to(RESULTS))
            if (build / "design.rtlil").is_file()
            else None,
        }
    )
    return compact


def yosys_eval_profile(case: dict[str, Any], profile_dir: Path) -> dict[str, Any]:
    config = case["yosys_eval"]
    case_dir = Path(case["directory"])
    source_names = config.get("sources", case.get("yosys_sources", case["sources"]))
    sources = [(case_dir / source).resolve() for source in source_names]
    top = config.get("top", case.get("yosys_top", case["top"]))
    language_flag = LANGUAGE_FLAGS[case["language"]]["yosys"]
    input_widths = {name: int(width) for name, width in config.get("input_widths", {}).items()}
    outputs = list(config.get("outputs", []))

    read_parts = ["read_verilog"]
    if language_flag:
        read_parts.append(language_flag)
    read_parts.extend(shlex.quote(str(source)) for source in sources)
    script = [
        " ".join(read_parts),
        f"hierarchy -check -top {shlex.quote(top)}",
        "proc",
        "opt",
    ]
    for phase in config.get("stimulus", []):
        eval_parts = ["eval"]
        for name, value in phase.get("set", {}).items():
            if name not in input_widths:
                raise ValueError(f"yosys-eval input width missing for {name!r}")
            width = input_widths[name]
            literal = f"{width}'h{int(value):x}"
            eval_parts.extend(["-set", name, literal])
        eval_parts.append(shlex.quote(top))
        script.append(" ".join(eval_parts))

    command = ["yosys", "-Q", "-p", "\n".join(script)]
    result = run_process(
        command,
        case_dir,
        case["timeout"],
        profile_dir / "eval.log",
    )
    replacements = [
        (str(ROOT), "<ROOT>"),
        (str(case_dir.resolve()), "<CASE>"),
        (str(profile_dir.resolve()), "<PROFILE>"),
    ]
    compact = compact_process(result, replacements)

    parsed_values: list[dict[str, str]] = []
    current: dict[str, str] = {}
    eval_pattern = re.compile(r"Eval result:\s+\\?([A-Za-z0-9_.$]+)\s*=\s*(.+)")
    for line in result["stdout"].splitlines():
        match = eval_pattern.search(line)
        if not match:
            continue
        name, raw_value = match.groups()
        value = raw_value.strip().rstrip(".")
        binary = re.fullmatch(r"(\d+)'([01xz]+)", value, re.IGNORECASE)
        if binary:
            width, bits = binary.groups()
            bits = bits.lower()
            if int(width) % 4 == 0 and all(bit in "01" for bit in bits):
                value = f"{int(bits, 2):0{int(width) // 4}x}"
            else:
                value = f"{width}'b{bits}"
        current[name] = value
        if outputs and all(output in current for output in outputs):
            parsed_values.append(current)
            current = {}
    if current and outputs:
        parsed_values.append(current)

    observations: list[str] = []
    for index, phase in enumerate(config.get("stimulus", [])):
        label = phase.get("label", f"phase_{index}")
        if index >= len(parsed_values):
            continue
        values = parsed_values[index]
        for output in phase.get("outputs", outputs):
            if output in values:
                observations.append(f"{label} {output}={values[output]}")

    compact.update(
        {
            "profile": "yosys-eval",
            "language_mode": case["language"],
            "top": top,
            "observations": observations,
            "deterministic": True,
        }
    )
    expected_count = sum(
        len(phase.get("outputs", outputs)) for phase in config.get("stimulus", [])
    )
    if (
        compact.get("status") == "accepted"
        and expected_count
        and len(observations) < expected_count
    ):
        compact["status"] = "evaluation-incomplete"
        compact["error"] = (
            f"Yosys eval returned {len(observations)} of {expected_count} outputs"
        )
    return compact


def unique_observations(runs: list[dict[str, Any]]) -> list[str]:
    seen: set[str] = set()
    values: list[str] = []
    for run in runs:
        for observation in run.get("observations", []):
            if observation not in seen:
                seen.add(observation)
                values.append(observation)
    return values


def runs_are_deterministic(runs: list[dict[str, Any]]) -> bool:
    if not runs:
        return True
    baseline = runs[0].get("observations", [])
    return all(run.get("observations", []) == baseline for run in runs[1:])


def execute_case(case: dict[str, Any]) -> dict[str, Any]:
    case_dir = Path(case["directory"])
    sources = resolve_sources(case)
    case_result_dir = RESULTS / "cases" / case["id"]
    if case_result_dir.exists():
        shutil.rmtree(case_result_dir)
    case_result_dir.mkdir(parents=True)

    results: dict[str, Any] = {}
    started = time.time()
    for profile in case["profiles"]:
        profile_dir = case_result_dir / profile
        profile_dir.mkdir(parents=True, exist_ok=True)
        print(f"[{case['id']}] {profile}", flush=True)
        try:
            if profile == "iverilog-sim":
                result = iverilog_profile(case, profile_dir)
            elif profile == "verilator-lint":
                result = verilator_lint_profile(case, profile_dir)
            elif profile == "verilator-sim":
                result = verilator_sim_profile(case, profile_dir)
            elif profile == "yosys-synth":
                result = yosys_profile(case, profile_dir, profile, "synth")
            elif profile == "yosys-read":
                result = yosys_profile(case, profile_dir, profile, "read")
            elif profile == "yosys-eval":
                result = yosys_eval_profile(case, profile_dir)
            else:
                raise ValueError(f"unknown profile {profile!r}")
        except Exception as exc:  # Preserve one failing case in the overall run.
            result = {
                "profile": profile,
                "status": "harness-error",
                "error": f"{type(exc).__name__}: {exc}",
            }
        results[profile] = result
        if profile in {"iverilog-sim", "verilator-sim"}:
            shutil.rmtree(profile_dir / "build", ignore_errors=True)
        if profile == "verilator-sim":
            (profile_dir / "sim_main.cpp").unlink(missing_ok=True)

    return {
        "id": case["id"],
        "title": case.get("title", case["id"]),
        "category": case.get("category", "uncategorized"),
        "priority": case.get("priority", "P2"),
        "question": case.get("question", ""),
        "language_mode": case["language"],
        "top": case["top"],
        "source_hashes": {str(path.relative_to(case_dir)): sha256_file(path) for path in sources},
        "case_hash": sha256_file(case_dir / "case.json"),
        "expected_profile_statuses": case.get("expected_profile_statuses", {}),
        "elapsed_seconds": round(time.time() - started, 3),
        "profiles": results,
    }


def discover_cases(selector: argparse.Namespace) -> list[Path]:
    if not CORPUS.is_dir():
        raise SystemExit(f"corpus directory not found: {CORPUS}")
    cases = sorted(
        path.parent
        for path in CORPUS.glob("*/case.json")
        if path.parent.name != "_template"
    )
    if selector.case:
        wanted = set(selector.case)
        cases = [path for path in cases if path.name in wanted]
        missing = wanted - {path.name for path in cases}
        if missing:
            raise SystemExit(f"unknown case(s): {', '.join(sorted(missing))}")
    if selector.category:
        wanted_categories = set(selector.category)
        filtered: list[Path] = []
        for path in cases:
            with (path / "case.json").open(encoding="utf-8") as stream:
                category = json.load(stream).get("category", "uncategorized")
            if category in wanted_categories:
                filtered.append(path)
        cases = filtered
    if not cases:
        raise SystemExit("no cases selected")
    return cases


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--case", action="append", help="case ID; repeatable")
    parser.add_argument("--category", action="append", help="category; repeatable")
    parser.add_argument(
        "--clean",
        action="store_true",
        help="remove the entire results/latest directory before running",
    )
    args = parser.parse_args()

    if args.clean and RESULTS.exists():
        shutil.rmtree(RESULTS)
    RESULTS.mkdir(parents=True, exist_ok=True)

    case_paths = discover_cases(args)
    base_manifest: dict[str, Any] = {
        "schema_version": 1,
        "started_unix": int(time.time()),
        "started_at": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
        "tool_versions": tool_versions(),
        "environment": {
            "platform": sys.platform,
            "cwd": os.getcwd(),
        },
    }
    with MANIFEST_PATH.open("w", encoding="utf-8") as stream:
        json.dump(base_manifest, stream, indent=2)
        stream.write("\n")

    index: dict[str, Any] = {}
    if INDEX_PATH.is_file():
        with INDEX_PATH.open(encoding="utf-8") as stream:
            index = json.load(stream)

    failed = False
    for case_path in case_paths:
        try:
            case = load_case(case_path)
            case_result = execute_case(case)
        except Exception as exc:
            failed = True
            case_result = {
                "id": case_path.name,
                "status": "harness-load-error",
                "error": f"{type(exc).__name__}: {exc}",
            }
        index[case_result["id"]] = case_result
        print(json.dumps(case_result, indent=2), flush=True)
        expected_statuses = case_result.get("expected_profile_statuses", {})
        for profile_name, profile_result in case_result.get("profiles", {}).items():
            status = profile_result.get("status")
            if status in {
                "harness-error",
                "tool-error",
                "timeout",
                "simulation-failed",
            } and expected_statuses.get(profile_name) != status:
                failed = True

    with INDEX_PATH.open("w", encoding="utf-8") as stream:
        json.dump(index, stream, indent=2, sort_keys=True)
        stream.write("\n")

    base_manifest.update(
        {
            "finished_unix": int(time.time()),
            "case_count": len(index),
            "case_ids": sorted(index),
            "index": str(INDEX_PATH.relative_to(ROOT)),
            "failed": failed,
        }
    )
    with MANIFEST_PATH.open("w", encoding="utf-8") as stream:
        json.dump(base_manifest, stream, indent=2)
        stream.write("\n")

    print(f"Wrote {INDEX_PATH.relative_to(ROOT)} for {len(index)} case(s)")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
