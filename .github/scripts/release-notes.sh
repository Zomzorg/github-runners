#!/usr/bin/env bash
# Prints the release notes of an image: its versions next to those of the previous release, then the commits in between.
# Usage: release-notes.sh <folder> <new tag>
set -euo pipefail

image="$1"
tag="$2"
url="https://github.com/Zomzorg/github-runners"
previous="$(git tag --list "$image-*" --sort=-version:refname | head -n 1)"

# version <base image>: reads a Dockerfile, prints the version of that base image, 25.0.5.1+2 for the tag 25.0.5.1_2-jdk
version() {
  sed -nE "s#^FROM $1:([^ @]+).*#\1#p" | sed -e 's/-jdk$//' -e 's/_/+/'
}

# line <name> <base image> <link to the notes of the new version>
line() {
  local new old=""
  new="$(version "$2" < "$image/Dockerfile")"
  if [ -z "$new" ]; then
    echo "No version of $2 in $image/Dockerfile" >&2
    exit 1
  fi
  if [ -n "$previous" ]; then
    old="$(git show "$previous:$image/Dockerfile" | version "$2")"
  fi
  if [ -z "$old" ]; then
    echo "- **$1**: $new ([notes]($3))"
  elif [ "$old" = "$new" ]; then
    echo "- $1: $new, unchanged"
  else
    echo "- **$1: $old → $new** ([notes]($3))"
  fi
}

runner="$(version ghcr.io/actions/actions-runner < "$image/Dockerfile")"
line "GitHub runner" ghcr.io/actions/actions-runner "https://github.com/actions/runner/releases/tag/v$runner"

jdk="$(version eclipse-temurin < "$image/Dockerfile")"
if grep -q "^FROM eclipse-temurin" "$image/Dockerfile"; then
  line "Temurin JDK" eclipse-temurin "https://github.com/adoptium/temurin${jdk%%[.+]*}-binaries/releases/tag/jdk-${jdk/+/%2B}"
fi

if [ -n "$previous" ]; then
  changes="$(git log --reverse --format="- %s" "$previous..HEAD" -- "$image")"
  if [ -n "$changes" ]; then
    printf '\n#### Changes\n\n%s\n' "$changes"
  fi
  echo
  echo "[All the code changes]($url/compare/$previous...$tag)"
fi
