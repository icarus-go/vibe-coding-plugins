#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$SCRIPT_DIR/skills"
PROJECT_ROOT="${CODEX_PROJECT_ROOT:-$(pwd)}"
PROJECT_TARGET="$PROJECT_ROOT/.codex/skills"
USER_TARGET="${CODEX_HOME:-$HOME/.codex}/skills"

SKILL_NAMES=(
  "study-coach"
  "learning-plan"
  "exercise-generator"
  "practice-breakdown"
)

CHOSEN_SKILLS=()
INSTALL_TARGET=""

print_header() {
  cat <<'EOF'
========================================
Codex Coach Skills Installer
========================================
EOF
}

print_skill_menu() {
  cat <<'EOF'
可安装技能：
  1. study-coach
  2. learning-plan
  3. exercise-generator
  4. practice-breakdown

选择方式：
  - 输入单个编号，例如：1
  - 输入多个编号，例如：1 3 4
  - 输入 all 或 full：安装全部
  - 直接回车：默认安装全部
EOF
}

normalize_selection() {
  local raw="$1"
  raw="${raw//,/ }"
  raw="$(printf '%s' "$raw" | tr '[:upper:]' '[:lower:]')"
  printf '%s' "$raw"
}

choose_skills() {
  local raw normalized token
  local -a selected=()

  while true; do
    print_skill_menu
    read -r -p "请选择要安装的技能: " raw

    if [[ -z "${raw// }" ]]; then
      CHOSEN_SKILLS=("${SKILL_NAMES[@]}")
      return 0
    fi

    normalized="$(normalize_selection "$raw")"

    if [[ "$normalized" == "all" || "$normalized" == "full" ]]; then
      CHOSEN_SKILLS=("${SKILL_NAMES[@]}")
      return 0
    fi

    selected=()
    for token in $normalized; do
      case "$token" in
        1) selected+=("study-coach") ;;
        2) selected+=("learning-plan") ;;
        3) selected+=("exercise-generator") ;;
        4) selected+=("practice-breakdown") ;;
        *)
          echo "无效输入：$token"
          selected=()
          break
          ;;
      esac
    done

    if ((${#selected[@]} > 0)); then
      CHOSEN_SKILLS=()
      for token in "${selected[@]}"; do
        case " ${CHOSEN_SKILLS[*]} " in
          *" $token "*) ;;
          *) CHOSEN_SKILLS+=("$token") ;;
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
     目标目录：启动安装器时所在目录下的 .codex/skills
     当前解析为：$PROJECT_TARGET
  2. 用户级
     目标目录：$USER_TARGET
  直接回车：默认选择 1（项目级）
EOF

  while true; do
    read -r -p "请选择安装级别 [1/2]: " raw
    case "$raw" in
      1|"") INSTALL_TARGET="$PROJECT_TARGET"; return 0 ;;
      2) INSTALL_TARGET="$USER_TARGET"; return 0 ;;
      *) echo "请输入 1 或 2。" ;;
    esac
  done
}

confirm_install() {
  local target="$1"
  shift
  local -a skills=("$@")
  local raw

  echo
  echo "安装摘要："
  echo "  目标目录：$target"
  echo "  技能列表："
  for skill in "${skills[@]}"; do
    echo "    - $skill"
  done
  echo "  若目标已存在同名目录，将被覆盖。"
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

install_skills() {
  local target="$1"
  shift
  local -a skills=("$@")
  local skill

  mkdir -p "$target"

  for skill in "${skills[@]}"; do
    rm -rf "$target/$skill"
    cp -R "$SKILLS_DIR/$skill" "$target/"
    echo "已安装：$skill -> $target/$skill"
  done
}

main() {
  print_header
  choose_skills
  choose_level
  confirm_install "$INSTALL_TARGET" "${CHOSEN_SKILLS[@]}"
  install_skills "$INSTALL_TARGET" "${CHOSEN_SKILLS[@]}"
  echo
  echo "安装完成。"
}

main "$@"
