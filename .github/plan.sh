#!/usr/bin/env bash
set -euo pipefail
available=${1#v}
week=$2
previous=$(jq -er '.version' .github/published.json)
last_week=$(jq -er '.week' .github/published.json)
for v in "$available" "$previous"; do
  [[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
done
if dpkg --compare-versions "$available" lt "$previous"; then
  echo "Refusing downgrade from $previous to $available" >&2
  exit 1
fi
build=false
if [[ "$available" != "$previous" || "$week" != "$last_week" || "${3:-}" == true ]]; then
  build=true
fi
printf 'build=%s\nversion=%s\nweek=%s\n' "$build" "$available" "$week"
