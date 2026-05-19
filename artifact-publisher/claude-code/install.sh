#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${CLAUDE_PROJECT_ROOT:-$(pwd)}"
PROJECT_TARGET="$PROJECT_ROOT/.claude"
USER_TARGET="${HOME}/.claude"

COMPONENT_NAMES=(
  "agents"
  "commands"
  "skills"
)

CHOSEN_COMPONENTS=()
INSTALL_TARGET=""

print_header() {
  cat <<'EOF'
========================================
Artifact Publisher (Claude Code) Installer
========================================
自动兼容：macOS / Ubuntu

组件说明：
  agents   — 8 个专属 agent（内容分析、IR 构建、渲染等）
  commands — 4 个斜杠命令（/explain /summarize /review /ultra-plan）
  skills   — 7 个知识技能包（设计系统、模式库、API 规范等）
EOF
}

print_component_menu() {
  cat <<'EOF'
可安装组件：
  1. agents   （8 个 agent 定义）
  2. commands （4 个斜杠命令）
  3. skills   （7 个知识技能包）

选择方式：
  - 输入单个编号，例如：2
  - 输入多个编号，例如：1 2 3
  - 输入 all 或直接回车：安装全部
EOF
}

normalize_selection() {
  local raw="$1"
  raw="${raw//,/ }"
  raw="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]')"
  printf '%s' "$raw"
}

choose_components() {
  local raw normalized token
  local -a selected=()

  while true; do
    print_component_menu
    read -r -p "请选择要安装的组件: " raw

    if [[ -z "${raw// }" || "$raw" == "all" ]]; then
      CHOSEN_COMPONENTS=("${COMPONENT_NAMES[@]}")
      return 0
    fi

    normalized="$(normalize_selection "$raw")"

    if [[ "$normalized" == "all" || "$normalized" == "full" ]]; then
      CHOSEN_COMPONENTS=("${COMPONENT_NAMES[@]}")
      return 0
    fi

    selected=()
    local valid=true
    for token in $normalized; do
      case "$token" in
        1|agents)   selected+=("agents") ;;
        2|commands) selected+=("commands") ;;
        3|skills)   selected+=("skills") ;;
        *)
          echo "无效输入：$token"
          valid=false
          break
          ;;
      esac
    done

    if [[ "$valid" == true ]] && ((${#selected[@]} > 0)); then
      CHOSEN_COMPONENTS=()
      for token in "${selected[@]}"; do
        case " ${CHOSEN_COMPONENTS[*]} " in
          *" $token "*) ;;
          *) CHOSEN_COMPONENTS+=("$token") ;;
        esac
      done
      return 0
    fi
  done
}

choose_level() {
  local raw
  cat <<EOF

安装级别：
  1. 项目级
     目标目录：启动安装器时所在目录下的 .claude/
     当前解析为：$PROJECT_TARGET
  2. 用户级
     目标目录：$USER_TARGET
  直接回车：默认选择 1（项目级）
EOF

  while true; do
    read -r -p "请选择安装级别 [1/2]: " raw
    case "$raw" in
      1|"") INSTALL_TARGET="$PROJECT_TARGET"; return 0 ;;
      2)    INSTALL_TARGET="$USER_TARGET"; return 0 ;;
      *)    echo "请输入 1 或 2。" ;;
    esac
  done
}

confirm_install() {
  local target="$1"
  shift
  local -a components=("$@")
  local raw

  echo
  echo "安装摘要："
  echo "  目标目录：$target"
  echo "  安装组件："
  for c in "${components[@]}"; do
    echo "    - $c"
  done
  echo "  若目标已存在同名文件或目录，将被覆盖。"
  echo "  直接回车：默认开始安装。"
  echo

  while true; do
    read -r -p "是否现在安装？[Y/n]: " raw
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

install_agents() {
  local target="$1"
  local dest="$target/agents"
  mkdir -p "$dest"
  for f in "$SCRIPT_DIR/agents/"*.md; do
    cp "$f" "$dest/"
    echo "已安装：agents/$(basename "$f") -> $dest/"
  done
}

install_commands() {
  local target="$1"
  local dest="$target/commands"
  mkdir -p "$dest"
  for f in "$SCRIPT_DIR/commands/"*.md; do
    cp "$f" "$dest/"
    echo "已安装：commands/$(basename "$f") -> $dest/"
  done
}

install_skills() {
  local target="$1"
  local dest="$target/skills"
  mkdir -p "$dest"
  for skill_dir in "$SCRIPT_DIR/skills/"*/; do
    local skill_name
    skill_name="$(basename "$skill_dir")"
    rm -rf "$dest/$skill_name"
    cp -R "$skill_dir" "$dest/$skill_name"
    echo "已安装：skills/$skill_name -> $dest/$skill_name"
  done
}

install_components() {
  local target="$1"
  shift
  local -a components=("$@")

  for c in "${components[@]}"; do
    case "$c" in
      agents)   install_agents "$target" ;;
      commands) install_commands "$target" ;;
      skills)   install_skills "$target" ;;
    esac
  done
}

main() {
  print_header
  choose_components
  choose_level
  confirm_install "$INSTALL_TARGET" "${CHOSEN_COMPONENTS[@]}"
  install_components "$INSTALL_TARGET" "${CHOSEN_COMPONENTS[@]}"
  echo
  echo "安装完成。"
  echo "重启 Claude Code 后即可使用 /explain、/summarize、/review、/ultra-plan 命令。"
}

main "$@"
