#!/usr/bin/env bash
# Print the root tag and one directory-prefixed tag per nested Go module.
set -euo pipefail

version=$(awk '/^## v/ {print $2; exit}' CHANGELOG.md)
if [[ ! $version =~ ^v[01]\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$ ]]; then
    echo "Invalid Go module version in CHANGELOG.md: $version" >&2
    exit 1
fi
if [[ -n ${TAG:-} && $TAG != "$version" ]]; then
    echo "Expected $version from CHANGELOG.md, got $TAG" >&2
    exit 1
fi

for dir in "$@"; do
    file="$dir/go.mod"
    expected="github.com/tkcrm/mx"
    tag="$version"
    if [[ $dir != . ]]; then
        expected="$expected/$dir"
        tag="$dir/$version"
    fi
    actual=$(awk '$1 == "module" {print $2}' "$file")
    if [[ $actual != "$expected" ]]; then
        echo "$file declares $actual, expected $expected" >&2
        exit 1
    fi
    echo "$tag"
done
