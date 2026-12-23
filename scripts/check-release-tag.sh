#!/usr/bin/env bash

# Keep the release tag tied to the commit that produced the firmware.
set -euo pipefail

create_tag=false
if [[ "${1:-}" == --create ]]; then
	create_tag=true
	shift
fi

if [[ $# -ne 2 ]]; then
	echo "Usage: $0 [--create] <tag> <build-commit>" >&2
	exit 2
fi

tag_ref="refs/tags/$1"
git check-ref-format "$tag_ref"
expected=$(git rev-parse --verify "$2^{commit}")
refs=$(git ls-remote --tags origin "$tag_ref" "$tag_ref^{}")
tag_object=$(awk -v ref="$tag_ref" '$2 == ref { print $1 }' <<< "$refs")
tag_commit=$(awk -v ref="$tag_ref^{}" '$2 == ref { print $1 }' <<< "$refs")

if [[ -z "$tag_object" ]]; then
	if "$create_tag"; then
		git push origin "$expected:$tag_ref"
	else
		echo "Release tag $1 does not exist."
	fi
	exit 0
fi

# Annotated tags have a peeled entry; lightweight tags point at the commit.
tag_commit="${tag_commit:-$tag_object}"
if [[ "$tag_commit" != "$expected" ]]; then
	echo "Release tag $1 points to $tag_commit, not build commit $expected." >&2
	exit 1
fi

echo "Release tag $1 already points to build commit $expected."
