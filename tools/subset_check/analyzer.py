"""Static rules for the conservative three-tool Verilog subset."""

from __future__ import annotations

from collections import defaultdict
from dataclasses import asdict, dataclass, field
from pathlib import Path
import re
from typing import Iterable

from .lexer import Comment, ScanResult, Token, scan


COMMON_SUBSET_URL = "docs/common-subset.md"

DECL_STARTS = {
    "wire",
    "reg",
    "integer",
    "input",
    "output",
    "inout",
    "logic",
    "tri",
    "tri0",
    "tri1",
    "wand",
    "wor",
    "supply0",
    "supply1",
}
TYPE_WORDS = {
    "wire",
    "reg",
    "integer",
    "logic",
    "tri",
    "wand",
    "wor",
    "signed",
    "unsigned",
}
SYSTEM_OR_KEYWORD = {
    "assign",
    "always",
    "initial",
    "begin",
    "end",
    "if",
    "else",
    "case",
    "casez",
    "casex",
    "endcase",
    "for",
    "while",
    "repeat",
    "forever",
    "module",
    "endmodule",
    "input",
    "output",
    "inout",
    "wire",
    "reg",
    "integer",
    "parameter",
    "localparam",
    "genvar",
    "generate",
    "endgenerate",
    "function",
    "endfunction",
    "task",
    "endtask",
    "posedge",
    "negedge",
    "default",
}

SV_1364_DENY = {
    "logic",
    "always_comb",
    "always_ff",
    "always_latch",
    "unique",
    "unique0",
    "priority",
    "typedef",
    "struct",
    "union",
    "enum",
    "interface",
    "endinterface",
    "class",
    "endclass",
    "package",
    "endpackage",
    "int",
    "bit",
    "byte",
    "shortint",
    "longint",
}

ALWAYS_DISALLOWED = {
    "fork",
    "join",
    "join_any",
    "join_none",
    "pullup",
    "pulldown",
    "wand",
    "wor",
    "tri",
    "tri0",
    "tri1",
    "supply0",
    "supply1",
    "force",
    "release",
    "deassign",
}

SYSTEM_TASK_ERRORS = {"$finish", "$stop", "$fatal", "$error"}
SYSTEM_TASK_WARNINGS = {
    "$display",
    "$write",
    "$monitor",
    "$strobe",
    "$dumpfile",
    "$dumpvars",
    "$dumpon",
    "$dumpoff",
    "$time",
}

MISMATCH = {
    "XZ_VALUE": (
        "Icarus is four-state; Verilator collapses variable X/Z values to a "
        "two-state view in the tested profile."
    ),
    "DELAY": "Icarus honors # delays while Verilator erases them.",
    "INITIAL": (
        "Initial execution is simulation-specific and can be ignored or "
        "reinterpreted by Yosys synthesis."
    ),
    "FORK": "Icarus accepts fork/join; Verilator and Yosys reject the tested form.",
    "MULTI_DRIVER": (
        "Icarus resolves nets four-state, Verilator commonly selects a later "
        "driver, and Yosys commonly selects the first or optimizes differently."
    ),
    "LOOP": "Runtime loop bounds execute in simulators but are rejected by Yosys synthesis.",
    "CALLABLE": "Static locals, recursion, task timing, and side-effecting actuals differ across tools.",
    "DECLARATION": "Implicit, duplicate, and conflicting declarations have different acceptance policies.",
    "ANNOTATION": "Synthesis pragmas can affect Yosys without changing default simulation behavior.",
    "Z_STRENGTH": "Z, strength, and wired-net support differs across all three tools.",
    "OUT_OF_RANGE": "Icarus produces X for out-of-range selects while Verilator aliases the index in probes.",
    "DIV_ZERO": "Icarus produces X for division by zero while Verilator produces zero.",
    "UNSIZED_BASED": "Yosys sign-extends some high-bit unsized based literals that simulators zero-extend.",
    "POWER_CONTEXT": "Verilator widens the unsigned unary-minus power base differently in probes.",
    "CASE_DEFAULT": "Incomplete cases can infer latches in Yosys and expose simulator initial-value differences.",
    "SV1364": "The construct is outside the selected IEEE 1364-2005 language mode.",
}


@dataclass
class Finding:
    code: str
    severity: str
    line: int
    column: int
    message: str
    feature: str
    mismatch: str
    fix: str
    file: str
    snippet: str = ""

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass
class ModuleRegion:
    name: str
    start_token: int
    end_token: int
    header_end_token: int
    ansi_style: bool


@dataclass
class CallableRegion:
    kind: str
    name: str
    start_token: int
    end_token: int
    header_end_token: int
    automatic: bool


@dataclass
class Declaration:
    name: str
    kind: str
    direction: str | None
    storage: str | None
    line: int
    token_index: int
    module: str | None
    msb: int | None = None
    lsb: int | None = None
    initialized: bool = False

    @property
    def width(self) -> int | None:
        if self.msb is None or self.lsb is None:
            return None
        return abs(self.msb - self.lsb) + 1

    def contains_index(self, index: int) -> bool:
        if self.msb is None or self.lsb is None:
            return index == 0
        low = min(self.msb, self.lsb)
        high = max(self.msb, self.lsb)
        return low <= index <= high


@dataclass
class AnalysisResult:
    verdict: str
    findings: list[Finding]
    files: list[str]
    language: str
    top: str | None = None
    tool_results: list[dict] = field(default_factory=list)

    @property
    def error_count(self) -> int:
        return sum(item.severity == "error" for item in self.findings)

    @property
    def warning_count(self) -> int:
        return sum(item.severity == "warning" for item in self.findings)

    def to_dict(self) -> dict:
        return {
            "verdict": self.verdict,
            "files": self.files,
            "language": self.language,
            "top": self.top,
            "errors": self.error_count,
            "warnings": self.warning_count,
            "findings": [item.to_dict() for item in self.findings],
            "tools": self.tool_results,
            "reference": COMMON_SUBSET_URL,
        }


def _lower(token: Token) -> str:
    return token.value.lower()


def _find_matching(tokens: list[Token], start: int, opener: str, closer: str) -> int | None:
    depth = 0
    for index in range(start, len(tokens)):
        value = tokens[index].value
        if value == opener:
            depth += 1
        elif value == closer:
            depth -= 1
            if depth == 0:
                return index
    return None


def _split_top_level(tokens: list[Token], separator: str) -> list[list[Token]]:
    result: list[list[Token]] = []
    current: list[Token] = []
    depth = 0
    for token in tokens:
        if token.value in {"(", "[", "{"}:
            depth += 1
        elif token.value in {")", "]", "}"}:
            depth -= 1
        if token.value == separator and depth == 0:
            result.append(current)
            current = []
        else:
            current.append(token)
    result.append(current)
    return result


def _parse_int(value: str) -> int | None:
    cleaned = value.replace("_", "")
    try:
        return int(cleaned, 10)
    except ValueError:
        return None


def _module_for_token(modules: list[ModuleRegion], token_index: int) -> ModuleRegion | None:
    for module in modules:
        if module.start_token <= token_index <= module.end_token:
            return module
    return None


def _discover_modules(tokens: list[Token]) -> list[ModuleRegion]:
    modules: list[ModuleRegion] = []
    index = 0
    while index < len(tokens):
        if _lower(tokens[index]) != "module":
            index += 1
            continue
        name = ""
        header_end = index
        for cursor in range(index + 1, len(tokens)):
            if tokens[cursor].kind == "identifier" and not name:
                name = tokens[cursor].value
            if tokens[cursor].value == ";":
                header_end = cursor
                break
        end = len(tokens) - 1
        depth = 0
        for cursor in range(index + 1, len(tokens)):
            value = _lower(tokens[cursor])
            if value == "module":
                depth += 1
            elif value == "endmodule":
                if depth == 0:
                    end = cursor
                    break
                depth -= 1
        header_text = " ".join(_lower(token) for token in tokens[index:header_end])
        has_port_list = any(
            token.value == "(" for token in tokens[index + 1:header_end]
        )
        ansi = not has_port_list or any(
            keyword in header_text.split()
            for keyword in ("input", "output", "inout")
        )
        modules.append(
            ModuleRegion(
                name=name,
                start_token=index,
                end_token=end,
                header_end_token=header_end,
                ansi_style=ansi,
            )
        )
        index = end + 1
    return modules


def _parse_range(tokens: list[Token], start: int) -> tuple[int | None, int | None, int]:
    if start >= len(tokens) or tokens[start].value != "[":
        return None, None, start
    end = _find_matching(tokens, start, "[", "]")
    if end is None:
        return None, None, start
    content = tokens[start + 1:end]
    parts = _split_top_level(content, ":")
    if len(parts) == 2:
        left = parts[0][0].value if len(parts[0]) == 1 else None
        right = parts[1][0].value if len(parts[1]) == 1 else None
        return _parse_int(left or ""), _parse_int(right or ""), end + 1
    return None, None, end + 1


def _parse_declarations(
    tokens: list[Token],
    modules: list[ModuleRegion],
) -> list[Declaration]:
    declarations: list[Declaration] = []
    index = 0
    while index < len(tokens):
        word = _lower(tokens[index])
        if word not in DECL_STARTS:
            index += 1
            continue
        if index > 0 and _lower(tokens[index - 1]) in {"parameter", "localparam"}:
            index += 1
            continue
        if index > 0 and _lower(tokens[index - 1]) in {"function", "task"}:
            index += 1
            continue
        if (
            word == "integer"
            and index >= 2
            and tokens[index - 1].value == "("
            and _lower(tokens[index - 2]) == "for"
        ):
            index += 1
            continue

        direction = word if word in {"input", "output", "inout"} else None
        base_kind = word
        cursor = index + 1
        storage: str | None = None
        while cursor < len(tokens) and _lower(tokens[cursor]) in TYPE_WORDS:
            candidate = _lower(tokens[cursor])
            if candidate in {"wire", "reg", "integer", "logic", "tri", "wand", "wor"}:
                storage = candidate
            cursor += 1

        msb, lsb, cursor = _parse_range(tokens, cursor)
        consumed_any = False
        while cursor < len(tokens):
            current = tokens[cursor]
            current_lower = _lower(current)
            if (
                consumed_any
                and (
                    current_lower in DECL_STARTS
                    or current.value in {";", ")"}
                )
            ):
                break
            if current.kind == "identifier" and current_lower not in TYPE_WORDS:
                name = current.value
                module = _module_for_token(modules, cursor)
                initialized = False
                lookahead = cursor + 1
                while lookahead < len(tokens) and tokens[lookahead].value == "[":
                    end = _find_matching(tokens, lookahead, "[", "]")
                    if end is None:
                        break
                    lookahead = end + 1
                if lookahead < len(tokens) and tokens[lookahead].value == "=":
                    initialized = True
                declarations.append(
                    Declaration(
                        name=name,
                        kind=base_kind,
                        direction=direction,
                        storage=storage,
                        line=current.line,
                        token_index=cursor,
                        module=module.name if module else None,
                        msb=msb,
                        lsb=lsb,
                        initialized=initialized,
                    )
                )
                consumed_any = True
                cursor += 1
                # Skip unpacked dimensions.
                while cursor < len(tokens) and tokens[cursor].value == "[":
                    end = _find_matching(tokens, cursor, "[", "]")
                    if end is None:
                        break
                    cursor = end + 1
                if cursor < len(tokens) and tokens[cursor].value == "=":
                    depth = 0
                    while cursor < len(tokens):
                        value = tokens[cursor].value
                        if value in {"(", "[", "{"}:
                            depth += 1
                        elif value in {")", "]", "}"}:
                            depth = max(0, depth - 1)
                        if value == "," and depth == 0:
                            break
                        if value in {";", ")"} and depth == 0:
                            break
                        cursor += 1
                if cursor < len(tokens) and tokens[cursor].value == ",":
                    cursor += 1
                    continue
                if cursor < len(tokens) and (
                    _lower(tokens[cursor]) in DECL_STARTS
                    or tokens[cursor].value in {";", ")"}
                ):
                    break
            else:
                cursor += 1
        index = max(cursor, index + 1)
    return declarations


def _discover_callables(tokens: list[Token]) -> list[CallableRegion]:
    callables: list[CallableRegion] = []
    index = 0
    while index < len(tokens):
        kind = _lower(tokens[index])
        if kind not in {"function", "task"}:
            index += 1
            continue
        end_word = "endfunction" if kind == "function" else "endtask"
        end = len(tokens) - 1
        depth = 0
        for cursor in range(index + 1, len(tokens)):
            value = _lower(tokens[cursor])
            if value == kind:
                depth += 1
            elif value == end_word:
                if depth == 0:
                    end = cursor
                    break
                depth -= 1
        header_end = index
        for cursor in range(index + 1, min(end, len(tokens) - 1) + 1):
            if tokens[cursor].value in {";", "("}:
                header_end = cursor
                break
        name = ""
        for cursor in range(index + 1, header_end):
            token = tokens[cursor]
            if token.kind == "identifier" and _lower(token) not in {
                "automatic",
                "signed",
                "integer",
                "reg",
                "logic",
                "input",
                "output",
                "inout",
                "wire",
            }:
                name = token.value
        automatic = any(_lower(tokens[cursor]) == "automatic" for cursor in range(index, header_end + 1))
        callables.append(
            CallableRegion(
                kind=kind,
                name=name,
                start_token=index,
                end_token=end,
                header_end_token=header_end,
                automatic=automatic,
            )
        )
        index = end + 1
    return callables


def _constant_names(tokens: list[Token], declarations: list[Declaration]) -> set[str]:
    constants = {item.name for item in declarations if item.kind in {"parameter", "localparam", "genvar"}}
    for index, token in enumerate(tokens):
        if _lower(token) in {"parameter", "localparam", "genvar"}:
            cursor = index + 1
            while cursor < len(tokens) and tokens[cursor].value not in {";"}:
                if tokens[cursor].kind == "identifier":
                    constants.add(tokens[cursor].value)
                cursor += 1
    return constants


class FileAnalyzer:
    def __init__(self, path: Path, language: str):
        self.path = path
        self.language = language
        self.text = path.read_text(encoding="utf-8")
        self.scan = scan(self.text)
        self.tokens = self.scan.tokens
        self.findings: list[Finding] = []
        self.modules = _discover_modules(self.tokens)
        self.declarations = _parse_declarations(self.tokens, self.modules)
        self.constants = _constant_names(self.tokens, self.declarations)
        self.callables = _discover_callables(self.tokens)
        self.loop_locals = self.discover_loop_locals()

    def discover_loop_locals(self) -> set[str]:
        names: set[str] = set()
        for index, token in enumerate(self.tokens):
            if _lower(token) != "for" or index + 1 >= len(self.tokens):
                continue
            if self.tokens[index + 1].value != "(":
                continue
            close = _find_matching(self.tokens, index + 1, "(", ")")
            if close is None:
                continue
            parts = _split_top_level(self.tokens[index + 2:close], ";")
            if not parts:
                continue
            initializer = parts[0]
            if any(_lower(item) in {"integer", "int"} for item in initializer):
                for cursor, item in enumerate(initializer):
                    if (
                        item.kind == "identifier"
                        and cursor + 1 < len(initializer)
                        and initializer[cursor + 1].value == "="
                    ):
                        names.add(item.value)
        return names

    def add(
        self,
        code: str,
        severity: str,
        message: str,
        token: Token | None = None,
        line: int | None = None,
        column: int | None = None,
        feature: str = "",
        mismatch: str = "",
        fix: str = "",
    ) -> None:
        actual_line = line if line is not None else token.line if token else 1
        actual_column = column if column is not None else token.column if token else 1
        lines = self.text.splitlines()
        snippet = lines[actual_line - 1].strip() if 0 < actual_line <= len(lines) else ""
        self.findings.append(
            Finding(
                code=code,
                severity=severity,
                line=actual_line,
                column=actual_column,
                message=message,
                feature=feature,
                mismatch=mismatch,
                fix=fix,
                file=str(self.path),
                snippet=snippet,
            )
        )

    def analyze(self) -> list[Finding]:
        self.check_values()
        self.check_timing()
        self.check_frontend()
        self.check_annotations()
        self.check_loops()
        self.check_callables()
        self.check_declarations()
        self.check_drivers()
        self.check_expressions()
        self.check_cases()
        self.deduplicate()
        return self.findings

    def check_values(self) -> None:
        for token in self.tokens:
            if token.kind != "number":
                continue
            if re.search(r"[xXzZ]", token.value):
                self.add(
                    "SUB-VALUE-XZ",
                    "error",
                    "four-state literal or literal digit",
                    token,
                    feature="X/Z value",
                    mismatch=MISMATCH["XZ_VALUE"],
                    fix="Use only 0/1 literals and drive every signal to a defined value.",
                )
                continue
            if "'" in token.value and not re.match(r"\d", token.value):
                self.check_unsized_based(token)

    def check_unsized_based(self, token: Token) -> None:
        match = re.fullmatch(r"'([sS]?)([bBoOdDhH])([0-9a-fA-F_]+)", token.value)
        if not match:
            return
        signed, base, digits = match.groups()
        if signed:
            return
        digits = digits.replace("_", "")
        try:
            value = int(digits, {"b": 2, "o": 8, "d": 10, "h": 16}[base.lower()])
        except ValueError:
            return
        if value & 0x80000000:
            self.add(
                "SUB-VALUE-UNSIZED-HIGHBIT",
                "error",
                "unsized based literal has bit 31 set",
                token,
                feature="unsized based literal extension",
                mismatch=MISMATCH["UNSIZED_BASED"],
                fix="Give the literal an explicit width and signedness.",
            )

    def check_timing(self) -> None:
        for index, token in enumerate(self.tokens):
            if token.value == "#":
                next_value = self.tokens[index + 1].value if index + 1 < len(self.tokens) else ""
                if next_value != "(":
                    self.add(
                        "SUB-TIME-DELAY",
                        "error",
                        "# delay control",
                        token,
                        feature="delay",
                        mismatch=MISMATCH["DELAY"],
                        fix="Remove timing controls from synthesizable RTL.",
                    )
            if _lower(token) == "initial":
                self.add(
                    "SUB-INITIAL",
                    "error",
                    "initial block",
                    token,
                    feature="initial execution",
                    mismatch=MISMATCH["INITIAL"],
                    fix="Use clocked logic plus an explicit reset instead of initial behavior.",
                )
            if _lower(token) == "wait":
                self.add(
                    "SUB-WAIT",
                    "error",
                    "wait statement",
                    token,
                    feature="event suspension",
                    mismatch=MISMATCH["INITIAL"],
                    fix="Rewrite as clocked/event-controlled logic accepted by synthesis.",
                )

    def check_frontend(self) -> None:
        seen_system_warnings: set[str] = set()
        for token in self.tokens:
            raw_word = _lower(token)
            word = raw_word.lstrip("`")
            if token.kind == "preproc" and raw_word in {
                "`yosys",
                "`verilator",
                "`__icarus__",
                "`ifdef",
                "`ifndef",
            }:
                if raw_word in {"`yosys", "`verilator", "`__icarus__"}:
                    self.add(
                        "SUB-PREPROC-TOOL",
                        "error",
                        f"tool-specific macro {token.value}",
                        token,
                        feature="preprocessing",
                        mismatch="The three tools define different tool-identification macros.",
                        fix="Remove tool-dependent source selection.",
                    )
            if word == "default_nettype":
                self.add(
                    "SUB-DEFAULT-NETTYPE",
                    "warning",
                    "default_nettype directive",
                    token,
                    feature="implicit-net policy",
                    mismatch="Yosys did not enforce `default_nettype none` in the tested profile.",
                    fix="Declare every net explicitly and do not rely on the directive for portability.",
                )
            if word == "include":
                self.add(
                    "SUB-INCLUDE",
                    "warning",
                    "preprocessor include is not expanded by static-only checking",
                    token,
                    feature="preprocessing",
                    mismatch="Included source is not covered by the static subset scan.",
                    fix="Check included files separately or use tool checks for acceptance.",
                )
            if word in SYSTEM_TASK_ERRORS:
                self.add(
                    "SUB-SYSTEM-TASK-SIM",
                    "error",
                    f"simulation-only system task {token.value}",
                    token,
                    feature="system task",
                    mismatch="Yosys may reject or execute this during front-end processing.",
                    fix="Keep simulation-only tasks out of synthesis sources.",
                )
            elif word in SYSTEM_TASK_WARNINGS:
                if word not in seen_system_warnings:
                    seen_system_warnings.add(word)
                    self.add(
                        "SUB-SYSTEM-TASK",
                        "warning",
                        f"simulation system task {token.value}",
                        token,
                        feature="system task",
                        mismatch="System task handling is outside the common synthesis subset.",
                        fix="Move observability code to a simulation-only testbench.",
                    )
            if word in SV_1364_DENY and self.language == "1364-2005":
                self.add(
                    "SUB-FRONTEND-SV",
                    "error",
                    f"SystemVerilog construct {token.value} in 1364-2005 mode",
                    token,
                    feature="language mode",
                    mismatch=MISMATCH["SV1364"],
                    fix="Use 1364-2005 syntax or explicitly select 1800-2012.",
                )
            if word in ALWAYS_DISALLOWED:
                self.add(
                    "SUB-FRONTEND-UNSUPPORTED",
                    "error",
                    f"unsupported or tool-specific construct {token.value}",
                    token,
                    feature="front-end support",
                    mismatch=(
                        MISMATCH["FORK"]
                        if word in {"fork", "join", "join_any", "join_none"}
                        else MISMATCH["Z_STRENGTH"]
                    ),
                    fix="Remove the construct from the common subset.",
                )
            if word == "casex":
                self.add(
                    "SUB-VALUE-CASEX",
                    "warning",
                    "casex is not part of the verified common subset",
                    token,
                    feature="case matching",
                    mismatch="X/Z wildcard behavior differs between four-state and two-state tools.",
                    fix="Use casez with ? wildcards and explicit defaults.",
                )
            if word in {"real", "realtime", "time"}:
                self.add(
                    "SUB-TYPE-NONRTL",
                    "warning",
                    f"non-integer type {token.value}",
                    token,
                    feature="data type",
                    mismatch="Non-synthesizable types and timing are outside the common RTL subset.",
                    fix="Use integer/packed logic for synthesizable RTL.",
                )

    def check_annotations(self) -> None:
        for comment in self.scan.comments:
            lower = comment.text.lower()
            if "translate_off" in lower or "translate_on" in lower:
                self.add_comment(
                    comment,
                    "SUB-ANNOT-TRANSLATE",
                    "translate_off/on annotation",
                    "Yosys removes the region, but Icarus and the tested Verilator profile do not.",
                    "Use `ifdef SYNTHESIS` or separate simulation and synthesis files.",
                )
            if "full_case" in lower or "parallel_case" in lower:
                self.add_comment(
                    comment,
                    "SUB-ANNOT-CASE",
                    "full_case/parallel_case synthesis directive",
                    "Yosys changes synthesis assumptions; Verilator only checks these with --assert.",
                    "Use explicit complete case logic and a default branch.",
                )
            if "verilator" in lower and re.search(r"\blint_(?:off|on|save|restore)\b", lower):
                self.add_comment(
                    comment,
                    "SUB-ANNOT-VERILATOR",
                    "Verilator diagnostic annotation",
                    "This affects Verilator diagnostics only, not the reference semantics.",
                    "Treat lint suppression as a separate diagnostic policy.",
                    severity="warning",
                )
            elif re.search(r"\b(?:synopsys|synthesis)\b", lower) and not re.search(
                r"full_case|parallel_case|translate_off|translate_on", lower
            ):
                self.add_comment(
                    comment,
                    "SUB-ANNOT-UNKNOWN",
                    "vendor synthesis annotation",
                    MISMATCH["ANNOTATION"],
                    "Remove the annotation or move tool directives to configuration files.",
                    severity="warning",
                )

        for token in self.tokens:
            if token.kind != "attribute":
                continue
            lower = token.value.lower()
            for name in ("full_case", "parallel_case", "blackbox", "keep", "dont_touch", "async_reg", "fsm_encoding"):
                if re.search(rf"\b{name}\b", lower):
                    severity = "error"
                    fix = "Remove the attribute from the portable common subset."
                    self.add(
                        "SUB-ANNOT-ATTRIBUTE",
                        severity,
                        f"tool-specific attribute (* {name} *)",
                        token,
                        feature="synthesis annotation",
                        mismatch=MISMATCH["ANNOTATION"],
                        fix=fix,
                    )

    def add_comment(
        self,
        comment: Comment,
        code: str,
        message: str,
        mismatch: str,
        fix: str,
        severity: str = "error",
    ) -> None:
        self.add(
            code,
            severity,
            message,
            line=comment.line,
            column=comment.column,
            feature="annotation",
            mismatch=mismatch,
            fix=fix,
        )

    def check_loops(self) -> None:
        function_ranges = [
            (item.start_token, item.end_token)
            for item in self.callables
            if item.kind == "function"
        ]
        for index, token in enumerate(self.tokens):
            word = _lower(token)
            if word in {"forever", "disable", "break", "continue", "do"}:
                self.add(
                    "SUB-LOOP-CONTROL",
                    "error",
                    f"loop control '{token.value}'",
                    token,
                    feature="loop control",
                    mismatch=(
                        "Icarus 11.0 rejects break; Verilator accepts break/continue; Yosys "
                        "rejects the tested control."
                    ),
                    fix="Use constant for/repeat loops and a standard if/case structure.",
                )
            if word == "while":
                in_function = any(start < index < end for start, end in function_ranges)
                self.add(
                    "SUB-LOOP-WHILE",
                    "warning" if in_function else "error",
                    "while loop" + (" inside a function" if in_function else " outside a constant function"),
                    token,
                    feature="while loop",
                    mismatch=(
                        "Yosys only accepts while loops in constant functions; Icarus and "
                        "Verilator execute dynamic while loops."
                    ),
                    fix="Use a constant for loop, or keep while inside a provably constant function.",
                )
            if word == "for":
                self.check_for_loop(index, token)
            if word == "repeat":
                self.check_repeat(index, token)

    def check_for_loop(self, index: int, token: Token) -> None:
        open_index = index + 1
        if open_index >= len(self.tokens) or self.tokens[open_index].value != "(":
            return
        close = _find_matching(self.tokens, open_index, "(", ")")
        if close is None:
            return
        parts = _split_top_level(self.tokens[open_index + 1:close], ";")
        if len(parts) != 3:
            return
        if any(_lower(item) in {"integer", "int", "genvar"} for item in parts[0]):
            if self.language == "1364-2005":
                self.add(
                    "SUB-LOOP-INIT-DECL",
                    "error",
                    "loop-local declaration in for initializer",
                    parts[0][0] if parts[0] else token,
                    feature="loop declaration",
                    mismatch="Loop-local declarations are SystemVerilog syntax.",
                    fix="Declare the integer loop variable before the loop under 1364-2005.",
                )
        loop_vars = {
            item.value
            for item in parts[0]
            if item.kind == "identifier" and _lower(item) not in {"integer", "int", "genvar"}
        }
        candidates = {
            item.value
            for item in parts[1]
            if item.kind == "identifier"
            and item.value not in loop_vars
            and item.value not in self.constants
            and _lower(item) not in SYSTEM_OR_KEYWORD
        }
        if candidates:
            self.add(
                "SUB-LOOP-DYNAMIC",
                "error",
                "for loop condition depends on runtime signal(s): " + ", ".join(sorted(candidates)),
                token,
                feature="runtime loop bound",
                mismatch=MISMATCH["LOOP"],
                fix="Use a parameter/localparam or literal constant loop bound.",
            )

    def check_repeat(self, index: int, token: Token) -> None:
        open_index = index + 1
        if open_index >= len(self.tokens) or self.tokens[open_index].value != "(":
            return
        close = _find_matching(self.tokens, open_index, "(", ")")
        if close is None:
            return
        identifiers = {
            item.value
            for item in self.tokens[open_index + 1:close]
            if item.kind == "identifier"
            and item.value not in self.constants
            and _lower(item) not in SYSTEM_OR_KEYWORD
        }
        if identifiers:
            self.add(
                "SUB-LOOP-REPEAT-DYNAMIC",
                "error",
                "repeat count depends on runtime signal(s): " + ", ".join(sorted(identifiers)),
                token,
                feature="runtime repeat count",
                mismatch=MISMATCH["LOOP"],
                fix="Use a literal or parameter repeat count.",
            )

    def check_callables(self) -> None:
        for callable_region in self.callables:
            tokens = self.tokens[callable_region.start_token:callable_region.end_token + 1]
            name = callable_region.name
            if callable_region.kind == "function":
                if not any(_lower(token) == "input" for token in tokens):
                    self.add(
                        "SUB-FUNC-ZERO-INPUT",
                        "error",
                        "function has no input port",
                        tokens[0] if tokens else None,
                        feature="function declaration",
                        mismatch="Icarus 11.0 rejects zero-input functions; Verilator and Yosys accept them.",
                        fix="Add at least one explicit input argument.",
                    )
                calls = [
                    cursor
                    for cursor in range(callable_region.header_end_token + 1, callable_region.end_token)
                    if self.tokens[cursor].kind == "identifier"
                    and self.tokens[cursor].value == name
                    and cursor + 1 < len(self.tokens)
                    and self.tokens[cursor + 1].value == "("
                ]
                if calls:
                    self.add(
                        "SUB-FUNC-RECURSIVE",
                        "error",
                        "recursive function call",
                        self.tokens[calls[0]],
                        feature="recursive callable",
                        mismatch="Verilator rejects recursive calls; Yosys crashed on the tested recursive function.",
                        fix="Use a bounded nonrecursive loop/function.",
                    )
                local_reg = next(
                    (
                        self.tokens[cursor]
                        for cursor in range(
                            callable_region.header_end_token + 1,
                            callable_region.end_token,
                        )
                        if _lower(self.tokens[cursor]) in {"reg", "integer"}
                    ),
                    None,
                )
                if local_reg is not None and not callable_region.automatic:
                    self.add(
                        "SUB-FUNC-STATIC-LOCAL",
                        "warning",
                        "static function-local storage",
                        local_reg,
                        feature="callable lifetime",
                        mismatch="Icarus preserves static locals; Verilator reset them per call in probes.",
                        fix="Mark the function automatic or avoid persistent locals.",
                    )
            else:
                has_input = any(_lower(token) in {"input", "inout"} for token in tokens)
                has_output = any(_lower(token) in {"output", "inout"} for token in tokens)
                if not (has_input or has_output):
                    self.add(
                        "SUB-TASK-NO-ARGS",
                        "warning",
                        "task has no input/output/inout arguments",
                        tokens[0] if tokens else None,
                        feature="task interface",
                        mismatch="Argument-free tasks are outside the verified synthesis subset.",
                        fix="Use explicit input/output task arguments.",
                    )
                calls = [
                    cursor
                    for cursor in range(callable_region.header_end_token + 1, callable_region.end_token)
                    if self.tokens[cursor].kind == "identifier"
                    and self.tokens[cursor].value == name
                    and cursor + 1 < len(self.tokens)
                    and self.tokens[cursor + 1].value == "("
                ]
                if calls:
                    self.add(
                        "SUB-TASK-RECURSIVE",
                        "error",
                        "recursive task call",
                        self.tokens[calls[0]],
                        feature="recursive callable",
                        mismatch="Verilator rejects recursive tasks in the tested profile.",
                        fix="Use a bounded nonrecursive task.",
                    )
                nba = next(
                    (token for token in tokens if token.value == "<="),
                    None,
                )
                if nba is not None:
                    self.add(
                        "SUB-TASK-NBA",
                        "warning",
                        "nonblocking assignment inside a task",
                        nba,
                        feature="task output scheduling",
                        mismatch="Icarus copied X back from the tested NBA task output; Verilator exposed the updated value.",
                        fix="Use blocking assignments to task outputs.",
                    )
                local_reg = next(
                    (
                        self.tokens[cursor]
                        for cursor in range(
                            callable_region.header_end_token + 1,
                            callable_region.end_token,
                        )
                        if _lower(self.tokens[cursor]) in {"reg", "integer"}
                    ),
                    None,
                )
                if local_reg is not None and not callable_region.automatic:
                    self.add(
                        "SUB-TASK-STATIC-LOCAL",
                        "warning",
                        "static task-local storage",
                        local_reg,
                        feature="callable lifetime",
                        mismatch="Icarus preserves static locals; Verilator reset them per call in probes.",
                        fix="Mark the task automatic or avoid persistent locals.",
                    )

    def check_declarations(self) -> None:
        by_module: dict[str, list[Declaration]] = defaultdict(list)
        def scope_for(declaration: Declaration) -> str:
            module = declaration.module or "<global>"
            for callable_region in self.callables:
                if (
                    callable_region.start_token
                    <= declaration.token_index
                    <= callable_region.end_token
                ):
                    return f"{module}:{callable_region.kind}:{callable_region.name}"
            return module

        for declaration in self.declarations:
            by_module[scope_for(declaration)].append(declaration)

        names_by_module: dict[str, set[str]] = defaultdict(set)
        for declaration in self.declarations:
            names_by_module[declaration.module or "<global>"].add(declaration.name)

        for scope, declarations in by_module.items():
            seen: dict[str, Declaration] = {}
            for declaration in declarations:
                prior = seen.get(declaration.name)
                if prior is not None:
                    token = self.tokens[declaration.token_index]
                    self.add(
                        "SUB-DECL-DUPLICATE",
                        "error",
                        f"duplicate declaration of {declaration.name}",
                        token,
                        feature="declaration reuse",
                        mismatch="Icarus rejects duplicate wires; Verilator and Yosys accepted the tested duplicate.",
                        fix="Declare each identifier exactly once.",
                    )
                else:
                    seen[declaration.name] = declaration

        for module in self.modules:
            if not module.ansi_style:
                self.add(
                    "SUB-DECL-NONANSI",
                    "warning",
                    "non-ANSI module port declaration style",
                    self.tokens[module.start_token],
                    feature="port declaration order",
                    mismatch="Icarus rejected the tested late non-ANSI port declarations; Verilator and Yosys accepted.",
                    fix="Use ANSI-style ports with directions and widths in the header.",
                )

        assignment_targets = self.assignment_targets()
        for target, token_indices in assignment_targets.items():
            declarations = [
                item
                for values in by_module.values()
                for item in values
                if item.name == target
            ]
            if not declarations:
                self.add(
                    "SUB-DECL-UNDECLARED-LVALUE",
                    "error",
                    f"assignment target {target} is not declared",
                    self.tokens[token_indices[0]],
                    feature="implicit procedural variable",
                    mismatch="Icarus/Verilator reject undeclared procedural targets; Yosys infers a scalar net.",
                    fix="Declare the target explicitly as reg/logic or wire as appropriate.",
                )

        for declaration in self.declarations:
            if declaration.initialized:
                self.add(
                    "SUB-INITIAL-DECL",
                    "error",
                    f"initial value on declaration {declaration.name}",
                    self.tokens[declaration.token_index],
                    feature="declaration initialization",
                    mismatch=MISMATCH["INITIAL"],
                    fix="Initialize the register through explicit reset logic.",
                )
            if declaration.direction == "output" and declaration.storage not in {"reg", "logic"}:
                if self.has_procedural_assignment(declaration):
                    self.add(
                        "SUB-DECL-OUTPUT-WIRE",
                        "error",
                        f"procedural assignment to output wire {declaration.name}",
                        self.tokens[declaration.token_index],
                        feature="output declaration kind",
                        mismatch="Icarus and Verilator reject procedural wire assignment; Yosys accepted it.",
                        fix="Declare the output as `output reg` or use a continuous assignment.",
                    )

        self.check_implicit_nets(names_by_module)

    def names_for_token(self, token_index: int, names_by_module: dict[str, set[str]]) -> set[str]:
        module = _module_for_token(self.modules, token_index)
        return names_by_module.get(module.name if module else "<global>", set())

    def check_implicit_nets(self, names_by_module: dict[str, set[str]]) -> None:
        for index, token in enumerate(self.tokens):
            if _lower(token) != "assign":
                continue
            end = index + 1
            while end < len(self.tokens) and self.tokens[end].value != ";":
                end += 1
            segment = self.tokens[index + 1:end]
            equals = next((cursor for cursor, item in enumerate(segment) if item.value == "="), None)
            if equals is None:
                continue
            lhs = segment[:equals]
            rhs = segment[equals + 1:]
            declared = self.names_for_token(index, names_by_module)
            for item in lhs:
                if item.kind == "identifier" and item.value not in declared and item.value not in self.constants:
                    self.add(
                        "SUB-DECL-IMPLICIT-LHS",
                        "error",
                        f"implicit net {item.value} on assignment left-hand side",
                        item,
                        feature="implicit net",
                        mismatch="Implicit nets are scalar and `default_nettype none` enforcement differs.",
                        fix="Declare the net explicitly.",
                    )
            for cursor, item in enumerate(rhs):
                if item.kind != "identifier":
                    continue
                if item.value in declared or item.value in self.constants or _lower(item) in SYSTEM_OR_KEYWORD:
                    continue
                if item.value.startswith("$"):
                    continue
                if cursor + 1 < len(rhs) and rhs[cursor + 1].value == "(":
                    continue
                self.add(
                    "SUB-DECL-IMPLICIT-RHS",
                    "warning",
                    f"possible undeclared net {item.value} in expression",
                    item,
                    feature="implicit net",
                    mismatch="Implicit nets default to one bit and declaration enforcement differs.",
                    fix="Declare every net explicitly.",
                )

        for index in range(len(self.tokens) - 3):
            if (
                self.tokens[index].value == "."
                and self.tokens[index + 1].kind == "identifier"
                and self.tokens[index + 2].value == "("
                and self.tokens[index + 3].kind == "identifier"
            ):
                signal = self.tokens[index + 3]
                declared = self.names_for_token(index, names_by_module)
                if signal.value not in declared:
                    self.add(
                        "SUB-DECL-IMPLICIT-PORT",
                        "warning",
                        f"possible implicit net {signal.value} in port connection",
                        signal,
                        feature="implicit net width",
                        mismatch="Implicit port nets remain one bit and can truncate connected ports.",
                        fix="Declare the connected vector with the intended width.",
                    )

    def process_regions(self) -> list[tuple[str, int, int]]:
        regions: list[tuple[str, int, int]] = []
        index = 0
        while index < len(self.tokens):
            word = _lower(self.tokens[index])
            if word not in {"always", "initial"}:
                index += 1
                continue
            cursor = index + 1
            if cursor >= len(self.tokens):
                break
            if _lower(self.tokens[cursor]) == "begin":
                end = self.find_begin_end(cursor)
            else:
                end = cursor
                while end < len(self.tokens) and self.tokens[end].value != ";":
                    end += 1
            regions.append((word, index, end))
            index = end + 1
        return regions

    def find_begin_end(self, start: int) -> int:
        depth = 0
        for cursor in range(start, len(self.tokens)):
            value = _lower(self.tokens[cursor])
            if value == "begin":
                depth += 1
            elif value == "end":
                depth -= 1
                if depth == 0:
                    return cursor
        return len(self.tokens) - 1

    def assignment_targets(self) -> dict[str, list[int]]:
        targets: dict[str, list[int]] = defaultdict(list)
        for word, start, end in self.process_regions():
            for cursor in range(start, min(end, len(self.tokens) - 1)):
                token = self.tokens[cursor]
                if token.kind != "identifier" or _lower(token) in SYSTEM_OR_KEYWORD:
                    continue
                if token.value in self.loop_locals:
                    continue
                next_value = self.tokens[cursor + 1].value
                if next_value in {"=", "<="}:
                    targets[token.value].append(cursor)
        return dict(targets)

    def has_procedural_assignment(self, declaration: Declaration) -> bool:
        return declaration.name in self.assignment_targets()

    def check_drivers(self) -> None:
        continuous: dict[str, list[int]] = defaultdict(list)
        for index, token in enumerate(self.tokens):
            if _lower(token) != "assign":
                continue
            cursor = index + 1
            while cursor < len(self.tokens) and self.tokens[cursor].value != "=":
                cursor += 1
            lhs = [
                item
                for item in self.tokens[index + 1:cursor]
                if item.kind == "identifier"
                and item.value not in {"signed", "unsigned"}
            ]
            if lhs:
                continuous[lhs[0].value].append(index)

        procedural: dict[str, set[int]] = defaultdict(set)
        for _, start, end in self.process_regions():
            for cursor in range(start, min(end, len(self.tokens) - 1)):
                token = self.tokens[cursor]
                if token.kind == "identifier" and self.tokens[cursor + 1].value in {"=", "<="}:
                    procedural[token.value].add(start)

        for name, indices in continuous.items():
            conflict = len(indices) > 1 or name in procedural
            if conflict:
                self.add(
                    "SUB-DRIVER-MULTIPLE",
                    "error",
                    f"multiple drivers for {name}",
                    self.tokens[indices[0]],
                    feature="multiple continuous/procedural drivers",
                    mismatch=MISMATCH["MULTI_DRIVER"],
                    fix="Drive each net from exactly one source in the common subset.",
                )
        for name, process_starts in procedural.items():
            if len(process_starts) > 1:
                first = next(
                    cursor
                    for cursor in range(len(self.tokens) - 1)
                    if self.tokens[cursor].value == name
                    and self.tokens[cursor + 1].value in {"=", "<="}
                )
                self.add(
                    "SUB-DRIVER-PROCESSES",
                    "error",
                    f"{name} is assigned from multiple processes",
                    self.tokens[first],
                    feature="multiple procedural drivers",
                    mismatch=MISMATCH["MULTI_DRIVER"],
                    fix="Combine the assignments into one process or arbitrate before the register.",
                )

    def check_expressions(self) -> None:
        for index, token in enumerate(self.tokens):
            if token.value in {"/", "%"}:
                cursor = index + 1
                while cursor < len(self.tokens) and self.tokens[cursor].value in {"(", "+", "-"}:
                    cursor += 1
                if cursor < len(self.tokens):
                    zero = self.tokens[cursor].value
                    if zero.replace("_", "") in {"0", "0'd0", "0'h0", "0'b0"} or re.fullmatch(
                        r"\d+'[dD]0+", zero
                    ):
                        self.add(
                            "SUB-EXPR-DIV-ZERO",
                            "error",
                            "literal division/modulo by zero",
                            token,
                            feature="division by zero",
                            mismatch=MISMATCH["DIV_ZERO"],
                            fix="Prove the denominator nonzero before division.",
                        )

        masked = self.scan.masked
        for match in re.finditer(r"-\s*(?:\d+'[sS]?[dDhH])?\s*[A-Za-z_]\w*\s*\*\*", masked):
            line = self.text.count("\n", 0, match.start()) + 1
            column = match.start() - self.text.rfind("\n", 0, match.start())
            self.add(
                "SUB-EXPR-POWER-CONTEXT",
                "warning",
                "unary minus followed by power",
                line=line,
                column=column,
                feature="power operand context",
                mismatch=MISMATCH["POWER_CONTEXT"],
                fix="Use an explicitly signed base and verify the 16-bit context result.",
            )

        declarations = {item.name: item for item in self.declarations}
        for index in range(len(self.tokens) - 3):
            name_token = self.tokens[index]
            if (
                name_token.kind == "identifier"
                and self.tokens[index + 1].value == "["
                and self.tokens[index + 2].kind == "number"
                and self.tokens[index + 3].value == "]"
                and name_token.value in declarations
            ):
                index_value = _parse_int(self.tokens[index + 2].value)
                declaration = declarations[name_token.value]
                if index_value is not None and not declaration.contains_index(index_value):
                    self.add(
                        "SUB-EXPR-SELECT-RANGE",
                        "error",
                        f"constant select {name_token.value}[{index_value}] is out of range",
                        self.tokens[index + 2],
                        feature="out-of-range select",
                        mismatch=MISMATCH["OUT_OF_RANGE"],
                        fix="Use an in-range bit/part select.",
                    )

    def check_cases(self) -> None:
        stack: list[int] = []
        for index, token in enumerate(self.tokens):
            word = _lower(token)
            if word in {"case", "casez", "casex"}:
                stack.append(index)
            elif word == "endcase" and stack:
                start = stack.pop()
                has_default = any(
                    _lower(self.tokens[cursor]) == "default"
                    for cursor in range(start + 1, index)
                )
                if not has_default:
                    self.add(
                        "SUB-CASE-NO-DEFAULT",
                        "warning",
                        "case statement has no default",
                        self.tokens[start],
                        feature="incomplete case",
                        mismatch=MISMATCH["CASE_DEFAULT"],
                        fix="Add a default assignment to the complete common subset.",
                    )

    def deduplicate(self) -> None:
        seen: set[tuple[str, int, int, str]] = set()
        unique: list[Finding] = []
        for finding in sorted(self.findings, key=lambda item: (item.line, item.column, item.code)):
            key = (finding.code, finding.line, finding.column, finding.message)
            if key not in seen:
                seen.add(key)
                unique.append(finding)
        self.findings = unique


def analyze_files(
    files: Iterable[Path],
    language: str = "1364-2005",
    top: str | None = None,
    run_tools: bool = False,
    tools: Iterable[str] | None = None,
    include_dirs: Iterable[Path] = (),
    defines: Iterable[str] = (),
    timeout: int = 45,
) -> AnalysisResult:
    file_list = [Path(item).resolve() for item in files]
    findings: list[Finding] = []
    for path in file_list:
        findings.extend(FileAnalyzer(path, language).analyze())

    tool_results: list[dict] = []
    if run_tools:
        from .tool_runner import run_tool_checks

        tool_results = run_tool_checks(
            file_list,
            language=language,
            top=top,
            selected=tools,
            include_dirs=list(include_dirs),
            defines=list(defines),
            timeout=timeout,
        )
        for result in tool_results:
            if result["status"] in {"failed", "crashed"}:
                findings.append(
                    Finding(
                        code=f"TOOL-{result['name'].upper()}",
                        severity="error",
                        line=1,
                        column=1,
                        message=f"{result['name']} rejected or crashed on the source",
                        feature="tool acceptance",
                        mismatch=result.get("summary", ""),
                        fix="Resolve the tool diagnostic, or classify this source as outside the common subset.",
                        file=", ".join(result["files"]),
                    )
                )

    findings.sort(key=lambda item: (item.file, item.line, item.column, item.code))
    if any(item.severity == "error" for item in findings):
        verdict = "OUT_OF_SUBSET"
    elif findings:
        verdict = "REVIEW_REQUIRED"
    else:
        verdict = "IN_SUBSET"

    return AnalysisResult(
        verdict=verdict,
        findings=findings,
        files=[str(path) for path in file_list],
        language=language,
        top=top,
        tool_results=tool_results,
    )
