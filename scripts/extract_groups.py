#!/usr/bin/env python3
"""Extract groups from Ansible inventory."""
import yaml

try:
    with open('inventory/hosts.yml', 'r') as f:
        data = yaml.safe_load(f)

    children = data.get('all', {}).get('children', {})
    for group in children.keys():
        print(group)
except Exception:
    print('local')
