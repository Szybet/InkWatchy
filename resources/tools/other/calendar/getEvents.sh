#!/bin/bash

set -euo pipefail

config_file="src/defines/confidential.h"
calendar_dir="resources/tools/fs/littlefs/calendar"

mapfile -t urls < <(grep '^[[:space:]]*#define CALENDAR_URL' "$config_file" | awk '{print $3}' | tr -d '"')

if [[ ${#urls[@]} -eq 0 ]]; then
    echo "Error: no CALENDAR_URL #defines found in $config_file. Nothing to do." >&2
    exit 1
fi

echo "Found URLs:"
for u in "${urls[@]}"; do
    echo "$u"
done

mkdir -p "$calendar_dir"
rm -rf "$calendar_dir"/*

for url in "${urls[@]}"; do
    echo "Processing URL: $url"
    if ! cargo run --release --manifest-path src/ui/places/calendar/ics-to-json-rs/Cargo.toml -- -u "$url" -o "$calendar_dir/"; then
        echo "Error: ics-to-json failed for URL: $url. Stopping." >&2
        exit 1
    fi
done

merged_file="$calendar_dir/index.txt"

if ! ls "$calendar_dir"/index.txt* >/dev/null 2>&1; then
    echo "Error: no index.txt files were generated in $calendar_dir. Stopping." >&2
    exit 1
fi

cat "$calendar_dir"/index.txt* | sort -n | uniq > "$calendar_dir/index.txt.tmp" && mv "$calendar_dir/index.txt.tmp" "$merged_file"

find "$calendar_dir" -type f -name "index.txt-*" -delete

cd resources/tools/fs
./getFs.sh
rm -rf out/fsDump/calendar/
mkdir -p out/fsDump/calendar/
cp -r littlefs/calendar/* out/fsDump/calendar/
./flashPersonalFs.sh
