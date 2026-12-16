#!/usr/bin/env bash
#
# sync-master-subagents.sh — keep master.json's subagent lists in step with the
# agent files that actually exist.
#
# master.json names its subagents in three places: toolsSettings.subagent
# availableAgents, toolsSettings.subagent trustedAgents, and the subagent
# allow rule under permissions.rules. It also states the count in welcomeMessage.
# A name listed there with no agents/<name>.json behind it is dead guidance, so
# these lists must only name agents that are really present.
#
# Subagent = every agents/*.json except master, signals (standalone), kirocrew*
# (separate product).
#
# Modes:
#   (default)   agents present on disk. Use for a working copy, including
#               local-only agents that are gitignored.
#   --tracked   agents tracked in git. Run this BEFORE committing or pushing
#               master.json so local-only agents do not leak into the repo.
#               Run the default mode afterwards to restore them locally.
#   --check     change nothing; exit 1 if master.json is out of step with disk.
#   --verify    change nothing; exit 1 if master.json names a subagent that has
#               no agents/<name>.json, or whose file is gitignored (local-only).
#               validate.sh uses this as a pre-push gate.
#
set -euo pipefail

MODE="disk"
for arg in "$@"; do
  case "$arg" in
    --tracked) MODE="tracked" ;;
    --check) MODE="check" ;;
    --verify) MODE="verify" ;;
    -h | --help)
      sed -n '2,30p' "$0"
      exit 0
      ;;
    *)
      echo "unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

KIRO="${KIRO_DIR:-$HOME/.kiro}"
export KIRO MODE

python3 - <<'PY'
import json, os, re, subprocess, sys

kiro, mode = os.environ["KIRO"], os.environ["MODE"]
path = os.path.join(kiro, "agents", "master.json")
EXCLUDE = {"master", "signals"}


def eligible(name):
    return name not in EXCLUDE and not name.startswith("kirocrew")


if mode == "verify":
    with open(path) as fh:
        listed = json.load(fh).get("toolsSettings", {}).get("subagent", {}).get("availableAgents", [])
    bad = []
    for n in listed:
        f = os.path.join("agents", n + ".json")
        if not os.path.isfile(os.path.join(kiro, f)):
            bad.append(f"{n}: no {f}")
        elif subprocess.run(["git", "-C", kiro, "check-ignore", "-q", f]).returncode == 0:
            bad.append(f"{n}: {f} is gitignored (local-only)")
    if bad:
        print("master.json names subagents that are not in the repo:")
        for b in bad:
            print("   " + b)
        print("Run hooks-bin/sync-master-subagents.sh --tracked before committing.")
        sys.exit(1)
    print(f"master.json subagent lists all resolve to tracked agents ({len(listed)})")
    sys.exit(0)

if mode == "tracked":
    out = subprocess.run(
        ["git", "-C", kiro, "ls-files", "agents/*.json"],
        capture_output=True, text=True, check=True,
    ).stdout.split()
    names = {os.path.basename(p)[:-5] for p in out}
else:
    names = {
        f[:-5] for f in os.listdir(os.path.join(kiro, "agents")) if f.endswith(".json")
    }
names = sorted(n for n in names if eligible(n))

with open(path) as fh:
    raw = fh.read()
d = json.loads(raw)

sub = d.setdefault("toolsSettings", {}).setdefault("subagent", {})
sub["availableAgents"] = names
sub["trustedAgents"] = names
for rule in d.get("permissions", {}).get("rules", []):
    if rule.get("capability") == "subagent":
        rule["match"] = names
if "welcomeMessage" in d:
    d["welcomeMessage"] = re.sub(r"\(\d+ available\)", f"({len(names)} available)", d["welcomeMessage"])

# Keep the file's existing escaping style so the diff stays minimal.
ascii_style = "\\u" in raw
new = json.dumps(d, indent=2, ensure_ascii=ascii_style) + "\n"
if new == raw:
    print(f"master.json already lists {len(names)} subagents ({mode})")
    sys.exit(0)
if mode == "check":
    print("master.json subagent lists are out of step with the agent files; run hooks-bin/sync-master-subagents.sh")
    sys.exit(1)
with open(path, "w") as fh:
    fh.write(new)
print(f"master.json now lists {len(names)} subagents ({mode})")
PY
