#!/usr/bin/env python3
"""Run Godot scene tests in independent user-data directories."""
import argparse
import concurrent.futures
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
# Full playthroughs, about 8 minutes each. They only run with --journey, when Allan asks for them.
JOURNEY_DIR = ROOT / "tests" / "journey"
JOURNEY_TIMEOUT = 1500


def run_logged(command, log_path, timeout, env):
    with log_path.open("w", encoding="utf-8") as log:
        try:
            return subprocess.run(command, cwd=ROOT, env=env, stdout=log,
                                  stderr=subprocess.STDOUT, timeout=timeout,
                                  check=False).returncode
        except subprocess.TimeoutExpired:
            log.write("\nQA runner: timeout\n")
            return 124


def run_suite(scene, command, run_dir, timeout):
    suite_dir = run_dir / scene.parent.name / scene.stem
    suite_dir.mkdir(parents=True)
    env = os.environ.copy()
    # Linux/macOS: custom Godot user:// directory lives under the XDG data root.
    # Windows: override APPDATA and LOCALAPPDATA instead.
    user_root = suite_dir / "userdata"
    for variable in ("XDG_DATA_HOME", "APPDATA", "LOCALAPPDATA"):
        env[variable] = str(user_root)
    log = suite_dir / "suite.log"
    code = run_logged([*command, "--path", str(ROOT), str(scene.relative_to(ROOT)),
                       "--", f"--qa-user-root={user_root}"], log,
                      timeout, env)
    output = log.read_text(encoding="utf-8", errors="replace")
    passed = (code == 0 and "Resultado: TODO PASA" in output
              and not re.search(r"^\s*FALLA |SCRIPT ERROR:|Parse Error:", output, re.M))
    checks = len(re.findall(r"^  ok   ", output, re.M))
    return scene.relative_to(ROOT), passed, checks, code


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.getenv("GODOT", "godot"))
    parser.add_argument("--workers", type=int, choices=range(1, 4), default=3)
    parser.add_argument("--timeout", type=int, default=360, help="seconds per suite")
    parser.add_argument("--visual", action="store_true", help="window + PNGs, sequential")
    parser.add_argument("--suite", action="append", default=[], help="scene stem(s), default all but journeys")
    parser.add_argument("--journey", action="store_true",
                        help="run only the full playthroughs; only when explicitly requested")
    parser.add_argument("--results-dir", type=Path, default=ROOT / "build" / "qa")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    executable = shutil.which(args.godot)
    if executable is None:
        parser.error(f"Godot executable not found: {args.godot}")
    scenes = sorted((ROOT / "tests").rglob("*_test.tscn"))
    journeys = [scene for scene in scenes if JOURNEY_DIR in scene.parents]
    if args.journey:
        scenes = journeys
        args.timeout = max(args.timeout, JOURNEY_TIMEOUT)
    elif set(args.suite) & {scene.stem for scene in journeys}:
        parser.error("Full playthroughs only run with --journey, when explicitly requested")
    else:
        scenes = [scene for scene in scenes if scene not in journeys]
    unknown = set(args.suite) - {scene.stem for scene in scenes}
    if unknown:
        parser.error(f"Unknown suites: {', '.join(sorted(unknown))}")
    if args.suite:
        scenes = [scene for scene in scenes if scene.stem in args.suite]
    if not scenes:
        parser.error("No test scenes found")
    args.results_dir.mkdir(parents=True, exist_ok=True)
    run_dir = Path(tempfile.mkdtemp(prefix="run-", dir=args.results_dir.resolve()))
    print(f"Results: {run_dir}", flush=True)
    # On a clean checkout Godot may load the theme before its assets have been
    # imported. Finish that import and verify with a second editor invocation
    # if it reported errors; never race importers or ignore persistent errors.
    env = os.environ.copy()
    env["XDG_DATA_HOME"] = str(run_dir / "import-userdata")
    import_command = [executable, "--headless", "--editor", "--path", str(ROOT), "--import"]
    import_log = run_dir / "import.log"
    error_pattern = r"SCRIPT ERROR:|Parse Error:|^ERROR:"
    code = run_logged(import_command, import_log, args.timeout, env)
    output = import_log.read_text(encoding="utf-8", errors="replace")
    if code == 0 and re.search(error_pattern, output, re.M):
        import_log.rename(run_dir / "import-initial.log")
        print("Initial import reported errors; verifying after assets are imported.", flush=True)
        code = run_logged(import_command, import_log, args.timeout, env)
        output = import_log.read_text(encoding="utf-8", errors="replace")
    if code or re.search(error_pattern, output, re.M):
        print(f"Import failed ({code}): {import_log}", file=sys.stderr)
        print("\n".join(output.splitlines()[-80:]), file=sys.stderr)
        return 1
    command = [executable, "--audio-driver", "Dummy"] if args.visual else [executable, "--headless"]
    results = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=1 if args.visual else args.workers) as pool:
        pending = [pool.submit(run_suite, scene, command, run_dir, args.timeout) for scene in scenes]
        for future in concurrent.futures.as_completed(pending):
            scene, passed, checks, code = future.result()
            results.append((scene, passed, checks, code))
            print(f"{'PASS' if passed else 'FAIL'} {scene}: {checks} checks, exit {code}", flush=True)
    ok = sum(result[1] for result in results)
    checks = sum(result[2] for result in results)
    print(f"Summary: {ok}/{len(results)} suites passed, {checks} successful checks.", flush=True)
    return 0 if ok == len(results) else 1


if __name__ == "__main__":
    sys.exit(main())
