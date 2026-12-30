#!/usr/bin/env bash
set -euo pipefail

echo "User:          $(id -un)"
echo "Effective UID: $(id -u)"
echo "Hostname:      $(hostname)"
echo "Kernel:        $(uname -r)"
echo "Date:          $(date +%Y-%m-%dT%H:%M:%S%z)"

echo
echo "Disk usage:"
df -h

echo
echo "Memory usage:"
if command -v free >/dev/null 2>&1; then
  free -h
else
  vm_stat
fi

echo
if ! command -v docker >/dev/null 2>&1; then
  echo "Docker daemon: not installed"
elif docker info >/dev/null 2>&1; then
  echo "Docker daemon: running"
else
  echo "Docker daemon: not running"
fi
