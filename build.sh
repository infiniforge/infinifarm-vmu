#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
number_file="$script_dir/BUILD_NUMBER"

if [ ! -f "$number_file" ]; then
    printf '%s\n' 43 > "$number_file"
fi

last_number=$(cat "$number_file")
case "$last_number" in
    ''|*[!0-9]*)
        printf 'Invalid build number in %s: %s\n' "$number_file" "$last_number" >&2
        exit 1
        ;;
esac

next_number=$((last_number + 1))
output="$script_dir/colony-b${next_number}.vms"
if [ -e "$output" ]; then
    printf 'Refusing to overwrite existing ROM: %s\n' "$output" >&2
    exit 1
fi

waterbear assemble "$script_dir/colony.s" -o "$output"

number_tmp="$number_file.tmp"
printf '%s\n' "$next_number" > "$number_tmp"
mv "$number_tmp" "$number_file"
printf 'Built %s\n' "$output"
