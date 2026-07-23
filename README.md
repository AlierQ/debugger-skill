# Debugger Skill

[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-compatible-6e47ff)](https://agentskills.io)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](SKILL.md)

A universal, model-agnostic debugging methodology for AI coding agents. Provides a disciplined five-phase workflow that prevents the most common AI debugging failure mode: jumping to fixes without understanding the root cause.

## Why This Skill?

AI coding agents are powerful but often rush to patch symptoms rather than diagnose problems. This skill enforces:

- **Systematic workflow**: Context → Reproduce → Root Cause → Fix → Validate
- **Root cause focus**: Never fix without understanding *why*
- **Anti-pattern prevention**: Built-in guardrails against common debugging mistakes
- **Structured output**: Consistent debug reports for traceability

## Installation

### Ask your AI assistant

Copy the line below and send it to your AI coding agent:

> Install debugger-skill from https://github.com/AlierQ/debugger-skill

### Manual

```bash
# pi
git clone https://github.com/AlierQ/debugger-skill ~/.pi/agent/skills/debugger-skill

# Claude Code
git clone https://github.com/AlierQ/debugger-skill ~/.claude/skills/debugger-skill

# Codex / Codex CLI
git clone https://github.com/AlierQ/debugger-skill ~/.codex/skills/debugger-skill

# Global (Agent Skills standard)
git clone https://github.com/AlierQ/debugger-skill ~/.agents/skills/debugger-skill
```

Once installed, describe a bug in any session to activate (or use `/skill:debugger-skill`).

## Project Structure

```
debugger-skill/
├── SKILL.md                          # Main skill file (Agent Skills standard)
├── README.md                         # You are here
├── LICENSE                           # MIT
├── .gitignore
├── references/                       # On-demand reference docs
│   ├── trigger-rules.md              # Full signal detection logic
│   ├── five-phase-workflow.md        # Detailed phase procedures
│   ├── special-scenarios.md          # Edge case handling
│   └── examples.md                   # Annotated walkthroughs
└── templates/
    └── debug-report.md               # Debug report output template
```

## How It Works

### Trigger Logic

The skill activates on **problem signal detection** — not just explicit "debug" keywords:

| Signal Type | Example |
|-------------|---------|
| **Explicit** | "Help me debug", pasted stack trace, "Why is this crashing?" |
| **Implicit** | "It should return X but returns Y", "Worked yesterday, broken today" |
| **Contextual** | CI test failures, code review findings, monitoring alerts |

### Five-Phase Workflow

```
┌─────────────────────────────────────────────────────┐
│  0. CONTEXT  →  1. REPRODUCE  →  2. ROOT CAUSE     │
│  Error, env,     Confirm the      Isolate true       │
│  repro steps,    problem is       source (not        │
│  recent changes  real             symptoms)          │
│                                                      │
│  5. VALIDATE  ←  4. IMPLEMENT  ←  3. DESIGN         │
│  Verify fix,     Execute fix       Minimal, safe,    │
│  check for       precisely         verifiable fix    │
│  regressions                                         │
└─────────────────────────────────────────────────────┘
```

### Core Principles

1. **Investigate first, act second** — Root cause before code changes
2. **Minimally invasive** — Fix only what's broken, skip "while I'm here" refactoring
3. **Closed-loop validation** — Every fix must be verified
4. **Read-only by default** — Read during investigation, write only after root cause confirmed
5. **Context first** — Structured diagnostics over vague descriptions

## Usage Examples

### Runtime Error

```
User: "TypeError: Cannot read property 'name' of undefined at userController.js:45"

Agent: [auto-activates debugger-skill]
       Phase 0: Gathers full stack trace, checks file
       Phase 1: Confirms req.user is undefined at line 45
       Phase 2: Traces to missing auth middleware
       Phase 3: Designs null guard + middleware fix
       Phase 4: Implements changes
       Phase 5: Tests with unauthenticated request → 401 instead of 500
       Output: Structured debug report
```

### Logic Error

```
User: "Sort output is ascending but I need descending"

Agent: [auto-activates]
       Phase 2: Identifies wrong comparison direction
       Phase 4: Flips a - b to b - a
       Phase 5: Tests with multiple inputs, edge cases
```

See [references/examples.md](references/examples.md) for more annotated walkthroughs.

## Compatibility

- **Agent harnesses**: Any compliant with [Agent Skills spec](https://agentskills.io)
- **Languages**: Language-agnostic — works with any programming language
- **Platforms**: Model-agnostic — works with any LLM
- **Dependencies**: None — pure methodology, no external tools required

## Contributing

Contributions welcome! Areas of interest:

- Additional special scenario handlers
- Language-specific diagnostic command references
- Integration guides for specific agent harnesses
- More annotated examples

Please follow the existing structure: core methodology in `SKILL.md`, detailed procedures in `references/`.

## License

MIT — see [LICENSE](LICENSE) for details.

---

## 中文说明

### 概述

Debugger Skill 是一个通用的、与模型无关的 AI 调试方法论。它为 AI coding agent 提供了一套严谨的五阶段调试流程，旨在解决 AI 辅助调试中最常见的失败模式：**没搞清楚根因就直接上手改代码**。

### 为什么需要这个 Skill？

AI 编程助手虽然强大，但常常急于修补症状而非诊断病因。本 skill 强制推行：

- **系统化流程**：收集上下文 → 复现 → 根因隔离 → 设计修复 → 验证
- **根因驱动**：不理解"为什么"绝不修改代码
- **反模式预防**：内置常见调试误区的防护规则
- **结构化输出**：统一的调试报告模板，便于追溯

### 安装

#### 让 AI 助手帮你安装

复制下面这句话，发给你的 AI 编程助手：

> 帮我安装 debugger-skill：https://github.com/AlierQ/debugger-skill

#### 手动安装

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

### 工程结构

```
debugger-skill/
├── SKILL.md                          # 核心 skill 文件（Agent Skills 标准）
├── README.md                         # 项目文档（中/英双语）
├── LICENSE                           # MIT 许可证
├── .gitignore
├── references/                       # 按需加载的参考文档
│   ├── trigger-rules.md              # 触发规则完整逻辑
│   ├── five-phase-workflow.md        # 五阶段流程详解
│   ├── special-scenarios.md          # 特殊场景处理指南
│   └── examples.md                   # 带注释的实战示例
└── templates/
    └── debug-report.md               # 调试报告输出模板
```

### 工作原理

#### 触发机制

本 skill 基于**问题信号检测**激活，而非仅依赖显式的"debug"关键词：

| 信号类型 | 说明 | 示例 |
|---------|------|------|
| **A 类 — 显式信号** | 用户明确求助 | "帮我 debug"、粘贴了 stack trace、"为什么崩溃了？" |
| **B 类 — 隐式信号** | 描述暗示预期 ≠ 实际 | "应该返回 X 但返回了 Y"、"昨天好好的今天不行了" |
| **C 类 — 上下文信号** | 环境/上下文检测 | CI 测试失败、代码审查发现问题、监控告警 |

#### 五阶段流程

```
┌─────────────────────────────────────────────────────┐
│  0. 收集上下文 →  1. 复现问题  →  2. 隔离根因       │
│  错误/环境/复现     确认问题          找到问题本质    │
│  步骤/近期变更      真实存在          （非表面症状）   │
│                                                      │
│  5. 验证修复   ←  4. 实施修复  ←  3. 设计修复       │
│  确认有效、        严格按方案        最小、安全、     │
│  检查回归          执行修改          可验证的方案     │
└─────────────────────────────────────────────────────┘
```

#### 五大核心原则

1. **先调查，后动手** — 完成根因分析后再改代码
2. **最小侵入修复** — 只修坏的，不"顺便重构"
3. **验证闭环** — 每个修复必须验证，未验证的修复等于没修
4. **默认只读** — 调查阶段只读代码，根因确认后才动手
5. **上下文优先** — 结构化诊断信息优于模糊描述

### 使用示例

#### 运行时错误

```
用户："TypeError: Cannot read property 'name' of undefined，userController.js:45"

Agent：[自动激活 debugger-skill]
       Phase 0：收集完整 stack trace，检查文件
       Phase 1：确认第 45 行 req.user 为 undefined
       Phase 2：追溯至认证中间件未正确挂载
       Phase 3：设计空值守卫 + 修复中间件配置
       Phase 4：实施修改
       Phase 5：未登录请求返回 401 而非 500
       输出：结构化调试报告
```

#### 逻辑错误

```
用户："排序结果错了，输入 [3,1,4,1,5] 输出 [1,1,3,4,5]，但我要降序"

Agent：[自动激活]
       Phase 2：定位比较函数方向反了
       Phase 4：将 a - b 改为 b - a
       Phase 5：多种输入验证，边界测试
```

更多示例见 [references/examples.md](references/examples.md)。

### 特殊场景处理

| 场景 | 策略 |
|------|------|
| 信息不足 | 列出最可能的 3 个原因 + 需要补充的信息 + 诊断命令 |
| 偶发 bug | 增加可观测性（日志）、分析竞态条件、提供防御性修复 |
| 性能问题 | 定位瓶颈类型（CPU/内存/IO/网络），优先算法优化 |
| 依赖/环境问题 | 检查版本兼容、验证配置、干净环境复现 |
| 多个问题并存 | 按严重程度排序，原子化逐个解决 |

详见 [references/special-scenarios.md](references/special-scenarios.md)。

### 反模式清单

| ❌ 禁止 | ✅ 正确做法 |
|---------|------------|
| 看到报错直接改 | 先完成 Phase 2 根因分析 |
| "顺便"大面积重构 | 最小改动，修完再谈重构 |
| 改完不验证 | 必须执行 Phase 5 验证 |
| 忽略边界情况 | 分析并处理相关边界 |
| 不记录修复过程 | 按模板输出调试报告 |
| 过度自信 | 用验证说话，保持怀疑 |
| 混淆症状和根因 | 追问"为什么"直到找到源头 |
| 一次改多个问题 | 原子化修复，逐个验证 |

### 兼容性

- **Agent 工具**：任何兼容 [Agent Skills 标准](https://agentskills.io) 的工具
- **编程语言**：语言无关，适用于任何编程语言
- **AI 模型**：模型无关，适用于任何 LLM
- **外部依赖**：零依赖，纯方法论，无需安装任何工具

### 贡献指南

欢迎贡献！感兴趣的领域：

- 更多特殊场景处理方案
- 各语言的诊断命令参考
- 特定 agent 工具的集成指南
- 更多带注释的实战示例

请遵循现有结构：核心方法论在 `SKILL.md`，详细流程在 `references/`。

### 许可证

MIT — 详见 [LICENSE](LICENSE)。
