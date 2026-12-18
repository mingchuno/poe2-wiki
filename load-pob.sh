#!/bin/sh
set -eu

# Usage: ./load-pob.sh [poe2brain-directory] [code-or-xml-file]
# Alternatively, set POE2BRAIN_DIR or run from the poe2brain directory.
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
code_file=${2:-$script_dir/pob-code.txt}
if [ ! -r "$code_file" ]; then
    printf 'Error: cannot read PoB code or XML from %s.\n' "$code_file" >&2
    exit 1
fi

# Resolve relative input paths before switching to the poe2brain checkout.
temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/load-pob.XXXXXXXX")
temp_dir=$(cd "$temp_dir" && pwd -P)
trap 'rm -f "$temp_dir/build.xml"; rmdir "$temp_dir"' EXIT
trap 'exit 1' HUP INT TERM
python3 "$script_dir/solved-pob.py" "$code_file" "$temp_dir/build.xml"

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

uv run poe2 pob load "$temp_dir/build.xml" --slot main
