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

### Hosts

| Host | Address | Connection |
|------|---------|------------|
| localhost | local | local |
| server | 192.168.1.100 | ssh |

### Groups

- local
- managed

### Roles

- **common**: Baseline configuration applied to all hosts.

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

---
*Auto-generated: 2026-01-05*
