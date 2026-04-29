#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INVOCATION_DIR="$(pwd)"

PLUGIN_NAMES=()
TOOL_NAMES=()
SELECTED_OPTION=""

print_header() {
  cat <<'EOF'
========================================
Vibe Coding Plugins Installer
========================================
自动兼容：macOS / Ubuntu
EOF
}

normalize_selection() {
  local raw="$1"
  raw="${raw//,/ }"
  raw="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]')"
  printf '%s' "$raw"
}

discover_plugins() {
  local path name
  PLUGIN_NAMES=()

  for path in "$SCRIPT_DIR"/*; do
    [[ -d "$path" ]] || continue
    name="$(basename "$path")"
    [[ "$name" == .* ]] && continue
    PLUGIN_NAMES+=("$name")
  done

  if ((${#PLUGIN_NAMES[@]} == 0)); then
    echo "未发现可安装的 plugins。"
    exit 1
  fi
}

discover_tools() {
  local plugin="$1"
  local path name
  TOOL_NAMES=()

  for path in "$SCRIPT_DIR/$plugin"/*; do
    [[ -d "$path" ]] || continue
    [[ -f "$path/install.sh" ]] || continue
    name="$(basename "$path")"
    TOOL_NAMES+=("$name")
  done

  if ((${#TOOL_NAMES[@]} == 0)); then
    echo "plugin '$plugin' 下未发现可执行安装器。"
    exit 1
  fi
}

choose_from_list() {
  local prompt="$1"
  shift
  local -a options=("$@")
  local raw normalized token

  while true; do
    echo
    printf '%s\n' "$prompt"
    for i in "${!options[@]}"; do
      printf '  %d. %s\n' "$((i + 1))" "${options[$i]}"
    done
    cat <<'EOF'

选择方式：
  - 输入单个编号，例如：1
  - 输入列表中的名称
  - 直接回车：取消安装
EOF

    read -r -p "请输入选择: " raw
    if [[ -z "${raw// }" ]]; then
      echo "已取消安装。"
      exit 0
    fi

    normalized="$(normalize_selection "$raw")"
    for i in "${!options[@]}"; do
      token="$(normalize_selection "${options[$i]}")"
      if [[ "$normalized" == "$token" || "$normalized" == "$((i + 1))" ]]; then
        SELECTED_OPTION="${options[$i]}"
        return 0
      fi
    done

    echo "无效输入：$raw"
  done
}

confirm_delegate() {
  local plugin="$1"
  local tool="$2"
  local installer="$3"
  local raw

  echo
  echo "安装摘要："
  echo "  Plugin：$plugin"
  echo "  Tool：$tool"
  echo "  安装器：$installer"
  echo "  后续将进入对应工具的交互式安装流程。"
  echo "  直接回车：默认继续。"
  echo

  while true; do
    read -r -p "是否继续？[Y/n]: " raw
    case "$raw" in
      y|Y|yes|YES|"") return 0 ;;
      n|N|no|NO)
        echo "已取消安装。"
        exit 0
        ;;
      *)
        echo "请输入 y 或 n。"
        ;;
    esac
  done
}

run_installer() {
  local plugin="$1"
  local tool="$2"
  local installer="$SCRIPT_DIR/$plugin/$tool/install.sh"

  if [[ ! -f "$installer" ]]; then
    echo "未找到安装器：$installer"
    exit 1
  fi

  confirm_delegate "$plugin" "$tool" "$installer"
  (
    cd "$SCRIPT_DIR/$plugin/$tool"
    CODEX_PROJECT_ROOT="$INVOCATION_DIR" bash "$installer"
  )
}

main() {
  local plugin tool

  print_header
  discover_plugins
  choose_from_list "请选择要安装的 plugin：" "${PLUGIN_NAMES[@]}"
  plugin="$SELECTED_OPTION"
  discover_tools "$plugin"
  choose_from_list "请选择要安装的工具：" "${TOOL_NAMES[@]}"
  tool="$SELECTED_OPTION"
  run_installer "$plugin" "$tool"
}

main "$@"
