#!/usr/bin/env bash
set -Eeuo pipefail

export PATH=/usr/sbin:/usr/bin:/sbin:/bin
umask 077

readonly root=/opt/hogar-app
readonly source_url=https://github.com/emassa05/hogar-app.git
readonly source_dir=$root/source.git
readonly env_file=$root/.env
readonly release_file=$root/release.env
readonly image=hogar-app-backend

fail() {
  printf 'Deploy rejected: %s\n' "$1" >&2
  exit 1
}

env_value() {
  sed -n "s/^$1=//p" "$env_file" | tail -n 1 | tr -d '\r"'"'"' '
}

require_configuration() {
  local name
  for name in POSTGRES_PASSWORD JWT_SECRET TWILIO_ACCOUNT_SID TWILIO_AUTH_TOKEN; do
    [[ -n "$(env_value "$name")" ]] || fail "$name is empty in $env_file"
  done
  [[ -n "$(env_value TWILIO_FROM_NUMBER)$(env_value TWILIO_MESSAGING_SERVICE_SID)" ]] ||
    fail "a Twilio sender is missing in $env_file"
}

start_release() {
  printf 'HOGAR_RELEASE=%s\n' "$1" >"$release_file"
  docker compose --project-directory "$root" --file "$root/compose.yaml" \
    --env-file "$env_file" --env-file "$release_file" \
    up --detach --wait --wait-timeout 180 --quiet-pull
}

remove_old_images() {
  local tag
  docker image ls "$image" --format '{{.Tag}}' | while read -r tag; do
    [[ "$tag" == "$release" || "$tag" == "$previous" ]] ||
      docker image rm "$image:$tag" >/dev/null || true
  done
}

[[ $# -eq 1 && "$1" =~ ^[0-9a-f]{40}$ ]] || fail 'expected a full commit SHA'
readonly release=$1

exec 9>/run/lock/deploy-hogar.lock
flock --wait 900 9 || fail 'another deploy is still running'

[[ -d "$source_dir" ]] || git init --quiet --bare "$source_dir"
git -C "$source_dir" fetch --quiet --no-tags "$source_url" +refs/heads/main:refs/heads/main
git -C "$source_dir" merge-base --is-ancestor "$release" refs/heads/main 2>/dev/null ||
  fail 'the commit is not part of main'

require_configuration

previous=$(sed -n 's/^HOGAR_RELEASE=//p' "$release_file" 2>/dev/null || true)
readonly previous

git -C "$source_dir" archive "$release:backend" | docker build --quiet --tag "$image:$release" -

if ! start_release "$release"; then
  if [[ -n "$previous" && "$previous" != "$release" ]]; then
    start_release "$previous" || printf 'The previous release did not recover.\n' >&2
  fi
  fail 'the new release did not become healthy; inspect the api container logs on the server'
fi

remove_old_images
printf 'Deployed %s\n' "$release"
