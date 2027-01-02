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
# Suites left out of a normal run, by folder under tests/, with their minimum timeout in seconds.
# journey: full playthroughs, about 8 minutes each; only with --journey, when Allan asks for them.
ON_DEMAND = {"journey": 1500, "nightly": 1500, "visual": 1500, "web": 360}


def run_logged(command, log_path, timeout, env):
    with log_path.open("w", encoding="utf-8") as log:
        try:
            return subprocess.run(command, cwd=ROOT, env=env, stdout=log,
                                  stderr=subprocess.STDOUT, timeout=timeout,
                                  check=False).returncode
        except subprocess.TimeoutExpired:
            log.write("\nQA runner: timeout\n")
            return 124


def group_of(scene):
    return scene.relative_to(ROOT / "tests").parts[0]


def run_suite(scene, attempt, command, run_dir, timeout, user_args):
    suite_dir = run_dir / scene.parent.name / (f"{scene.stem}-{attempt}" if attempt else scene.stem)
    suite_dir.mkdir(parents=True)
    env = os.environ.copy()
    # Linux/macOS: custom Godot user:// directory lives under the XDG data root.
    # Windows: override APPDATA and LOCALAPPDATA instead.
    user_root = suite_dir / "userdata"
    for variable in ("XDG_DATA_HOME", "APPDATA", "LOCALAPPDATA"):
        env[variable] = str(user_root)
    log = suite_dir / "suite.log"
    code = run_logged([*command, "--path", str(ROOT), str(scene.relative_to(ROOT)),
                       "--", f"--qa-user-root={user_root}", *user_args], log,
                      timeout, env)
    output = log.read_text(encoding="utf-8", errors="replace")
    passed = (code == 0 and "Resultado: TODO PASA" in output
              and not re.search(r"^\s*FALLA |SCRIPT ERROR:|Parse Error:", output, re.M))
    checks = len(re.findall(r"^  ok   ", output, re.M))
    known = re.findall(r"^  CONOCIDO (.+)$", output, re.M)
    failures = re.findall(r"^\s*FALLA .+$|^SCRIPT ERROR:.+$", output, re.M)
    return scene.relative_to(ROOT), passed, checks, code, known, failures


def main():
    # Test messages are in Spanish; a Windows console may use another encoding.
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.getenv("GODOT", "godot"))
    parser.add_argument("--workers", type=int, choices=range(1, 4), default=3)
    parser.add_argument("--timeout", type=int, default=360, help="seconds per suite")
    parser.add_argument("--visual", action="store_true", help="window + PNGs, sequential")
    parser.add_argument("--suite", action="append", default=[], help="scene stem(s), default all but journeys")
    parser.add_argument("--journey", action="store_true",
                        help="run only the full playthroughs; only when explicitly requested")
    parser.add_argument("--group", choices=[name for name in ON_DEMAND if name != "journey"],
                        help="run only an on-demand folder of tests/ (see tests/README.md)")
    parser.add_argument("--repeat", type=int, default=1, help="run each suite this many times")
    parser.add_argument("--seed", type=int, help="seed for the random suites")
    parser.add_argument("--results-dir", type=Path, default=ROOT / "build" / "qa")
    args = parser.parse_args()
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    if args.repeat <= 0:
        parser.error("--repeat must be positive")
    if args.journey and args.group:
        parser.error("Use --journey or --group, not both")
    executable = shutil.which(args.godot)
    if executable is None:
        parser.error(f"Godot executable not found: {args.godot}")
    scenes = sorted((ROOT / "tests").rglob("*_test.tscn"))
    group = "journey" if args.journey else args.group
    for scene in scenes:
        if scene.stem in args.suite and group_of(scene) in ON_DEMAND and group_of(scene) != group:
            option = "--journey, when explicitly requested" if group_of(scene) == "journey" else f"--group {group_of(scene)}"
            parser.error(f"{scene.stem} only runs with {option}")
    if group:
        scenes = [scene for scene in scenes if group_of(scene) == group]
        args.timeout = max(args.timeout, ON_DEMAND[group])
    else:
        scenes = [scene for scene in scenes if group_of(scene) not in ON_DEMAND]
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
    user_args = [f"--qa-seed={args.seed}"] if args.seed is not None else []
    attempts = range(1, args.repeat + 1) if args.repeat > 1 else [0]
    results = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=1 if args.visual else args.workers) as pool:
        pending = [pool.submit(run_suite, scene, attempt, command, run_dir, args.timeout, user_args)
                   for attempt in attempts for scene in scenes]
        for future in concurrent.futures.as_completed(pending):
            scene, passed, checks, code, _, failures = future.result()
            results.append(future.result())
            print(f"{'PASS' if passed else 'FAIL'} {scene}: {checks} checks, exit {code}", flush=True)
            if not passed:
                print("\n".join(failures[:10]), flush=True)
    if args.repeat > 1:
        for scene in scenes:
            runs = [result for result in results if result[0] == scene.relative_to(ROOT)]
            print(f"Stability {scene.stem}: {sum(run[1] for run in runs)}/{len(runs)}", flush=True)
    for known in sorted({item for result in results for item in result[4]}):
        print(f"KNOWN {known}", flush=True)
    ok = sum(result[1] for result in results)
    checks = sum(result[2] for result in results)
    print(f"Summary: {ok}/{len(results)} suites passed, {checks} successful checks.", flush=True)
    return 0 if ok == len(results) else 1


if __name__ == "__main__":
    sys.exit(main())
