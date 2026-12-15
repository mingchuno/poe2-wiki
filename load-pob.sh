#!/bin/sh
set -eu

# Usage: ./load-pob.sh [poe2brain-directory] [code-file]
# Alternatively, set POE2BRAIN_DIR or run from the poe2brain directory.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
code_file=${2:-$script_dir/pob-code.txt}
if [ ! -r "$code_file" ]; then
    printf 'Error: paste your PoB code into %s first.\n' "$code_file" >&2
    exit 1
fi

# Remove whitespace introduced by line wrapping or a trailing newline.
pob_code=$(tr -d '[:space:]' < "$code_file")
if [ -z "$pob_code" ]; then
    printf 'Error: PoB code file is empty.\n' >&2
    exit 1
fi

poe2brain_dir=${1:-${POE2BRAIN_DIR:-}}
if [ -z "$poe2brain_dir" ]; then
    printf 'poe2brain directory [current directory]: '
    IFS= read -r poe2brain_dir
    poe2brain_dir=${poe2brain_dir:-.}
fi

cd -- "$poe2brain_dir"
if [ ! -f pyproject.toml ]; then
    printf 'Error: no pyproject.toml in the selected directory.\n' >&2
    exit 1
fi

exec uv run poe2 pob load "$pob_code" --slot main
