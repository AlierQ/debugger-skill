#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="debugger-skill"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_SRC="$SCRIPT_DIR"

# 自动检测 agent 工具的 skills 目录（按优先级）
detect_skills_dir() {
  # pi coding agent
  if [ -d "$HOME/.pi/agent/skills" ]; then
    echo "$HOME/.pi/agent/skills"
    return
  fi
  # Claude Code
  if [ -d "$HOME/.claude/skills" ]; then
    echo "$HOME/.claude/skills"
    return
  fi
  # 通用 Agent Skills 标准目录
  if [ -d "$HOME/.agents/skills" ]; then
    echo "$HOME/.agents/skills"
    return
  fi
  # 都未检测到，使用通用标准目录
  echo "$HOME/.agents/skills"
}

TARGET_DIR="$(detect_skills_dir)/$SKILL_NAME"

echo "📦 安装 debugger-skill ..."
echo "   目标: $TARGET_DIR"

if [ -d "$TARGET_DIR" ]; then
  echo "   ⚠️  已存在，正在覆盖..."
  rm -rf "$TARGET_DIR"
fi

mkdir -p "$(dirname "$TARGET_DIR")"
cp -r "$SKILL_SRC" "$TARGET_DIR"

# 清理不需要安装到 skills 目录的文件
rm -rf "$TARGET_DIR/.git" "$TARGET_DIR/.gitignore" "$TARGET_DIR/README.md" "$TARGET_DIR/LICENSE" "$TARGET_DIR/package.json" "$TARGET_DIR/install.sh" 2>/dev/null || true

echo "✅ 安装完成！在会话中输入 /skill:$SKILL_NAME 或直接描述 bug 即可激活。"
