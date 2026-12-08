#!/usr/bin/env bash
# Generate per-tool adapter artifacts from canonical skills/<name>/SKILL.md sources.
#
#   skills/<name>/SKILL.md  →
#     .cursor/rules/<name>.mdc     (Cursor)
#     AGENTS.md                    (Codex — single concatenated file)
#
# Re-run after editing any skill. Outputs are committed and consumed by
# install-cursor.sh / install-codex.sh.

set -euo pipefail

CHECK=0
[ "${1:-}" = "--check" ] && CHECK=1

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC_DIR="$REPO/skills"
CURSOR_DIR="$REPO/.cursor/rules"
mkdir -p "$CURSOR_DIR"

echo "generate: cursor + codex artifacts from $SRC_DIR"

export REPO
python3 - <<'PY'
import os, re, sys, glob, yaml, pathlib

REPO   = os.environ.get("REPO") or pathlib.Path(__file__).resolve().parent.parent.as_posix()
SRC    = f"{REPO}/skills"
CURSOR = f"{REPO}/.cursor/rules"
AGENTS = f"{REPO}/AGENTS.md"

def parse(path):
    text = open(path).read()
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not m:
        return None, text
    fm = yaml.safe_load(m.group(1)) or {}
    body = m.group(2).lstrip()
    return fm, body

def cursor_mdc(name, fm, body):
    desc  = (fm.get("description") or "").strip().strip('"')
    paths = fm.get("paths") or []
    globs = ", ".join(paths) if paths else ""
    always = "false" if paths else "true"
    head = ["---", f"description: {desc}"]
    if globs:
        head.append(f"globs: {globs}")
    head += [f"alwaysApply: {always}", "---", ""]
    return "\n".join(head) + body

def agents_section(name, fm, body):
    desc  = (fm.get("description") or "").strip().strip('"')
    paths = fm.get("paths") or []
    glob_line = f"  - **Auto-load for**: `{'`, `'.join(paths)}`\n" if paths else ""
    return (
        f"## /{name}\n\n"
        f"  - **Use when**: {desc}\n"
        f"{glob_line}\n"
        f"{body}\n"
    )

agents_parts = [
    "# AGENTS.md\n",
    "Generated from skills/<name>/SKILL.md by scripts/generate.sh. Edit sources, not this file.\n",
    "Codex (and other AGENTS-aware tools) read this file for skill guidance.\n",
]

count = 0
for path in sorted(glob.glob(f"{SRC}/*/SKILL.md")):
    name = os.path.basename(os.path.dirname(path))
    fm, body = parse(path)
    if fm is None:
        print(f"  skip: {name} (no frontmatter)")
        continue
    mdc = f"{CURSOR}/{name}.mdc"
    open(mdc, "w").write(cursor_mdc(name, fm, body))
    print(f"  cursor: {mdc}")
    agents_parts.append(agents_section(name, fm, body))
    count += 1

open(AGENTS, "w").write("\n".join(agents_parts))
print(f"  codex:  {AGENTS}")
print(f"  total:  {count} skill(s)")
PY

# Drop Cursor rules whose skill no longer exists (renamed or removed), so an
# install does not load a stale copy next to the new one.
for rule in "$CURSOR_DIR"/*.mdc; do
  [ -e "$rule" ] || continue
  name="$(basename "$rule" .mdc)"
  [ -f "$SRC_DIR/$name/SKILL.md" ] || rm -f "$rule"
done

# Shared references. A skill must work when installed on its own (the Skills CLI
# copies only the skill folder), so a doc several skills point at is copied into
# each one's references/ instead of linked with ../../. One source, many copies.
for skill in "$SRC_DIR"/*/; do
  if grep -q 'references/review-report.md' "$skill/SKILL.md" 2>/dev/null; then
    mkdir -p "$skill/references"
    cp "$REPO/_docs/REVIEW-REPORT.md" "$skill/references/review-report.md"
  fi
done

# Machine-readable catalog (index.json) + framework coverage doc (FRAMEWORKS.md).
if [ "$CHECK" -eq 1 ]; then
  python3 "$REPO/scripts/generate-index.py" --check
else
  python3 "$REPO/scripts/generate-index.py"
fi

if [ "$CHECK" -eq 1 ]; then
  # Fail if committed adapters are stale relative to skills/*.md sources.
  if ! git -C "$REPO" diff --quiet -- .cursor/rules AGENTS.md index.json FRAMEWORKS.md llms.txt skills/*/references/review-report.md; then
    echo "ERROR: generated artifacts are out of date. Run scripts/generate.sh and commit:" >&2
    git -C "$REPO" --no-pager diff --stat -- .cursor/rules AGENTS.md index.json FRAMEWORKS.md llms.txt skills/*/references/review-report.md >&2
    exit 1
  fi
  if [ -n "$(git -C "$REPO" ls-files --others --exclude-standard -- 'skills/*/references/review-report.md')" ]; then
    echo "ERROR: new shared reference copies are not committed. Run scripts/generate.sh and commit." >&2
    exit 1
  fi
  echo "check: adapters + index up to date."
fi

echo "done."
