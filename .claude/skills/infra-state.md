---
name: infra-state
description: Auto-generated Ansible infrastructure state. Provides current hosts, groups, roles, and playbooks without requiring discovery commands.
---

# Infrastructure State

This skill provides pre-loaded knowledge of the current Bashible infrastructure.
Use this for quick context; verify with shell commands for critical operations.

## Hosts

| Host | Address | Connection | User |
|------|---------|------------|------|
| localhost | local | local | - |
| server | 192.168.1.100 | ssh | - |

## Groups

- `local`
- `managed`

## Roles

| Role | Purpose |
|------|---------|
| common | Baseline configuration applied to all hosts. |

## Playbooks

| Playbook | Target Hosts |
|----------|--------------|
| site.yml | all |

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

---
Generated: 2026-01-05T23:53:11+00:00
