#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/sync_common.sh
source "$repo_root/lib/sync_common.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export DATA_SYNC_CACHE="$tmp/cache"

pass() {
  printf 'ok - %s\n' "$1"
}

fail() {
  printf 'not ok - %s\n' "$1" >&2
  exit 1
}

test_checksum_file() {
  printf 'alpha\n' > "$tmp/a.csv"
  local expected actual
  expected=$(printf 'alpha\n' | sha256sum | awk '{print $1}')
  actual=$(checksum_file "$tmp/a.csv")
  [[ $actual == "$expected" ]] || fail "checksum file"
  pass "checksum file"
}

test_manifest_roundtrip() {
  mkdir -p "$tmp/data/sub"
  printf 'one\n' > "$tmp/data/one.csv"
  printf 'two\n' > "$tmp/data/sub/two.csv"
  write_manifest "sample" "$tmp/data"
  verify_manifest "sample" "$tmp/data" || fail "manifest roundtrip"
  pass "manifest roundtrip"
}

test_manifest_detects_change() {
  mkdir -p "$tmp/change"
  printf 'before\n' > "$tmp/change/file.csv"
  write_manifest "change" "$tmp/change"
  printf 'after\n' > "$tmp/change/file.csv"
  if verify_manifest "change" "$tmp/change"; then
    fail "manifest detects change"
  fi
  pass "manifest detects change"
}

test_missing_manifest() {
  mkdir -p "$tmp/missing"
  printf 'x\n' > "$tmp/missing/x.csv"
  if verify_manifest "missing" "$tmp/missing"; then
    fail "missing manifest"
  fi
  pass "missing manifest"
}

test_dry_run_cli() {
  mkdir -p "$tmp/source" "$tmp/dest"
  cat > "$tmp/datasets.conf" <<EOF
DATASET_RSYNC_ARGS=(-az --partial)
declare -A DATASET_SOURCE=( [sample]="$tmp/source/" )
declare -A DATASET_DEST=( [sample]="$tmp/dest/" )
EOF
  "$repo_root/bin/data-sync" --config "$tmp/datasets.conf" --dataset sample --dry-run > "$tmp/out" 2>&1
  grep -q 'rsync -az --partial' "$tmp/out" || fail "dry run command"
  grep -q 'dataset: sample' "$tmp/out" || fail "dry run output"
  pass "dry run cli"
}

test_checksum_file
test_manifest_roundtrip
test_manifest_detects_change
test_missing_manifest
test_dry_run_cli

printf 'all tests passed\n'
