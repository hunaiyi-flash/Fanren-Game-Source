"""Test the imported project with Godot 4.8. Treat script errors as failures even on exit 0."""
from pathlib import Path
import argparse
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"),
                        help="Godot executable (use the console build on Windows)")
    parser.add_argument("tests", nargs="*", help="Test stems, e.g. link lotus. Default: all")
    args = parser.parse_args()
    engine = shutil.which(args.godot)
    if not engine:
        parser.error("Set --godot to your Godot 4.8 executable or put godot on PATH")
    available = {p.stem: p for p in sorted((ROOT / "tests").glob("*.gd"))}
    selected = args.tests or list(available)
    for name in selected:
        if name not in available:
            parser.error("Unknown test: " + name)
    subprocess.run([sys.executable, str(ROOT / "tools/build_assets.py"), "--check"], check=True)
    failed = []
    with tempfile.TemporaryDirectory() as temp:
        for name in selected:
            log = Path(temp) / (name + ".log")
            command = [engine, "--headless", "--log-file", str(log), "--script", "res://tests/" + name + ".gd"]
            try:
                result = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE,
                                        stderr=subprocess.STDOUT, timeout=150)
                output = result.stdout.decode("utf-8", errors="replace")
                recorded = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
                if result.returncode or "ERROR:" in (output + recorded):
                    failed.append(name)
                    print(output or recorded, flush=True)
                    print("FAIL", name, result.returncode, flush=True)
                else:
                    print("PASS", name, flush=True)
            except subprocess.TimeoutExpired:
                failed.append(name)
                print("TIMEOUT", name, flush=True)
    print(f"{len(selected)-len(failed)}/{len(selected)} passed", *failed)
    return int(bool(failed))

if __name__ == "__main__":
    sys.exit(main())
