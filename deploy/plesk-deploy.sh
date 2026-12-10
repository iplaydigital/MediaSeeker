#!/usr/bin/env bash
# Deploy the static Media Seeker site to an existing Plesk document root.
set -Eeuo pipefail

usage() {
  echo "Usage: bash deploy/plesk-deploy.sh /absolute/path/to/httpdocs" >&2
  echo "Run as the Plesk subscription's system user, not root." >&2
}
if [[ $# -ne 1 || "$1" != /* ]]; then usage; exit 2; fi
if [[ $(id -u) -eq 0 ]]; then
  echo "Run as the subscription's system user, not root, to preserve correct ownership." >&2
  exit 1
fi
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
if [[ ! -d "$1" || -L "$1" ]]; then
  echo "Document root must be an existing, non-symlink directory: $1" >&2; exit 1
fi
root=$(cd -- "$1" && pwd -P)
if [[ "$root" == / || ! -w "$root" ]]; then
  echo "Document root is unsafe or not writable: $root" >&2; exit 1
fi
files=(index.html style.css script.js)
for file in "${files[@]}"; do
  if [[ ! -f "$source_dir/$file" || -L "$root/$file" || ( -e "$root/$file" && ! -f "$root/$file" ) ]]; then
    echo "Missing source or unsafe destination: $file" >&2; exit 1
  fi
done
backup_base="${HOME:?HOME must be set}/.mediaseeker-backups"
umask 077
mkdir -p -- "$backup_base"
backup=$(mktemp -d "$backup_base/deploy-XXXXXXXX")
stage=$(mktemp -d "$root/.mediaseeker-deploy-XXXXXXXX")
changed=()
cleanup() { rm -rf -- "$stage"; }
rollback() {
  local file
  echo "Deployment failed; restoring previously changed files." >&2
  for file in "${changed[@]}"; do
    if [[ -f "$backup/$file" ]]; then cp -p -- "$backup/$file" "$root/$file" || true
    else rm -f -- "$root/$file" || true
    fi
  done
}
trap cleanup EXIT
trap rollback ERR
printf '%s\n' "$root" > "$backup/document-root.txt"
for file in "${files[@]}"; do
  if [[ -f "$root/$file" ]]; then cp -p -- "$root/$file" "$backup/$file"; fi
  cp -- "$source_dir/$file" "$stage/$file"
  chmod 644 "$stage/$file"
done
for file in "${files[@]}"; do
  mv -f -- "$stage/$file" "$root/$file"
  changed+=("$file")
done
trap - ERR
printf 'Media Seeker deployed to %s\nBackup: %s\n' "$root" "$backup"
