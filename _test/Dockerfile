FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

# Install system deps + Node.js 22 (LTS) via NodeSource
RUN apt-get update && \
    apt-get install -y curl git bash python3 python3-yaml ca-certificates unzip gnupg && \
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /repo
COPY . .

# Stub the claude CLI — logs every call so we can assert on them.
RUN printf '#!/bin/bash\necho "  [stub claude] $@"\necho "$@" >> /tmp/claude-calls.log\nexit 0\n' \
      > /usr/local/bin/claude && chmod +x /usr/local/bin/claude

# Stub bun — Linux path uses curl install; this makes bun available immediately.
RUN printf '#!/bin/bash\necho "  [stub bun] $@"\nexit 0\n' \
      > /usr/local/bin/bun && chmod +x /usr/local/bin/bun

# Pre-create plugin state files (normally created by claude CLI on first run).
RUN mkdir -p /root/.claude/plugins && \
    echo '{}' > /root/.claude/plugins/known_marketplaces.json && \
    echo '{"plugins":{}}' > /root/.claude/plugins/installed_plugins.json && \
    echo '{"mcpServers":{}}' > /root/.claude/settings.json

# Run the installer for Claude only — CI=true skips interactive MCP prompts.
RUN CI=true bash scripts/install.sh --claude

# ── Verify ClouDrove plugin manifests + skill bodies ───────────────────────────
RUN echo "" && echo "── ClouDrove plugin ──" && \
    python3 -c "import json; \
m=json.load(open('.claude-plugin/marketplace.json')); \
assert any(p['name']=='devops-skills' for p in m['plugins']), 'devops-skills not listed in marketplace'; \
p=json.load(open('.claude-plugin/plugin.json')); \
assert p['name']=='devops-skills', 'plugin.json name mismatch'; \
assert m.get('renames',{}).get('clouddrove')=='devops-skills', 'old plugin name is not mapped in renames'; \
print('  ✓ manifests valid, devops-skills plugin listed')" && \
    for skill in adr app-security-scan deploy-readiness docker finops github-actions github-repo gitlab-ci gitops incident-response kubernetes observability owasp security-logging terraform terraform-plan-review terraform-wrapper; do \
      [ -f "skills/$skill/SKILL.md" ] \
        && echo "  ✓ skills/$skill/SKILL.md" \
        || (echo "  ✗ skills/$skill/SKILL.md MISSING" && exit 1); \
    done

# ── Verify install.sh called claude with the right arguments ───────────────────
RUN echo "" && echo "── Claude CLI calls ──" && \
    for expected in \
      "plugin marketplace add /repo" \
      "plugin install devops-skills@devops-skills" \
      "plugin marketplace add hashicorp/agent-skills" \
      "plugin marketplace add thedotmack/claude-mem" \
      "plugin marketplace add mhattingpete/claude-skills-marketplace" \
      "plugin marketplace add JuliusBrussee/caveman" \
      "plugin install terraform-code-generation@hashicorp" \
      "plugin install terraform-module-generation@hashicorp" \
      "plugin install claude-mem@thedotmack" \
      "plugin install engineering-workflow-skills@mhattingpete-claude-skills" \
      "plugin install superpowers@claude-plugins-official" \
      "plugin install caveman@caveman"; \
    do \
      grep -qF "$expected" /tmp/claude-calls.log \
        && echo "  ✓ claude $expected" \
        || (echo "  ✗ claude $expected — NOT called" && exit 1); \
    done

# ── Verify generator + adapters in sync ────────────────────────────────────────
RUN pip3 install --break-system-packages pyyaml 2>/dev/null || { apt-get update && apt-get install -y python3-yaml; }
RUN bash scripts/generate.sh && \
    git config --global --add safe.directory /repo && \
    if [ -d .git ]; then \
      if ! git diff --quiet .cursor/rules AGENTS.md 2>/dev/null; then \
        echo "  ✗ adapters drift" && git --no-pager diff .cursor/rules AGENTS.md && exit 1; \
      fi; \
    fi && \
    echo "  ✓ adapters in sync"

RUN echo "" && echo "All checks passed."
