"""A small comment-aware Verilog lexer used by the subset checker."""

from __future__ import annotations

from dataclasses import dataclass
import re


@dataclass(frozen=True)
class Token:
    kind: str
    value: str
    line: int
    column: int
    offset: int


@dataclass(frozen=True)
class Comment:
    text: str
    line: int
    column: int
    offset: int
    block: bool


@dataclass
class ScanResult:
    text: str
    masked: str
    tokens: list[Token]
    comments: list[Comment]


MULTI_OPERATORS = (
    "<<<=",
    ">>>=",
    "===",
    "!==",
    "<<<",
    ">>>",
    "**",
    "&&",
    "||",
    "==",
    "!=",
    "<=",
    ">=",
    "<<",
    ">>",
    "~&",
    "~|",
    "~^",
    "^~",
    "++",
    "--",
    "+=",
    "-=",
    "*=",
    "/=",
    "%=",
    "&=",
    "|=",
    "^=",
)

NUMBER_RE = re.compile(
    r"(?:"
    r"(?:\d[\d_]*)?'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ?_]+"
    r"|"
    r"\d[\d_]*\.\d[\d_]*(?:[eE][+-]?\d+)?"
    r"|"
    r"\d[\d_]*"
    r")"
)
IDENT_RE = re.compile(r"[A-Za-z_$][A-Za-z0-9_$]*")


def _advance(text: str, start: int, end: int, line: int, column: int) -> tuple[int, int]:
    segment = text[start:end]
    newlines = segment.count("\n")
    if newlines:
        return line + newlines, len(segment.rsplit("\n", 1)[-1]) + 1
    return line, column + len(segment)


def scan(text: str) -> ScanResult:
    tokens: list[Token] = []
    comments: list[Comment] = []
    masked = list(text)
    i = 0
    line = 1
    column = 1
    length = len(text)

    while i < length:
        char = text[i]

        if char in " \t\r\n":
            line, column = _advance(text, i, i + 1, line, column)
            i += 1
            continue

        if text.startswith("//", i):
            end = text.find("\n", i)
            if end < 0:
                end = length
            comments.append(Comment(text[i:end], line, column, i, False))
            for pos in range(i, end):
                if masked[pos] != "\n":
                    masked[pos] = " "
            line, column = _advance(text, i, end, line, column)
            i = end
            continue

        if text.startswith("/*", i):
            end = text.find("*/", i + 2)
            end = length if end < 0 else end + 2
            comments.append(Comment(text[i:end], line, column, i, True))
            for pos in range(i, end):
                if masked[pos] != "\n":
                    masked[pos] = " "
            line, column = _advance(text, i, end, line, column)
            i = end
            continue

        # A Verilog attribute is not a comment, but is useful as a single item.
        if text.startswith("(*", i):
            end = text.find("*)", i + 2)
            if end < 0:
                end = length
            else:
                end += 2
            tokens.append(Token("attribute", text[i:end], line, column, i))
            line, column = _advance(text, i, end, line, column)
            i = end
            continue

        if char == '"':
            end = i + 1
            escaped = False
            while end < length:
                current = text[end]
                if current == '"' and not escaped:
                    end += 1
                    break
                escaped = current == "\\" and not escaped
                if current != "\\":
                    escaped = False
                end += 1
            tokens.append(Token("string", text[i:end], line, column, i))
            for pos in range(i, end):
                if masked[pos] != "\n":
                    masked[pos] = " "
            line, column = _advance(text, i, end, line, column)
            i = end
            continue

        if char == "\\":
            end = i + 1
            while end < length and not text[end].isspace():
                end += 1
            tokens.append(Token("identifier", text[i:end], line, column, i))
            line, column = _advance(text, i, end, line, column)
            i = end
            continue

        if char == "`":
            match = re.match(r"`[A-Za-z_][A-Za-z0-9_]*", text[i:])
            value = match.group(0) if match else "`"
            end = i + len(value)
            tokens.append(Token("preproc", value, line, column, i))
            line, column = _advance(text, i, end, line, column)
            i = end
            continue

        match = NUMBER_RE.match(text, i)
        if match:
            value = match.group(0)
            tokens.append(Token("number", value, line, column, i))
            line, column = _advance(text, i, match.end(), line, column)
            i = match.end()
            continue

        match = IDENT_RE.match(text, i)
        if match:
            value = match.group(0)
            tokens.append(Token("identifier", value, line, column, i))
            line, column = _advance(text, i, match.end(), line, column)
            i = match.end()
            continue

        operator = next(
            (candidate for candidate in MULTI_OPERATORS if text.startswith(candidate, i)),
            None,
        )
        if operator:
            tokens.append(Token("operator", operator, line, column, i))
            line, column = _advance(text, i, i + len(operator), line, column)
            i += len(operator)
            continue

        tokens.append(Token("punctuation", char, line, column, i))
        line, column = _advance(text, i, i + 1, line, column)
        i += 1

    return ScanResult(text=text, masked="".join(masked), tokens=tokens, comments=comments)
