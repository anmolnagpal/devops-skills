#!/usr/bin/env bash
# Claude Code adapter: links skills, registers marketplaces, installs plugins, sets up MCP.
set -euo pipefail

NO_MCP=0
NO_PLUGINS=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-mcp)     NO_MCP=1 ;;
    --no-plugins) NO_PLUGINS=1 ;;
    *) echo "install-claude.sh: unknown flag $1" >&2; exit 1 ;;
  esac
  shift
done

REPO="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$HOME/.claude/skills"
AGENTS_DIR="$HOME/.claude/agents"
MARKETPLACES_FILE="$REPO/config/marketplaces.txt"
PLUGINS_FILE="$REPO/config/plugins.txt"
KNOWN_MARKETPLACES="$HOME/.claude/plugins/known_marketplaces.json"
INSTALLED_PLUGINS="$HOME/.claude/plugins/installed_plugins.json"

echo "[claude]"

# ── Hooks ───────────────────────────────────────────────────────────────────
# Hooks now ship inside the devops-skills plugin (hooks/hooks.json, resolved via
# ${CLAUDE_PLUGIN_ROOT}). Migrate older installs: drop the standalone symlink
# dir and any settings.json hook entries that pointed at it, so hooks don't
# double-fire alongside the plugin's.
LEGACY_HOOKS_DIR="$HOME/.claude/hooks/devops-skills"
if [ -d "$LEGACY_HOOKS_DIR" ]; then
  rm -rf "$LEGACY_HOOKS_DIR"
  echo "  hooks: removed legacy symlink dir (now provided by the plugin)"
fi

# ── Global settings.json ──────────────────────────────────────────────────────
SETTINGS_FILE="$HOME/.claude/settings.json"
TEMPLATE_SETTINGS="$REPO/templates/settings.json"
mkdir -p "$HOME/.claude"
if [ -f "$TEMPLATE_SETTINGS" ]; then
  if [ ! -f "$SETTINGS_FILE" ]; then
    cp "$TEMPLATE_SETTINGS" "$SETTINGS_FILE"
    echo "  settings: seeded $SETTINGS_FILE from template"
  else
    python3 - "$SETTINGS_FILE" "$TEMPLATE_SETTINGS" <<'PY'
import json, sys
target, template = sys.argv[1], sys.argv[2]
with open(target) as f: cur = json.load(f)
with open(template) as f: tpl = json.load(f)
changed = False

# Merge enabledPlugins + extraKnownMarketplaces (additive, don't overwrite user values).
for top_key in ("enabledPlugins", "extraKnownMarketplaces"):
    tpl_block = tpl.get(top_key) or {}
    if not tpl_block: continue
    cur_block = cur.setdefault(top_key, {})
    for k, v in tpl_block.items():
        if k not in cur_block:
            cur_block[k] = v
            changed = True

# Merge permission allow/deny (additive, dedup).
perms = cur.setdefault("permissions", {})
tpl_perms = tpl.get("permissions", {})
for key in ("allow", "deny"):
    existing = perms.setdefault(key, [])
    seen = set(existing)
    for item in tpl_perms.get(key, []):
        if item not in seen:
            existing.append(item)
            seen.add(item)
            changed = True

# Merge hooks: append our hook commands without clobbering existing user hooks.
# A hook command is identified by its `command` string; skip if already present.
def hook_commands(group_list):
    cmds = set()
    for group in group_list or []:
        for h in group.get("hooks", []) or []:
            c = h.get("command")
            if c: cmds.add(c)
    return cmds

cur_hooks = cur.setdefault("hooks", {})
for event, tpl_groups in (tpl.get("hooks") or {}).items():
    cur_groups = cur_hooks.setdefault(event, [])
    existing_cmds = hook_commands(cur_groups)
    for tpl_group in tpl_groups:
        new_hooks = [h for h in tpl_group.get("hooks", []) if h.get("command") not in existing_cmds]
        if new_hooks:
            merged_group = {k: v for k, v in tpl_group.items() if k != "hooks"}
            merged_group["hooks"] = new_hooks
            cur_groups.append(merged_group)
            changed = True

# Migrate: strip legacy devops-skills hook entries (now provided by the plugin
# via ${CLAUDE_PLUGIN_ROOT}) so they don't double-fire.
LEGACY = "/.claude/hooks/devops-skills/"
for event in list(cur_hooks.keys()):
    groups = cur_hooks[event]
    for group in groups:
        kept = [h for h in group.get("hooks", []) if LEGACY not in (h.get("command") or "")]
        if len(kept) != len(group.get("hooks", [])):
            group["hooks"] = kept
            changed = True
    groups = [g for g in groups if g.get("hooks")]
    if groups:
        cur_hooks[event] = groups
    else:
        del cur_hooks[event]
        changed = True

if changed:
    with open(target, "w") as f:
        json.dump(cur, f, indent=2)
    print("  settings: merged template entries into", target)
else:
    print("  settings: already up-to-date")
PY
  fi
fi

# ── Skills (ClouDrove plugin) ──────────────────────────────────────────────────
# Skills ship as the `devops-skills` plugin, served from this repo acting as its own
# marketplace (.claude-plugin/marketplace.json → plugin devops-skills). Installing as
# a plugin gives native `(devops-skills)` namespacing and `/devops-skills:<skill>`
# commands — no per-skill symlinks to maintain.
echo "ClouDrove skills (devops-skills plugin):"

# Drop legacy per-skill symlinks from pre-plugin installs so skills don't appear
# twice (once unscoped, once namespaced).
for name in tf k8s ci github github-actions docker finops owasp deploy adr wrapper-tf; do
  rm -f "$SKILLS_DIR/$name.md"
  [ -L "$SKILLS_DIR/$name/SKILL.md" ] && rm -rf "${SKILLS_DIR:?}/$name"
done

if [ -f "$KNOWN_MARKETPLACES" ] && python3 -c "
import json, sys
sys.exit(0 if 'devops-skills' in json.load(open('$KNOWN_MARKETPLACES')) else 1)
" 2>/dev/null; then
  # Refresh rather than skip. The marketplace caches the plugin manifest, so an
  # already-added marketplace serves whatever version it last saw, and the plugin
  # update below would find nothing new.
  echo "  marketplace devops-skills — refreshing ..."
  claude plugin marketplace update devops-skills >/dev/null 2>&1 \
    || echo "  (marketplace refresh failed, continuing)"
else
  echo "  adding marketplace (this repo) ..."
  claude plugin marketplace add "$REPO"
fi

# Keys in installed_plugins.json are "<name>@<marketplace>", so an exact match on
# the bare name never fired and this branch was dead: every run fell through to
# `plugin install`, which no-ops when already installed and never updates. That is
# why re-running the installer never moved anyone off an older version.
if [ -f "$INSTALLED_PLUGINS" ] && python3 -c "
import json, sys
plugins = json.load(open('$INSTALLED_PLUGINS')).get('plugins', {})
sys.exit(0 if any(k.startswith('devops-skills@') for k in plugins) else 1)
" 2>/dev/null; then
  # Update rather than skip. Skipping meant an existing install never moved: a
  # teammate on 1.3.0 re-running the installer stayed on 1.3.0, while the README
  # promised that re-running is how you update. That made every release invisible
  # to everyone who already had the plugin, which is most of the team.
  before="$(claude plugin list 2>/dev/null | awk '/devops-skills@devops-skills/{f=1;next} f&&/Version:/{print $2;exit}')"
  echo "  devops-skills plugin — installed at ${before:-unknown}, updating ..."
  claude plugin update devops-skills@devops-skills || echo "  (update failed, continuing)"
  after="$(claude plugin list 2>/dev/null | awk '/devops-skills@devops-skills/{f=1;next} f&&/Version:/{print $2;exit}')"
  if [ -n "$before" ] && [ -n "$after" ] && [ "$before" = "$after" ]; then
    echo "  already at $after"
  elif [ -n "$after" ]; then
    echo "  now at $after"
  fi
else
  echo "  installing devops-skills@devops-skills ..."
  claude plugin install devops-skills@devops-skills
fi

# ── Agents ────────────────────────────────────────────────────────────────────
mkdir -p "$AGENTS_DIR"
count=0
for f in "$REPO/agents/"*.md; do
  [ -f "$f" ] || continue
  ln -sf "$f" "$AGENTS_DIR/$(basename "$f")"
  echo "  agent: $(basename "$f" .md)"
  count=$((count + 1))
done
[ "$count" -gt 0 ] && echo "  $count agent(s) linked → $AGENTS_DIR"

if [[ $NO_PLUGINS -eq 0 ]]; then
  # ── Runtime deps ────────────────────────────────────────────────────────────
  # claude-mem plugin needs Bun. Install if missing.
  echo ""
  echo "Plugin runtime dependencies:"
  if command -v bun >/dev/null 2>&1; then
    echo "  bun — already installed ($(bun --version))"
  else
    case "$(uname -s)" in
      Darwin)
        if command -v brew >/dev/null 2>&1; then
          echo "  installing bun via brew ..."
          brew install oven-sh/bun/bun
        else
          echo "  installing bun via curl ..."
          curl -fsSL https://bun.sh/install | bash
          export PATH="$HOME/.bun/bin:$PATH"
        fi ;;
      Linux)
        echo "  installing bun via curl ..."
        curl -fsSL https://bun.sh/install | bash
        export PATH="$HOME/.bun/bin:$PATH" ;;
      *)
        echo "  WARN: unknown OS — install bun manually: https://bun.sh" ;;
    esac
  fi

  # ── Marketplaces ────────────────────────────────────────────────────────────
  echo ""
  echo "Plugin marketplaces:"
  while IFS= read -r line || [ -n "$line" ]; do
    [[ -z "$line" || "$line" == \#* ]] && continue

    marketplace="$line"
    marketplace_key="${marketplace%%/*}"

    if [ -f "$KNOWN_MARKETPLACES" ] && python3 -c "
import json, sys
data = json.load(open('$KNOWN_MARKETPLACES'))
sys.exit(0 if '$marketplace_key' in data else 1)
" 2>/dev/null; then
      echo "  $marketplace — already added, skipping"
    else
      echo "  adding marketplace $marketplace ..."
      claude plugin marketplace add "$marketplace"
    fi
  done < "$MARKETPLACES_FILE"

  # ── Plugins ─────────────────────────────────────────────────────────────────
  echo ""
  echo "Plugins:"
  while IFS= read -r line || [ -n "$line" ]; do
    [[ -z "$line" || "$line" == \#* ]] && continue

    if [[ "$line" == hub:* ]]; then
      repo="${line#hub:}"
      plugin="${repo##*/}"
      if [ -f "$INSTALLED_PLUGINS" ] && python3 -c "
import json, sys
data = json.load(open('$INSTALLED_PLUGINS'))
sys.exit(0 if any('$plugin' in k for k in data.get('plugins', {})) else 1)
" 2>/dev/null; then
        echo "  $plugin — already installed, skipping"
      else
        echo "  installing $plugin (hub: $repo) ..."
        npx claudepluginhub "$repo" --plugin "$plugin"
      fi
    else
      plugin="$line"
      if [ -f "$INSTALLED_PLUGINS" ] && python3 -c "
import json, sys
data = json.load(open('$INSTALLED_PLUGINS'))
sys.exit(0 if '$plugin' in data.get('plugins', {}) else 1)
" 2>/dev/null; then
        echo "  $plugin — already installed, skipping"
      else
        echo "  installing $plugin ..."
        claude plugin install "$plugin"
      fi
    fi
  done < "$PLUGINS_FILE"
else
  echo "  --no-plugins: skipping marketplaces + plugins"
fi

# ── MCP servers ───────────────────────────────────────────────────────────────
if [[ $NO_MCP -eq 0 ]]; then
  source "$REPO/scripts/mcp.sh"
else
  echo "  --no-mcp: skipping MCP server setup"
fi
