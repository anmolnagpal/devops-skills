#!/usr/bin/env python3
"""Build the edition of the plugin for Anthropic's plugin directory.

Accounts that are not Verified there cannot ship hooks, scripts, `paths`,
command permissions or more than 500 KiB of text. This writes a copy that
fits: the review skills as Markdown only. The result is pushed to the
`claude-directory` branch, which the directory follows. Never edit it by hand.

Usage: python3 scripts/build-directory-edition.py OUTPUT_DIR
"""
import json
import re
import shutil
import sys
from pathlib import Path

import yaml

REPO = Path(__file__).resolve().parent.parent
URL = "https://github.com/anmolnagpal/devops-skills"
LIMIT = 500 * 1024
TOOLS = {"Read", "Grep", "Glob", "LS"}
SKILLS = """adr ansible app-security-scan deploy-readiness docker github-actions gitlab-ci gitops
incident-response kubernetes observability owasp security-logging terraform terraform-plan-review
vulnerability-management""".split()

# (file, pattern, replacement). Each must match, so a reworded source fails the build.
EDITS = [
    ("docker/SKILL.md", r"## Diagnostic Scripts\n.*?\n---\n\n", ""),
    ("docker/SKILL.md", r" Run `\$\{CLAUDE_SKILL_DIR\}/scripts/image-audit\.sh`", ""),
    ("docker/SKILL.md", r"\| (?:Validating compose file|Auditing image size) \|[^\n]*\n", ""),
]


def convert(name, text, dropped):
    for file, pattern, new in EDITS:
        if file == name:
            text, count = re.subn(pattern, new, text, flags=re.S)
            if not count:
                sys.exit(f"{name}: nothing matches {pattern!r}, update EDITS")
    skill = name.split("/")[0]
    text = text.replace("](./evals/)", f"]({URL}/tree/main/skills/{skill}/evals)")
    text = re.sub(rf"`/devops-skills:({'|'.join(dropped)})( [a-z]+)?`", r"`\1\2` (full plugin only)", text)
    if name.endswith("/SKILL.md"):
        _, front, body = text.split("---\n", 2)
        front = yaml.safe_load(front)
        tools = [t for t in front["allowed-tools"] if t in TOOLS]
        description = re.sub(rf"/devops-skills:({'|'.join(dropped)})\b", r"\1", front["description"])
        lines = [f"name: {front['name']}", f"description: {json.dumps(description, ensure_ascii=False)}",
                 f"allowed-tools: {', '.join(tools)}", "metadata:",
                 f"  version: {json.dumps(str(front['metadata']['version']))}"]
        text = "---\n" + "\n".join(lines) + "\n---\n" + body
    if "CLAUDE_SKILL_DIR" in text:
        sys.exit(f"{name}: still refers to a bundled script")
    return text


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    out = Path(sys.argv[1])
    if out.exists() and any(out.iterdir()):
        sys.exit(f"{out} is not empty")
    everything = sorted(p.parent.name for p in (REPO / "skills").glob("*/SKILL.md"))
    dropped = [s for s in everything if s not in SKILLS]
    # longest first, so `terraform-module` is not cut short by a shorter name
    dropped.sort(key=len, reverse=True)
    for skill in SKILLS:
        for source in sorted((REPO / "skills" / skill).rglob("*.md")):
            name = source.relative_to(REPO / "skills").as_posix()
            if "/evals/" in name:
                continue
            target = out / "skills" / name
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(convert(name, source.read_text(encoding="utf-8"), dropped), encoding="utf-8")

    manifest = json.loads((REPO / ".claude-plugin/plugin.json").read_text())
    manifest["displayName"] = "DevOps Skills"
    manifest["description"] = (
        "Review Terraform, Kubernetes, Docker, CI/CD, GitOps and application security. "
        "Findings carry stable rule IDs and are split into blocking and advisory.")
    manifest["author"] = {"name": manifest["author"]["name"], "url": "https://github.com/anmolnagpal"}
    manifest["keywords"] = [k for k in manifest["keywords"] if k != "finops"]
    (out / ".claude-plugin").mkdir()
    (out / ".claude-plugin/plugin.json").write_text(json.dumps(manifest, indent=2) + "\n")
    shutil.copy(REPO / "LICENSE", out / "LICENSE")
    icon = REPO / ".claude-plugin/icon.png"
    if icon.exists():
        shutil.copy(icon, out / ".claude-plugin/icon.png")

    rows = []
    for skill in SKILLS:
        text = (out / "skills" / skill / "SKILL.md").read_text(encoding="utf-8")
        description = yaml.safe_load(text.split("---\n")[1])["description"]
        rows.append(f"| `{skill}` | {re.split(r'(?<=[.])\s|: | Use when', description)[0].rstrip('.')} |")
    (out / "README.md").write_text(f"""# DevOps Skills

{len(SKILLS)} skills that review infrastructure code and pipelines in Claude. Each review skill reports findings with a stable rule ID, the exact file and line, and a fix. Findings are split into blocking (fix before merging or deploying) and advisory, so the same problem is reported the same way every time.

## Try it

- "Review this Terraform plan before I apply it."
- "Check these Kubernetes manifests for security problems."
- "Review my GitHub Actions workflows."

## Skills

| Skill | What it covers |
|---|---|
{chr(10).join(rows)}

## What it runs, sends and stores

This edition is Markdown instructions only. It has no hooks, scripts or MCP servers, collects no data, and contacts no service of its own. The skills pre-approve reading files and nothing else. Some suggest a scanner or a read-only cloud command, and Claude asks you before it runs one.

## Full plugin

The [full version]({URL}) adds {len(dropped)} more skills ({', '.join(sorted(dropped))}), a safety hook that blocks destructive commands, automatic activation by file type, and Cursor and Codex support. Report issues there.

MIT licensed.
""", encoding="utf-8")

    size = sum(p.stat().st_size for p in out.rglob("*") if p.is_file() and p.suffix != ".png")
    if size > LIMIT:
        sys.exit(f"{size // 1024} KiB of text, the directory allows {LIMIT // 1024}")
    print(f"{len(SKILLS)} skills, {size // 1024} of {LIMIT // 1024} KiB")


if __name__ == "__main__":
    main()
