"""Conservative Verilog common-subset checker."""

from .analyzer import AnalysisResult, Finding, analyze_files

__all__ = ["AnalysisResult", "Finding", "analyze_files"]
