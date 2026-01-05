# Copilot Instructions for Ansible Infrastructure

This project uses Ansible for infrastructure automation (Bashible pattern).

## Project Structure

- `inventory/` - Host definitions and variables
- `roles/` - Reusable automation units
- `playbooks/` - Task orchestration
- `./wrap-venv` - Run ansible commands through this wrapper

## Current Infrastructure

### Hosts
```
localhost (local) - local
server (192.168.1.100) - ssh
```

### Available Roles
```
common - Baseline configuration applied to all hosts.
```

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

<!-- Generated: 2026-01-05T23:53:11+00:00 -->
