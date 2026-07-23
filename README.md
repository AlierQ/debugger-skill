# Debugger Skill

[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-compatible-6e47ff)](https://agentskills.io)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](SKILL.md)

> 🌐 [English](README.md) | [中文](README.zh-CN.md)

A universal, model-agnostic debugging methodology for AI coding agents. Provides a disciplined six-phase workflow that prevents the most common AI debugging failure mode: jumping to fixes without understanding the root cause.

## Why This Skill?

AI coding agents are powerful but often rush to patch symptoms rather than diagnose problems. This skill enforces:

- **Systematic workflow**: Context → Reproduce → Root Cause → Fix → Validate
- **Root cause focus**: Never fix without understanding *why*
- **Anti-pattern prevention**: Built-in guardrails against common debugging mistakes
- **Structured output**: Consistent debug reports for traceability

See [`SKILL.md`](SKILL.md) for the full methodology, workflow details, and anti-pattern reference.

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
├── README.md                         # English README
├── README.zh-CN.md                   # Chinese README
├── CHANGELOG.md                      # Version history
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

## Compatibility

- **Agent harnesses**: Any compliant with [Agent Skills spec](https://agentskills.io)
- **Languages**: Language-agnostic — works with any programming language
- **Platforms**: Model-agnostic — works with any LLM
- **Dependencies**: None — pure methodology. Diagnostic tool suggestions are provided contextually in scenario guides, not required.

## Contributing

Contributions welcome! Areas of interest:

- Additional special scenario handlers
- Language-specific diagnostic command references
- Integration guides for specific agent harnesses
- More annotated examples

Please follow the existing structure: core methodology in [`SKILL.md`](SKILL.md), detailed procedures in `references/`.

## License

MIT — see [LICENSE](LICENSE) for details.
