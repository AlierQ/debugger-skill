---
name: debugger-skill
description: Universal AI-assisted debugging skill for systematic problem diagnosis and resolution. Covers error investigation, root cause analysis, log/stack trace triage, and fix design with mandatory verification. Use when encountering bugs, crashes, unexpected behavior, test failures, or any deviation between expected and actual program behavior. Language and platform agnostic.
license: MIT
compatibility: any
metadata:
  version: "1.0.0"
  keywords: [debugging, troubleshooting, root-cause-analysis, error-handling, bug-fix]
---

> ⚠️ **MANDATORY PREREQUISITE (READ BEFORE EXECUTING ANY DEBUGGING WORKFLOW)**
>
> Before entering any phase of the debugging workflow, you **MUST** read **ALL** files in `references/` completely and thoroughly. Do not skip, skim, or proceed without loading every one of these files:
>
> - `references/trigger-rules.md` — Full signal detection logic
> - `references/five-phase-workflow.md` — Detailed phase procedures
> - `references/special-scenarios.md` — Edge case handling
> - `references/examples.md` — Annotated walkthroughs
>
> These files contain essential procedures, decision trees, and templates that are **not optional** — the abbreviated summaries in this file are not sufficient to execute the workflow correctly. Proceeding without loading all references will result in incomplete or incorrect debugging sessions.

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

### Phase 1: Context Gathering
Collect complete problem context before any analysis:
- Error message (full, untruncated) + stack trace
- Environment (language, version, OS, dependencies, runtime)
- Reproduction conditions (steps, frequency, inputs)
- Recent changes (files, dependencies, config, commits)
- Expected vs. actual behavior

### Phase 2: Reproduce
Confirm the problem is real and establish a verifiable baseline:
- Attempt reproduction mentally or in environment
- If reproducible → proceed to Phase 3
- If intermittent → document known triggers, analyze race conditions / state dependencies
- Record baseline state and exact reproduction steps

### Phase 3: Isolate Root Cause
Find the true source, not just symptoms. Analysis approaches:
- **Top-down**: Trace from error point up the call stack
- **Bottom-up**: Follow data from origin through transformations
- **Diff analysis**: Compare working vs. broken versions
- **Hypothesis testing**: Form and verify/falsify specific root cause hypotheses

Root cause categories: syntax/compile, runtime, logic, data, environment, performance, concurrency.

### Phase 4: Design Fix
Design the minimal, safest, correct fix:
- Smallest possible change addressing root cause directly
- No "bonus" refactoring or optimization
- Must be verifiable after implementation
- Assess risk level (high/medium/low)

### Phase 5: Implement
Execute the fix precisely:
- Follow the Phase 4 design strictly
- Match surrounding code style
- Self-review: does this fix the root cause (not the symptom)?

### Phase 6: Validate
Confirm the fix works and no regressions:
- **Direct**: Re-execute reproduction steps, confirm error is gone
- **Related tests**: Run unit/integration tests for modified code
- **Regression**: Check for side effects on other functionality
- **Boundary**: Test edge cases and error inputs

See [references/five-phase-workflow.md](references/five-phase-workflow.md) for detailed procedures.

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
