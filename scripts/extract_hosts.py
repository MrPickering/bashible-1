#!/usr/bin/env python3
"""Extract hosts from Ansible inventory."""
import sys
import yaml
import json

def extract_from_yaml():
    """Parse inventory YAML directly."""
    try:
        with open('inventory/hosts.yml', 'r') as f:
            data = yaml.safe_load(f)

        def extract_hosts_recursive(node, found_hosts=None):
            if found_hosts is None:
                found_hosts = {}
            if isinstance(node, dict):
                if 'hosts' in node:
                    for host, vars in (node['hosts'] or {}).items():
                        if host not in found_hosts:
                            vars = vars or {}
                            conn = vars.get('ansible_connection', 'ssh')
                            addr = vars.get('ansible_host', 'local' if conn == 'local' else '-')
                            user = vars.get('ansible_user', '-')
                            found_hosts[host] = f'{host}|{addr}|{conn}|{user}'
                if 'children' in node:
                    for child in (node['children'] or {}).values():
                        extract_hosts_recursive(child, found_hosts)
            return found_hosts

        hosts = extract_hosts_recursive(data.get('all', data))
        for line in hosts.values():
            print(line)
    except Exception as e:
        print('localhost|local|local|-', file=sys.stderr)
        sys.exit(1)

def extract_from_json(json_str):
    """Parse ansible-inventory JSON output."""
    try:
        data = json.loads(json_str)
        hostvars = data.get('_meta', {}).get('hostvars', {})
        for host, vars in hostvars.items():
            conn = vars.get('ansible_connection', 'ssh')
            addr = vars.get('ansible_host', 'local' if conn == 'local' else 'unknown')
            user = vars.get('ansible_user', '-')
            print(f'{host}|{addr}|{conn}|{user}')
    except Exception:
        extract_from_yaml()

if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == '--json':
        # Read JSON from stdin
        extract_from_json(sys.stdin.read())
    else:
        extract_from_yaml()
