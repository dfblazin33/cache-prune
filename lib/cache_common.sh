# shellcheck shell=bash

die() {
  printf 'cache-prune: %s\n' "$*" >&2
  exit 1
}

log() {
  printf '%s\n' "$*" >&2
}

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

expand_path() {
  local path="$1"
  case "$path" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${path#~/}" ;;
    *) printf '%s\n' "$path" ;;
  esac
}

human_bytes() {
  local bytes="$1"
  if (( bytes >= 1073741824 )); then
    printf '%.1fG' "$(awk -v b="$bytes" 'BEGIN { printf "%.1f", b/1073741824 }')"
  elif (( bytes >= 1048576 )); then
    printf '%.1fM' "$(awk -v b="$bytes" 'BEGIN { printf "%.1f", b/1048576 }')"
  elif (( bytes >= 1024 )); then
    printf '%.1fK' "$(awk -v b="$bytes" 'BEGIN { printf "%.1f", b/1024 }')"
  else
    printf '%sB' "$bytes"
  fi
}
