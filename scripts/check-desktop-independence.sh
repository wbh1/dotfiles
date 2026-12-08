#!/bin/bash
# ABOUTME: Verifies the desktop configs in the chezmoi source reference no Omarchy files or commands.
# ABOUTME: Also checks that every command run by Hyprland's Lua config, Noctalia and user units resolves.
set -uo pipefail

SRC="${CHEZMOI_SOURCE:-$HOME/.local/share/chezmoi}"
cd "$SRC" || exit 2

CONFIG_DIRS=(hypr noctalia vpn uwsm systemd alacritty ghostty environment.d)
failures=0

fail() {
  echo "FAIL: $*"
  failures=$((failures + 1))
}

# Matches by name: dot_config/hypr, dot_config/private_gtk-3.0, ...
source_paths() {
  for dir in "${CONFIG_DIRS[@]}"; do
    find dot_config -maxdepth 1 -name "*${dir}" -print
  done
  [[ -d dot_local/bin ]] && echo dot_local/bin
}

mapfile -t paths < <(source_paths)

# Lines that deliberately credit an upstream project by name are allowed.
echo "== references to Omarchy"
refs=$(grep -rniI omarchy "${paths[@]}" | grep -v "github.com/ash-17/omarchy-external-monitor" || true)
if [[ -n $refs ]]; then
  echo "$refs"
  fail "$(echo "$refs" | wc -l) lines reference omarchy"
fi

# Resolve commands against only our own scripts plus the system PATH.
SCRIPT_BIN=$(mktemp -d)
trap 'rm -rf "$SCRIPT_BIN"' EXIT
if [[ -d dot_local/bin ]]; then
  for script in dot_local/bin/executable_*; do
    [[ -e $script ]] || continue
    ln -s "$SRC/$script" "$SCRIPT_BIN/$(basename "${script#*executable_}")"
  done
fi
RESOLVE_PATH="$SCRIPT_BIN:/usr/local/bin:/usr/bin"

# Prints every command line run by the given config file kinds.
extract_commands() {
  local file=$1
  case $file in
  */hypr/*.lua)
    # Command strings passed to exec(), app() and hl.exec_cmd(), in "...", '...' or [[...]].
    grep -oP '\b(exec|app|exec_cmd)\(\s*(APP\s*\.\.\s*)?"\K(\\.|[^"\\])*' "$file"
    grep -oP "\\b(exec|app|exec_cmd)\\(\\s*(APP\\s*\\.\\.\\s*)?'\\K[^']*" "$file"
    grep -oP '\b(exec|app|exec_cmd)\(\s*\[\[\K.*?(?=\]\])' "$file"
    # Command globals such as TERMINAL and BROWSER in variables.lua.
    grep -oP '^\s*(TERMINAL|BROWSER)\s*=\s*(APP\s*\.\.\s*)?"\K[^"]*' "$file"
    grep -q '\bnoctalia(' "$file" && echo noctalia
    ;;
  */noctalia/*.toml)
    grep -oP '^\s*(command|resume_command)\s*=\s*"\K(\\.|[^"\\])*' "$file"
    ;;
  */systemd/user/*.service)
    grep -oP '^ExecStart=\K.*' "$file"
    ;;
  esac
}

# Prints the program name of each simple command in a command line.
command_names() {
  local line=$1
  # Command substitutions run their own programs.
  grep -oP '\$\(\K[a-z][a-z0-9_.-]*' <<<"$line"
  # Split on shell control operators and take the first word of each segment.
  sed -E 's/\$\([^)]*\)//g; s/(&&|\|\||;|\||&)/\n/g' <<<"$line" |
    while read -r segment; do
      # shellcheck disable=SC2086
      set -- $segment
      while [[ ${1:-} == '!' || ${1:-} == uwsm-app || ${1:-} == '--' || ${1:-} == setsid || ${1:-} == env || ${1:-} =~ ^[A-Za-z_]+= ]]; do
        shift
      done
      [[ -n ${1:-} ]] && echo "$1"
    done
}

echo "== unresolvable commands"
missing=()
while IFS= read -r file; do
  while IFS= read -r line; do
    while IFS= read -r name; do
      name=${name//\"/}
      name=${name/#\~/$HOME}
      name=${name//\$HOME/$HOME}
      case $name in
      \$* | '[['* | '{'* | '}'* | if | then | fi | else | for | do | done | while | case | esac | '(' | ')' | sleep | activate) continue ;;
      esac
      if [[ $name == /* ]]; then
        [[ -x $name ]] || chezmoi source-path "$name" >/dev/null 2>&1 || missing+=("$file: $name")
      else
        PATH=$RESOLVE_PATH command -v "$name" >/dev/null 2>&1 || missing+=("$file: $name")
      fi
    done < <(command_names "$line")
  done < <(extract_commands "$file")
done < <(find "${paths[@]}" -type f \( -name '*.lua' -o -name '*.toml' -o -name '*.service' \) | sed "s#^#$SRC/#")

if ((${#missing[@]} > 0)); then
  printf '%s\n' "${missing[@]}" | sort -u
  fail "${#missing[@]} unresolvable command references"
fi

echo
if ((failures > 0)); then
  echo "RESULT: FAIL ($failures checks failed)"
  exit 1
fi
echo "RESULT: PASS"
