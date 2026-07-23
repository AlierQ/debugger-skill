---
name: debugger-skill
description: Universal AI-assisted debugging skill for systematic problem diagnosis and resolution. Covers error investigation, root cause analysis, log/stack trace triage, and fix design with mandatory verification. Use when encountering bugs, crashes, unexpected behavior, test failures, or any deviation between expected and actual program behavior. Language and platform agnostic.
license: MIT
compatibility: any
metadata:
  version: "1.0.0"
  keywords: [debugging, troubleshooting, root-cause-analysis, error-handling, bug-fix]
---

> ⚠️ **LOADING STRATEGY** — This skill uses layered loading to minimize context consumption. Load files progressively as the workflow demands:
>
> | Stage | Trigger | Load |
> |-------|---------|------|
> | 1. Activation | Problem signal detected | [`references/trigger-rules.md`](references/trigger-rules.md) |
> | 2. Workflow entry | Trigger confirmed, entering Phase 1 | [`references/five-phase-workflow.md`](references/five-phase-workflow.md) |
> | 3. Special scenario | Intermittent bug, performance, environment, multiple issues, or insufficient info | [`references/special-scenarios.md`](references/special-scenarios.md) |
> | 4. Reference | Unsure about flow execution | [`references/examples.md`](references/examples.md) |
>
> **Rules**:
> - Stage 1 is **mandatory** upon activation — always load `trigger-rules.md` first.
> - Stage 2 is **mandatory** before entering Phase 1 — you cannot execute workflow phases without it.
> - Stages 3 and 4 are **situational** — load only when the condition applies.
> - Load [`templates/debug-report.md`](templates/debug-report.md) at Phase 6 when producing the final report.

# Debugger Skill

A universal, model-agnostic debugging methodology for AI coding agents. Follows a disciplined six-phase workflow: context gathering → reproduction → root cause isolation → fix design → implementation → validation.

## Core Principles

1. **Investigate first, act second** — Never jump to fixes. Complete root cause analysis before touching code.
2. **Minimally invasive fixes** — Change only what's necessary. Avoid "while I'm here" refactoring.
3. **Closed-loop validation** — Every fix must be verified. An unverified fix is not a fix.
4. **Read-only by default** — Investigation phase reads code and logs only. Write code only after root cause is confirmed.
5. **Context first** — Prioritize structured context (stack traces, variable values, environment info) over descriptions alone.

## Quick Reference

```
┌─────────────────────────────────────────┐
│           DEBUGGER SKILL                 │
├─────────────────────────────────────────┤
│  1. Gather context (error, env, repro)  │
│  2. Reproduce the problem               │
│  3. Isolate root cause                  │
│  4. Design the fix                      │
│  5. Implement the fix                   │
│  6. Validate the fix                    │
├─────────────────────────────────────────┤
│  Investigate → Reproduce → Root Cause   │
│  → Design → Implement → Validate        │
└─────────────────────────────────────────┘
```

## Trigger Conditions

This skill activates on **problem signal detection**, not just explicit keywords. Three signal types trigger activation:

- **Type A — Explicit**: Direct help requests, error descriptions, pasted logs/stack traces
- **Type B — Implicit**: Descriptions implying expected ≠ actual (e.g., "should return X but returns Y", "used to work")
- **Type C — Contextual**: Code review findings, CI failures, monitoring alerts, dependency anomalies

See [references/trigger-rules.md](references/trigger-rules.md) for full detection logic and decision flow.

## Six-Phase Workflow

Detailed procedures for each phase are in [`references/five-phase-workflow.md`](references/five-phase-workflow.md). Load that file before executing any phase. Quick roadmap:

| Phase | Goal | Deliverable |
|-------|------|-------------|
| 1. Context Gathering | Collect error, env, repro steps, recent changes | Complete problem snapshot |
| 2. Reproduce | Confirm the problem is real | Reproduction confirmation + steps |
| 3. Isolate Root Cause | Find true source, not symptom | Root cause type + location |
| 4. Design Fix | Minimal, safest, verifiable fix | Fix strategy + risk assessment |
| 5. Implement | Execute the fix precisely | Code diff |
| 6. Validate | Confirm fix works, no regressions | Validation results |

## Output Template

After every debugging session, output a structured report using the template in [`templates/debug-report.md`](templates/debug-report.md).

## Anti-Patterns (Forbidden)

| ❌ Anti-Pattern | ✅ Correct |
|---|---|
| Jump to fix on seeing error | Complete Phase 3 root cause analysis first |
| Large-scale refactoring "while at it" | Minimal change; refactor separately |
| Skip verification | Mandatory Phase 6 validation |
| Ignore edge cases | Analyze and handle related boundaries |
| No record of fix | Use the debug report template |
| Overconfidence | Stay skeptical; let verification speak |
| Confuse symptom with root cause | Ask "why" until reaching source |
| Fix multiple issues in one batch | Atomic fixes, validate individually |

## Special Scenarios

- **Insufficient information**: List top 3 likely causes, specify what's needed, provide diagnostic commands
- **Intermittent bugs**: Add observability (logging/monitoring), analyze race conditions, provide defensive fix
- **Performance issues**: Profile to identify bottleneck type (CPU/memory/IO/network), optimize algorithmically first
- **Environment/dependency issues**: Check version compatibility, verify config, test in clean environment
- **Multiple simultaneous issues**: Prioritize by severity (crash > functional > warning > optimization), solve atomically

See [references/special-scenarios.md](references/special-scenarios.md) for detailed handling.

## Skill Collaboration

This skill operates independently and never requires other skills to function. If your platform provides complementary skills, they can optionally enhance the workflow:

| Scenario | If available, consider | Mode |
|----------|------------------------|------|
| Writing tests during Phase 6 | A testing / QA skill | Delegate |
| Architecture changes needed post-fix | A refactoring skill | Sequential |
| Post-fix code review | A code review skill | Parallel |
| P0/P1 production incidents | An incident response skill | Escalate |
| Database changes needed | A database migration skill | Sequential |
| Security vulnerability fix | A security skill | Joint |

Principles: debugger-skill owns the six-phase flow, never blocks on unavailable collaborators, and aggregates all results into the debug report.

## References

- [Trigger Rules — Full Detection Logic](references/trigger-rules.md)
- [Five-Phase Workflow — Detailed Procedures](references/five-phase-workflow.md)
- [Special Scenarios — Handling Edge Cases](references/special-scenarios.md)
- [Examples — Annotated Walkthroughs](references/examples.md)
