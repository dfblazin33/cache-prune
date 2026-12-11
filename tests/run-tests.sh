#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

pass=0
fail=0

check() {
  local label="$1"
  shift
  if "$@"; then
    printf 'ok %s\n' "$label"
    pass=$((pass + 1))
  else
    printf 'not ok %s\n' "$label"
    fail=$((fail + 1))
  fi
}

make_file() {
  local path="$1"
  local age="$2"
  mkdir -p "$(dirname "$path")"
  printf 'cache-data\n' > "$path"
  touch -d "$age days ago" "$path"
}

write_config() {
  local path="$1"
  local root="$2"
  cat > "$path" <<EOF
[defaults]
older_than_days = 30

[targets.models]
path = "$root/models"
older_than_days = 30

[targets.pip]
path = "$root/pip"
older_than_days = 21
EOF
}

write_config "$TMP_DIR/policy.toml" "$TMP_DIR"
make_file "$TMP_DIR/models/old.bin" 40
make_file "$TMP_DIR/models/new.bin" 2
make_file "$TMP_DIR/pip/old.whl" 25
make_file "$TMP_DIR/pip/new.whl" 1

dry_output="$("$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/policy.toml" --dry-run)"
check "dry run reports candidates" test "$(printf '%s\n' "$dry_output" | head -n 1 | cut -d= -f1)" = "scanned"
check "dry run keeps old file" test -f "$TMP_DIR/models/old.bin"

json_output="$("$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/policy.toml" --json)"
check "json lists two files" test "$(printf '%s' "$json_output" | grep -o '"path"' | wc -l | tr -d ' ')" = "2"

"$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/policy.toml" --target pip --apply >/dev/null
check "apply removes target file" test ! -f "$TMP_DIR/pip/old.whl"
check "apply keeps young file" test -f "$TMP_DIR/pip/new.whl"
check "apply leaves other target" test -f "$TMP_DIR/models/old.bin"

if "$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/policy.toml" --target missing >/dev/null 2>&1; then
  check "unknown target fails" false
else
  check "unknown target fails" true
fi

printf 'passed=%d failed=%d\n' "$pass" "$fail"
(( fail == 0 ))
