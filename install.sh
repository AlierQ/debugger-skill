#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="debugger-skill"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_SRC="$SCRIPT_DIR"

# ── ANSI 控制码 ──────────────────────────────────
C_RESET=$'\033[0m'
C_BOLD=$'\033[1m'
C_DIM=$'\033[2m'
C_BLUE=$'\033[34m'
C_GREEN=$'\033[32m'
C_YELLOW=$'\033[33m'
C_RED=$'\033[31m'
C_CYAN=$'\033[36m'
HIDE_CURSOR=$'\033[?25l'
SHOW_CURSOR=$'\033[?25h'

# ── 已知 Agent 定义 ──────────────────────────────
KNOWN_AGENTS=(
  "pi|$HOME/.pi|agent/skills|pi"
  "Claude Code|$HOME/.claude|skills|claude"
  "OpenAI Codex|$HOME/.codex|skills|codex"
  "Amazon Q|$HOME/.amazonq|skills|q"
  "Cursor|$HOME/.cursor|skills|cursor"
  "Windsurf|$HOME/.windsurf|skills|windsurf"
  "Gemini CLI|$HOME/.gemini|skills|gemini"
  "GitHub Copilot|$HOME/.copilot|skills|copilot"
)

GLOBAL_SKILLS_DIR="$HOME/.agents/skills"

# ── 数据结构 ─────────────────────────────────────
# 所有可选项 (并行的数组)
OPT_LABELS=()       # 显示名称
OPT_PATHS=()        # skills 目录路径
OPT_SELECTED=()     # 0/1
OPT_COUNT=0

# ── 检测 agent ───────────────────────────────────
detect_agents() {
  for entry in "${KNOWN_AGENTS[@]}"; do
    IFS='|' read -r label config_dir skills_subpath cli_cmd <<< "$entry"

    local found=false
    command -v "$cli_cmd" &>/dev/null && found=true
    [ -d "$config_dir" ] && found=true

    if $found; then
      local skills_dir="$config_dir/$skills_subpath"

      OPT_LABELS+=("$label")
      OPT_PATHS+=("$skills_dir")
      OPT_SELECTED+=(1)   # 默认选中所有检测到的
      ((OPT_COUNT++))
    fi
  done

  # 全局选项
  OPT_LABELS+=("Global (Agent Skills standard)")
  OPT_PATHS+=("$GLOBAL_SKILLS_DIR")
  OPT_SELECTED+=(0)
  ((OPT_COUNT++))
}

# ── 渲染菜单 ─────────────────────────────────────
render() {
  local cursor=$1

  # 后续渲染：回到菜单第一行重新绘制
  # 菜单结构 = 1(空行) + 1(标题) + 1(空行) + OPT_COUNT + 1(空行) + 1(底部) = OPT_COUNT + 5
  if [ "${_RENDERED:-0}" -eq 1 ]; then
    printf "\033[%dA" "$((OPT_COUNT + 5))" >&2
  else
    _RENDERED=1
  fi

  echo >&2
  printf "${C_BOLD}${C_BLUE}%s${C_RESET}\n" "  Select install targets (space=toggle, enter=confirm)" >&2
  echo >&2

  for i in $(seq 0 $((OPT_COUNT - 1))); do
    local icon=" "

    if [ "${OPT_SELECTED[$i]}" -eq 1 ]; then
      icon="[■]"
    else
      icon="[ ]"
    fi

    if [ "$i" -eq "$cursor" ]; then
      printf "${C_CYAN} > %s %s${C_RESET}\n" "$icon" "${OPT_LABELS[$i]}" >&2
    else
      printf "   %s ${C_DIM}%s${C_RESET}\n" "$icon" "${OPT_LABELS[$i]}" >&2
    fi
  done

  echo >&2
  printf "  ${C_DIM}%d target(s) selected${C_RESET}\n" "$(count_selected)" >&2
}

# ── 计算已选数量 ─────────────────────────────────
count_selected() {
  local count=0
  for s in "${OPT_SELECTED[@]}"; do
    ((count += s))
  done
  echo "$count"
}

# ── 交互式选择循环 ───────────────────────────────
run_selector() {
  local cursor=0

  # 隐藏光标
  printf "%s" "$HIDE_CURSOR" >&2
  trap 'printf "%s" "$SHOW_CURSOR" >&2' EXIT

  # 首次渲染
  render "$cursor"

  while IFS= read -r -s -n 1 key; do
    case "$key" in
      $'\033')
        # 转义序列：终端原子发送，顺序读取不阻塞
        read -r -s -n 1 bracket
        if [ "$bracket" = "[" ]; then
          read -r -s -n 1 direction
          case "$direction" in
            'A') cursor=$(( (cursor - 1 + OPT_COUNT) % OPT_COUNT )) ;; # up
            'B') cursor=$(( (cursor + 1) % OPT_COUNT )) ;;             # down
          esac
        fi
        ;;
      ' ') # 空格切换
        OPT_SELECTED[$cursor]=$((1 - OPT_SELECTED[$cursor]))
        ;;
      '') # 回车确认
        # 如果用户一个都没选，默认全选
        if [ "$(count_selected)" -eq 0 ]; then
          for i in $(seq 0 $((OPT_COUNT - 1))); do
            OPT_SELECTED[$i]=1
          done
        fi
        echo >&2
        return
        ;;
      'q'|'Q'|$'\e') # Q / Esc 退出
        printf "%s" "$SHOW_CURSOR" >&2
        echo >&2
        echo "Cancelled."
        exit 0
        ;;
    esac
    render "$cursor"
  done
}

# ── 安装到指定目录 ───────────────────────────────
install_to() {
  local target_base="$1"
  local target_dir="$target_base/$SKILL_NAME"

  printf "  ${C_BLUE}->${C_RESET} %s ... " "$target_dir"

  mkdir -p "$target_base"

  if [ -d "$target_dir" ]; then
    rm -rf "$target_dir"
  fi

  cp -r "$SKILL_SRC" "$target_dir"

  rm -rf \
    "$target_dir/.git" \
    "$target_dir/.gitignore" \
    "$target_dir/README.md" \
    "$target_dir/LICENSE" \
    "$target_dir/package.json" \
    "$target_dir/install.sh" \
    2>/dev/null || true

  printf "${C_GREEN}done${C_RESET}\n"
}

# ── 主流程 ───────────────────────────────────────
main() {
  local mode="interactive"  # interactive | yes | self

  case "${1:-}" in
    --yes|-y)  mode="yes" ;;
    --self|-s) mode="self" ;;
  esac

  # 检测
  detect_agents

  # 如果只有一个选项（全局），直接安装
  if [ "$OPT_COUNT" -le 1 ]; then
    echo "No agents detected, installing to global directory."
    install_to "$GLOBAL_SKILLS_DIR"
    echo ""
    echo "Done. Use /skill:${SKILL_NAME} or describe a bug to activate."
    exit 0
  fi

  if [ "$mode" = "self" ]; then
    # 自动检测当前 agent：通过父进程链查找已知 CLI 命令
    local self_label=""
    local parent=$(ps -o comm= -p $PPID 2>/dev/null || true)

    # 沿进程树向上查找匹配的 agent
    local pid=$PPID
    while [ "$pid" -gt 1 ] 2>/dev/null; do
      local cmd=$(ps -o comm= -p "$pid" 2>/dev/null || true)
      for entry in "${KNOWN_AGENTS[@]}"; do
        IFS='|' read -r label _ _ cli_cmd <<< "$entry"
        if [[ "$cmd" == *"$cli_cmd"* ]]; then
          self_label="$label"
          break 2
        fi
      done
      pid=$(ps -o ppid= -p "$pid" 2>/dev/null || true)
    done

    if [ -n "$self_label" ]; then
      echo "Detected agent: $self_label"
      echo ""
      for i in $(seq 0 $((OPT_COUNT - 1))); do
        if [ "${OPT_LABELS[$i]}" = "$self_label" ]; then
          OPT_SELECTED[$i]=1
        else
          OPT_SELECTED[$i]=0
        fi
      done
    else
      # 回退：如果检测不到，用 --yes 装全部
      echo "Could not detect current agent, installing to all."
      for i in $(seq 0 $((OPT_COUNT - 1))); do
        OPT_SELECTED[$i]=1
      done
    fi
  elif [ "$mode" = "yes" ]; then
    echo "Debugger Skill Installer (auto mode)"
    echo ""
    for i in $(seq 0 $((OPT_COUNT - 1))); do
      OPT_SELECTED[$i]=1
    done
  else
    # 交互选择
    printf "${C_BOLD}Debugger Skill Installer${C_RESET}\n"
    run_selector
  fi

  # 执行安装
  echo ""
  echo "Installing..."

  local installed=0
  for i in $(seq 0 $((OPT_COUNT - 1))); do
    if [ "${OPT_SELECTED[$i]}" -eq 1 ]; then
      install_to "${OPT_PATHS[$i]}"
      ((installed++))
    fi
  done

  # 完成
  echo ""
  printf "${C_GREEN}${C_BOLD}Installed to %d location(s).${C_RESET}\n" "$installed"
  echo ""
  echo "  Use /skill:${SKILL_NAME} or describe a bug to activate."
  echo ""
}

main "$@"
