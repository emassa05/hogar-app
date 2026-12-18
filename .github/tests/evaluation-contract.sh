#!/usr/bin/env bash
set -euo pipefail

backend=.github/workflows/backend.yml
frontend=.github/workflows/frontend.yml
backend_group=$(sed -n '/^concurrency:/,+2s/^  group: //p' "$backend")
frontend_group=$(sed -n '/^concurrency:/,+2s/^  group: //p' "$frontend")
failed=0

if [[ -z "$backend_group" || -z "$frontend_group" || "$backend_group" == "$frontend_group" ]]; then
  printf 'Evaluation lanes must have distinct concurrency groups.\n' >&2
  failed=1
fi

body=$(awk '
  /^      - name: Build APK$/ { step = 1; next }
  step && /^        run: \|$/ { run = 1; next }
  run && /^          / { print substr($0, 11); next }
  run && NF { exit }
' "$frontend")
[[ -n "$body" ]]

flutter() { printf 'flutter:%s\n' "$@"; }
export -f flutter

[[ "$(API_BASE_URL='' bash -c "$body")" == $'flutter:build\nflutter:apk\nflutter:--debug' ]]
url='https://example.test/api/v1?q=a&other=$HOME'
[[ "$(API_BASE_URL="$url" bash -c "$body")" == \
  $'flutter:build\nflutter:apk\nflutter:--debug\n'"flutter:--dart-define=API_BASE_URL=$url" ]]

for url in 'http://example.test/api/v1' 'https://' 'https:///api/v1' 'https://:443/api/v1'; do
  if output=$(API_BASE_URL="$url" bash -c "$body" 2>&1); then
    printf 'Unexpected success for %s\n' "$url" >&2
    failed=1
  elif [[ -z "$output" || "$output" == *flutter:* ]]; then
    printf 'Expected rejection before Flutter for %s\n' "$url" >&2
    failed=1
  fi
done

exit "$failed"
