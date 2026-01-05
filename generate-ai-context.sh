#!/bin/bash
# generate-ai-context.sh
# Syncs Bashible infrastructure state to AI assistant context files
#
# Outputs:
#   - .claude/skills/infra-state.md  (Claude Code Skills)
#   - .github/copilot-instructions.md (GitHub Copilot)
#   - AI_CONTEXT.md (Universal - VS Code, Cursor, Continue, etc.)
#
# Usage:
#   ./generate-ai-context.sh           # Generate all formats
#   ./generate-ai-context.sh --claude  # Claude only
#   ./generate-ai-context.sh --copilot # Copilot only
#   ./generate-ai-context.sh --universal # Universal only

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

TIMESTAMP=$(date -Iseconds)
DATE_SHORT=$(date +%Y-%m-%d)

# Parse arguments
GENERATE_CLAUDE=false
GENERATE_COPILOT=false
GENERATE_UNIVERSAL=false

if [[ $# -eq 0 ]]; then
    GENERATE_CLAUDE=true
    GENERATE_COPILOT=true
    GENERATE_UNIVERSAL=true
else
    for arg in "$@"; do
        case $arg in
            --claude) GENERATE_CLAUDE=true ;;
            --copilot) GENERATE_COPILOT=true ;;
            --universal) GENERATE_UNIVERSAL=true ;;
            --help)
                echo "Usage: $0 [--claude] [--copilot] [--universal]"
                echo "  No args: generate all formats"
                exit 0
                ;;
        esac
    done
fi

# =============================================================================
# DATA EXTRACTION FUNCTIONS
# =============================================================================

extract_hosts() {
    # Try ansible-inventory first, fall back to Python YAML parser
    local ansible_output
    ansible_output=$(./wrap-venv ansible-inventory --list 2>&1)

    if [[ "$ansible_output" == "{"* ]]; then
        echo "$ansible_output" | python3 scripts/extract_hosts.py --json
    else
        python3 scripts/extract_hosts.py
    fi
}

extract_groups() {
    # Try ansible-inventory first, fall back to Python YAML parser
    local ansible_output
    ansible_output=$(./wrap-venv ansible-inventory --graph 2>&1)

    if [[ "$ansible_output" == "@"* ]]; then
        echo "$ansible_output" | grep '^@' | sed 's/@//' | grep -v '^all:'
    else
        python3 scripts/extract_groups.py
    fi
}

extract_roles() {
    for role_dir in roles/*/; do
        if [[ -d "$role_dir" ]]; then
            role_name=$(basename "$role_dir")
            readme="$role_dir/README.md"
            if [[ -f "$readme" ]]; then
                desc=$(grep -v '^#' "$readme" | grep -v '^$' | head -1 | cut -c1-80)
            else
                desc="No description"
            fi
            echo "$role_name|$desc"
        fi
    done
}

extract_playbooks() {
    for pb in playbooks/*.yml; do
        if [[ -f "$pb" ]]; then
            pb_name=$(basename "$pb")
            hosts=$(grep -E '^\s*hosts:' "$pb" | head -1 | sed 's/.*hosts:\s*//' | tr -d ' ')
            echo "$pb_name|${hosts:-all}"
        fi
    done
}

# =============================================================================
# GENERATE CLAUDE SKILLS FORMAT
# =============================================================================

generate_claude_skill() {
    mkdir -p .claude/skills

    cat > .claude/skills/infra-state.md << 'EOF'
---
name: infra-state
description: Auto-generated Ansible infrastructure state. Provides current hosts, groups, roles, and playbooks without requiring discovery commands.
---

# Infrastructure State

This skill provides pre-loaded knowledge of the current Bashible infrastructure.
Use this for quick context; verify with shell commands for critical operations.

EOF

    # Hosts section
    {
        echo "## Hosts"
        echo ""
        echo "| Host | Address | Connection | User |"
        echo "|------|---------|------------|------|"
        while IFS='|' read -r host addr conn user; do
            [[ -n "$host" ]] && echo "| $host | $addr | $conn | $user |"
        done < <(extract_hosts)
    } >> .claude/skills/infra-state.md

    # Groups section
    {
        echo ""
        echo "## Groups"
        echo ""
        while read -r group; do
            [[ -n "$group" ]] && echo "- \`$group\`"
        done < <(extract_groups)
    } >> .claude/skills/infra-state.md

    # Roles section
    {
        echo ""
        echo "## Roles"
        echo ""
        echo "| Role | Purpose |"
        echo "|------|---------|"
        while IFS='|' read -r role desc; do
            [[ -n "$role" ]] && echo "| $role | $desc |"
        done < <(extract_roles)
    } >> .claude/skills/infra-state.md

    # Playbooks section
    {
        echo ""
        echo "## Playbooks"
        echo ""
        echo "| Playbook | Target Hosts |"
        echo "|----------|--------------|"
        while IFS='|' read -r pb hosts; do
            [[ -n "$pb" ]] && echo "| $pb | $hosts |"
        done < <(extract_playbooks)
    } >> .claude/skills/infra-state.md

    # Footer
    cat >> .claude/skills/infra-state.md << 'EOF'

## Quick Commands

```bash
# Verify this data is current
./wrap-venv ansible-inventory --graph

# Test connectivity
./wrap-venv ansible all -m ping

# Run main playbook (dry-run)
./wrap-venv ansible-playbook playbooks/site.yml --check --diff
```

## Workflow Reminder

Always follow: **Lint → Check → Apply (narrow) → Apply (all)**

## Source Files

- Inventory: `inventory/hosts.yml`
- Group vars: `inventory/group_vars/`
- Host vars: `inventory/host_vars/`
- Roles: `roles/`
- Playbooks: `playbooks/`

EOF

    echo "---" >> .claude/skills/infra-state.md
    echo "Generated: $TIMESTAMP" >> .claude/skills/infra-state.md

    echo "Generated: .claude/skills/infra-state.md"
}

# =============================================================================
# GENERATE GITHUB COPILOT FORMAT
# =============================================================================

generate_copilot_instructions() {
    mkdir -p .github

    cat > .github/copilot-instructions.md << 'EOF'
# Copilot Instructions for Ansible Infrastructure

This project uses Ansible for infrastructure automation (Bashible pattern).

## Project Structure

- `inventory/` - Host definitions and variables
- `roles/` - Reusable automation units
- `playbooks/` - Task orchestration
- `./wrap-venv` - Run ansible commands through this wrapper

## Current Infrastructure

EOF

    # Hosts
    {
        echo "### Hosts"
        echo '```'
        while IFS='|' read -r host addr conn user; do
            [[ -n "$host" ]] && echo "$host ($addr) - $conn"
        done < <(extract_hosts)
        echo '```'
    } >> .github/copilot-instructions.md

    # Roles
    {
        echo ""
        echo "### Available Roles"
        echo '```'
        while IFS='|' read -r role desc; do
            [[ -n "$role" ]] && echo "$role - $desc"
        done < <(extract_roles)
        echo '```'
    } >> .github/copilot-instructions.md

    cat >> .github/copilot-instructions.md << 'EOF'

## Code Conventions

When writing Ansible code:
- Use FQCN for modules: `ansible.builtin.copy` not `copy`
- Add `name:` to every task
- Use `become: true` for privileged operations
- Define variables in `defaults/main.yml` (overridable) or `vars/main.yml` (fixed)

## Testing Commands

```bash
./wrap-venv ansible-lint playbooks/           # Lint
./wrap-venv ansible-playbook <pb> --check     # Dry run
./wrap-venv ansible <host> -m ping            # Test connection
```

EOF

    echo "<!-- Generated: $TIMESTAMP -->" >> .github/copilot-instructions.md

    echo "Generated: .github/copilot-instructions.md"
}

# =============================================================================
# GENERATE UNIVERSAL FORMAT (VS Code, Cursor, Continue, etc.)
# =============================================================================

generate_universal_context() {
    cat > AI_CONTEXT.md << 'EOF'
# AI Assistant Context

This file provides context for AI assistants (VS Code, Cursor, Continue, Codeium, etc.)
working with this Ansible infrastructure project.

## Project Type

Ansible infrastructure automation using the Bashible pattern.

## Key Directories

| Directory | Purpose |
|-----------|---------|
| `inventory/` | Host definitions, group_vars, host_vars |
| `roles/` | Reusable automation units |
| `playbooks/` | Main orchestration files |
| `files/` | Static files to deploy |

## Command Wrapper

Always use `./wrap-venv` to run Ansible commands:
```bash
./wrap-venv ansible-playbook playbooks/site.yml
```

## Current State

EOF

    # Hosts
    {
        echo "### Hosts"
        echo ""
        echo "| Host | Address | Connection |"
        echo "|------|---------|------------|"
        while IFS='|' read -r host addr conn user; do
            [[ -n "$host" ]] && echo "| $host | $addr | $conn |"
        done < <(extract_hosts)
    } >> AI_CONTEXT.md

    # Groups
    {
        echo ""
        echo "### Groups"
        echo ""
        while read -r group; do
            [[ -n "$group" ]] && echo "- $group"
        done < <(extract_groups)
    } >> AI_CONTEXT.md

    # Roles
    {
        echo ""
        echo "### Roles"
        echo ""
        while IFS='|' read -r role desc; do
            [[ -n "$role" ]] && echo "- **$role**: $desc"
        done < <(extract_roles)
    } >> AI_CONTEXT.md

    cat >> AI_CONTEXT.md << 'EOF'

## Workflow

Follow this sequence for changes:
1. **Lint**: `./wrap-venv ansible-lint playbooks/`
2. **Check**: `./wrap-venv ansible-playbook <pb> --check --diff`
3. **Apply narrow**: `./wrap-venv ansible-playbook <pb> --limit <host>`
4. **Apply all**: `./wrap-venv ansible-playbook <pb>`

## Ansible Conventions

- Use fully qualified collection names: `ansible.builtin.copy`
- Every task needs a `name:`
- Variables go in `defaults/main.yml` (role) or `group_vars/` (inventory)
- Handlers restart services: `notify: Restart nginx`

## Documentation

- `AGENTS.md` - AI agent instructions
- `WORKFLOWS.md` - Step-by-step procedures
- `TROUBLESHOOTING.md` - Error diagnosis
- `ANSIBLE.md` - Ansible concepts

EOF

    echo "---" >> AI_CONTEXT.md
    echo "*Auto-generated: $DATE_SHORT*" >> AI_CONTEXT.md

    echo "Generated: AI_CONTEXT.md"
}

# =============================================================================
# MAIN EXECUTION
# =============================================================================

echo "Generating AI context files..."
echo ""

if $GENERATE_CLAUDE; then
    generate_claude_skill
fi

if $GENERATE_COPILOT; then
    generate_copilot_instructions
fi

if $GENERATE_UNIVERSAL; then
    generate_universal_context
fi

echo ""
echo "Done! Files are ready for AI assistants."
echo ""
echo "To keep in sync, run this script:"
echo "  - After modifying inventory"
echo "  - After adding/removing roles"
echo "  - Before starting an AI-assisted session"
echo ""
echo "Optional: Add to git hooks for automatic updates"
