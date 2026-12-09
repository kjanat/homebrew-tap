import json
import os
import subprocess
from pathlib import Path

MACOS_RUNNERS = ("macos-26", "macos-26-intel")
RELEASES = json.loads((Path(__file__).resolve().parents[1] / "cask-releases.json").read_text())["releases"]
RELEASE_CHECKS = {release["name"] for release in RELEASES}
SHARED_FILES = {
    ".github/cask-releases.json",
    ".github/scripts/check-cask-install.sh",
    ".github/scripts/plan-cask-checks.py",
    ".github/workflows/casks.yml",
}


def changed_paths(event_name, event):
    if event_name == "pull_request":
        pr = event["pull_request"]
        revision_range = pr["base"]["sha"] + "..." + pr["head"]["sha"]
    elif event_name == "push" and event["before"].strip("0"):
        revision_range = event["before"] + ".." + event["after"]
    else:
        return None

    result = subprocess.run(
        ["git", "diff", "--name-only", "--no-renames", "-z", revision_range],
        stdout=subprocess.PIPE,
        check=False,
    )
    if result.returncode:
        print("Could not compare revisions. Checking all casks.")
        return None
    return set(os.fsdecode(result.stdout).split("\0"))


def make_plan(casks, paths):
    if paths is None or paths & SHARED_FILES:
        selected = casks
        integrity = casks & (RELEASE_CHECKS | {"shellcheck"})
    else:
        selected = {cask for cask in casks if f"Casks/{cask}.rb" in paths}
        if "shellcheck" in casks and any(path.startswith("completions/shellcheck/") for path in paths):
            selected.add("shellcheck")
        selected |= {
            release["name"]
            for release in RELEASES
            if release["name"] in casks and any(file["local"] in paths for file in release.get("vendored", []))
        }
        integrity = selected & (RELEASE_CHECKS | {"shellcheck"})
        if ".github/scripts/check-shellcheck.ts" in paths:
            integrity |= casks & {"shellcheck"}
        if ".github/scripts/check-release-casks.ts" in paths:
            integrity |= casks & RELEASE_CHECKS

    install = [
        {"cask": cask, "runner": runner}
        for cask in sorted(selected)
        for runner in MACOS_RUNNERS
    ]
    if "rshellcheck" in selected:
        install.append({"cask": "rshellcheck", "runner": "ubuntu-26.04"})

    return {
        "install": {"include": install},
        "integrity": {"include": [{"cask": cask} for cask in sorted(integrity)]},
    }


if __name__ == "__main__":
    event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    event_name = os.environ["GITHUB_EVENT_NAME"]
    paths = changed_paths(event_name, event)
    casks = {path.stem for path in Path("Casks").glob("*.rb")}
    if event_name == "workflow_dispatch":
        cask = event.get("inputs", {}).get("cask", "all")
        if cask != "all":
            if cask not in casks:
                raise SystemExit(f"Unknown cask: {cask}")
            paths = {f"Casks/{cask}.rb"}
    plan = make_plan(casks, paths)
    with Path(os.environ["GITHUB_OUTPUT"]).open("a") as output:
        for name, matrix in plan.items():
            print(f"{name}={json.dumps(matrix, separators=(',', ':'))}", file=output)
    print(json.dumps(plan, indent=2))
