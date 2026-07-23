# Debugger Skill

[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-compatible-6e47ff)](https://agentskills.io)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](SKILL.md)

> 🌐 [English](README.md) | [中文](README.zh-CN.md)

一个通用的、与模型无关的 AI 调试方法论。提供一套严谨的六阶段调试流程，旨在解决 AI 辅助调试中最常见的失败模式：**没搞清楚根因就直接上手改代码**。

## 为什么需要这个 Skill？

AI 编程助手虽然强大，但常常急于修补症状而非诊断病因。本 skill 强制推行：

- **系统化流程**：收集上下文 → 复现 → 根因隔离 → 设计修复 → 验证
- **根因驱动**：不理解"为什么"绝不修改代码
- **反模式预防**：内置常见调试误区的防护规则
- **结构化输出**：统一的调试报告模板，便于追溯

完整方法论、工作流详情及反模式手册见 [`SKILL.md`](SKILL.md)。

## 安装

### 让 AI 助手帮你安装

复制下面这句话，发给你的 AI 编程助手：

> 帮我安装 debugger-skill：https://github.com/AlierQ/debugger-skill

### 手动安装

```bash
# pi
git clone https://github.com/AlierQ/debugger-skill ~/.pi/agent/skills/debugger-skill

# Claude Code
git clone https://github.com/AlierQ/debugger-skill ~/.claude/skills/debugger-skill

# Codex / Codex CLI
git clone https://github.com/AlierQ/debugger-skill ~/.codex/skills/debugger-skill

# 全局（Agent Skills 标准）
git clone https://github.com/AlierQ/debugger-skill ~/.agents/skills/debugger-skill
```

安装后直接在会话中描述 bug 即可激活（或手动调用 `/skill:debugger-skill`）。

## 工程结构

```
debugger-skill/
├── SKILL.md                          # 核心 skill 文件（Agent Skills 标准）
├── README.md                         # 英文项目文档
├── README.zh-CN.md                   # 中文项目文档
├── CHANGELOG.md                      # 版本历史
├── LICENSE                           # MIT 许可证
├── .gitignore
├── references/                       # 按需加载的参考文档
│   ├── trigger-rules.md              # 触发规则完整逻辑
│   ├── five-phase-workflow.md        # 六阶段流程详解
│   ├── special-scenarios.md          # 特殊场景处理指南
│   └── examples.md                   # 带注释的实战示例
└── templates/
    └── debug-report.md               # 调试报告输出模板
```

## 兼容性

- **Agent 工具**：任何兼容 [Agent Skills 标准](https://agentskills.io) 的工具
- **编程语言**：语言无关，适用于任何编程语言
- **AI 模型**：模型无关，适用于任何 LLM
- **外部依赖**：零依赖，纯方法论。诊断工具建议随场景指南提供，非必需。

## 贡献指南

欢迎贡献！感兴趣的领域：

- 更多特殊场景处理方案
- 各语言的诊断命令参考
- 特定 agent 工具的集成指南
- 更多带注释的实战示例

请遵循现有结构：核心方法论在 [`SKILL.md`](SKILL.md)，详细流程在 `references/`。

## 许可证

MIT — 详见 [LICENSE](LICENSE)。
