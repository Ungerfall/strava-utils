#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$script_dir"

has_output=0
for arg in "$@"; do
  case "$arg" in
    --output|--output=*) has_output=1 ;;
  esac
done

if (( has_output )); then
  exec python3 infographic.py "$@"
fi

exec python3 infographic.py "$@" --output ../output/
