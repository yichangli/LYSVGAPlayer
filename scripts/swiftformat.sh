#!/bin/bash
set -euo pipefail

# Upstream commit 907437ed88aae927eb2c29b9aeeeb203b5ae40ef.
version=0.64.8
sha256=0e72c4bbd35c795723fcb1d9baf672eecac1a9569fed1bd8afc2f79f0c0ce67b
repo_root=$(cd "$(dirname "$0")/.." && pwd)
cache_dir=${SWIFTFORMAT_CACHE_DIR:-${CODEX_DEPENDENCIES_DIR:-$repo_root/.build/tools}/swiftformat}
archive="$cache_dir/swiftformat-$version.zip"

mkdir -p "$cache_dir"
work_dir=$(mktemp -d "$cache_dir/.swiftformat.XXXXXX")
trap 'rm -f "$work_dir/swiftformat.zip" "$work_dir/swiftformat"; rmdir "$work_dir"' EXIT

verify_archive() {
    printf '%s  %s\n' "$sha256" "$1" | shasum -a 256 -c - >/dev/null
}

if [[ ! -f "$archive" ]]; then
    curl --fail --silent --show-error --location --retry 2 \
        "https://github.com/nicklockwood/SwiftFormat/releases/download/$version/swiftformat.zip" \
        --output "$work_dir/swiftformat.zip"
    verify_archive "$work_dir/swiftformat.zip"
    mv -f "$work_dir/swiftformat.zip" "$archive"
fi
verify_archive "$archive"
unzip -q "$archive" swiftformat -d "$work_dir"
chmod +x "$work_dir/swiftformat"
actual_version=$("$work_dir/swiftformat" --version)
if [[ "$actual_version" != "$version" ]]; then
    printf 'SwiftFormat version mismatch: expected %s, got %s\n' "$version" "$actual_version" >&2
    exit 1
fi

cd "$repo_root"
"$work_dir/swiftformat" "$@"
