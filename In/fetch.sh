#!/usr/bin/env bash
# Download the IDC fixtures listed in manifest.tsv (case, bucket/series/file, SHA-256) into In/<case>/ and verify them.
set -eu
cd "$(dirname "$0")"
sha() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
while IFS=$'\t' read -r case path hash; do
    file="$case/${path##*/}"
    if [[ ! -f "$file" ]]; then
        mkdir -p "$case"
        tmp=$(mktemp "$file.XXXXXX")
        curl -fLsS --retry 2 -o "$tmp" "https://${path%%/*}.s3.us-east-1.amazonaws.com/${path#*/}" || { rm -f "$tmp"; exit 1; }
        mv "$tmp" "$file"
    fi
    [[ "$(sha "$file")" == "$hash" ]] || { echo "Checksum mismatch: $file" >&2; exit 1; }
done < manifest.tsv
