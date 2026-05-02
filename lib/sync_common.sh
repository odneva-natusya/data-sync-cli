# shellcheck shell=bash

log() {
  printf '%s\n' "$*" >&2
}

die() {
  local code=$1
  shift
  printf 'error: %s\n' "$*" >&2
  exit "$code"
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die 3 "missing command: $1"
}

cache_dir() {
  printf '%s\n' "${DATA_SYNC_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/data-sync}"
}

manifest_path() {
  local name=$1
  printf '%s/%s.sha256\n' "$(cache_dir)" "$name"
}

ensure_cache_dir() {
  mkdir -p "$(cache_dir)"
}

checksum_file() {
  local file=$1
  sha256sum "$file" | awk '{print $1}'
}

write_manifest() {
  local name=$1
  local root=$2
  local manifest tmp
  manifest=$(manifest_path "$name")
  ensure_cache_dir
  tmp="${manifest}.tmp.$$"
  (
    cd "$root"
    find . -type f -print0 | sort -z | while IFS= read -r -d '' file; do
      sha256sum "$file"
    done
  ) > "$tmp"
  mv "$tmp" "$manifest"
  log "wrote manifest: $manifest"
}

verify_manifest() {
  local name=$1
  local root=$2
  local manifest
  manifest=$(manifest_path "$name")
  if [[ ! -f $manifest ]]; then
    log "manifest missing: $manifest"
    return 2
  fi
  if ! (cd "$root" && sha256sum -c "$manifest") >/dev/null; then
    log "checksum mismatch for $name"
    return 2
  fi
  return 0
}
