#!/usr/bin/env python3
"""Compile and execute real Squirrel 3.x with mocked L4D2 entity APIs."""
from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
sq = sys.argv[1] if len(sys.argv) > 1 else "squirrel"
scripts = root / "source/workshop/CnC_Super_Weapon/scripts/vscripts"
bytecode = root / "tests/check.cnut"
for script in sorted(scripts.glob("*.nut")):
    result = subprocess.run([sq, "-c", "-o", str(bytecode), str(script)], capture_output=True, text=True)
    if result.returncode or "ERROR" in result.stdout + result.stderr:
        raise SystemExit(result.stdout + result.stderr)
bytecode.unlink(missing_ok=True)
print(f"PASS syntax: {len(list(scripts.glob('*.nut')))} Squirrel scripts")
result = subprocess.run([sq, str(root / "tests/test_cnc_native.nut"), str(scripts)], capture_output=True, text=True)
output = result.stdout + result.stderr
print(output, end="")
# The Squirrel CLI can exit with zero after a runtime error. Require completion.
if result.returncode or "RESULT: 44 behavioral cases passed." not in output or any(word in output for word in ["FAIL ", "ENGINE ERROR", "AN ERROR"]):
    raise SystemExit(1)
