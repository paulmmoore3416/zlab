#!/usr/bin/env python3
"""Static checks that catch the mistakes MVS reports confusingly:
JCL past column 71, missing JOB card, COBOL past column 72 or code in the
sequence area, tabs, and lab jobs missing from tests/expected.txt."""
import glob, os, sys
os.chdir(os.path.join(os.path.dirname(__file__), ".."))
errors = []
for path in sorted(glob.glob("labs/**/*.jcl", recursive=True) + glob.glob("scenarios/*.jcl")):
    lines = open(path, encoding="utf-8").read().splitlines()
    if not (lines and lines[0].startswith("//") and " JOB " in lines[0]):
        errors.append(f"{path}:1: first statement must be a JOB card")
    for n, line in enumerate(lines, 1):
        if "\t" in line:
            errors.append(f"{path}:{n}: tab character (JCL is column-based)")
        if line.startswith("//") and len(line.rstrip()) > 71:
            errors.append(f"{path}:{n}: JCL past column 71 ({len(line.rstrip())})")
for path in sorted(glob.glob("labs/**/*.cbl", recursive=True)):
    for n, line in enumerate(open(path, encoding="utf-8").read().splitlines(), 1):
        if len(line) > 72:
            errors.append(f"{path}:{n}: COBOL past column 72")
        if line[:6].strip():
            errors.append(f"{path}:{n}: text in sequence area (cols 1-6)")
listed = open("tests/expected.txt").read()
for path in sorted(glob.glob("labs/**/*.jcl", recursive=True)):
    if path not in listed:
        errors.append(f"{path}: not exercised by tests/expected.txt")
print("\n".join(errors) or "lint: all JCL and COBOL sources OK")
sys.exit(1 if errors else 0)
