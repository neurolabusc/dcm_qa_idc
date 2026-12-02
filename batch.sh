#!/usr/bin/env bash
# Convert each In/<case> and compare with Ref/<case>: NIfTI voxels and header exactly, JSON except the version.
# Usage: ./batch.sh [dcm2niix]   (or exenam=/path/dcm2niix ./batch.sh)
set -eu
root="$(cd "$(dirname "$0")" && pwd)"
exe="${1:-${exenam:-dcm2niix}}"
"$root/In/fetch.sh"
fail=0
# manifest cases and Ref directories must match: removing either side must not silently drop coverage
cases_manifest=$(cut -f1 "$root/In/manifest.tsv" | sort -u | tr '\n' ' ')
cases_ref=$(cd "$root/Ref" && ls -d */ | tr -d / | sort | tr '\n' ' ')
if [[ "$cases_manifest" != "$cases_ref" ]]; then
    echo "FAIL: manifest cases [$cases_manifest] != Ref [$cases_ref]"
    fail=1
fi
for ref in "$root"/Ref/*/; do # Ref drives the cases: a case missing from the manifest fails
    case=$(basename "$ref")
    in="$root/In/$case"
    out="$root/Out/$case"
    rm -rf "$out"
    mkdir -p "$out"
    # inputs must be exactly the manifest entries: a stale cache cannot stand in for a missing entry
    listed=$(awk -F'\t' -v c="$case" '$1 == c { n = split($2, p, "/"); print p[n] }' "$root/In/manifest.tsv" | sort | tr '\n' ' ')
    cached=$(ls "$in" 2>/dev/null | sort | tr '\n' ' ')
    if [[ -z "$listed" || "$listed" != "$cached" ]]; then
        echo "FAIL $case: In/$case [$cached] != manifest [$listed]"
        fail=1
        continue
    fi
    # %r: views of one series (mammography CC/MLO) are named by instance, not by enumeration order
    rc=0
    "$exe" -b y -ba y -z n -f '%m_%s_%r' -o "$out" "$in" > "$out.log" 2>&1 || rc=$?
    if [[ $rc != 0 ]]; then
        echo "FAIL $case: dcm2niix exit $rc (log $out.log)"
        fail=1
        continue
    fi
    want=$(cd "$ref" && ls | sed 's/\.gz$//' | sort | tr '\n' ' ')
    got=$(cd "$out" && ls | sort | tr '\n' ' ')
    if [[ "$want" != "$got" ]]; then
        echo "FAIL $case: outputs [$got] != Ref [$want]"
        fail=1
        continue
    fi
    ok=1
    for f in $want; do
        if [[ "$f" == *.nii ]]; then
            cmp -s "$out/$f" <(gzip -dc "$ref/$f.gz") || { echo "FAIL $case: $f differs"; ok=0; }
        else
            diff -q -b -I ConversionSoftwareVersion "$ref/$f" "$out/$f" > /dev/null || { echo "FAIL $case: $f differs"; diff -b -I ConversionSoftwareVersion "$ref/$f" "$out/$f" | head -5; ok=0; }
        fi
    done
    if [[ $ok == 1 ]]; then echo "PASS $case"; else fail=1; fi
done
exit $fail
