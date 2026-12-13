#!/usr/bin/env bash
set -euo pipefail

# Usage: ./bandit.sh <level>
# Validates a Bandit level number (0-12) and connects to OverTheWire via SSH.

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <level>" >&2
  exit 1
fi

if [[ ! "$1" =~ ^[0-9]+$ ]]; then
  echo "Error: '$1' is not a valid level number." >&2
  exit 1
fi

if (( $1 < 0 || $1 > 12 )); then
  echo "Error: level must be between 0 and 12." >&2
  exit 1
fi

level="$1"
user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
