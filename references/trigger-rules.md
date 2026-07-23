# Trigger Rules — Full Detection Logic

The debugger skill activates on **problem signal detection**, not just explicit keywords. When any of the following signals appear in conversation, the skill auto-activates.

## Signal Type A: Explicit Problem Signals

User explicitly expresses a problem or asks for help:

| Signal | Examples |
|--------|----------|
| Direct help request | "Help me debug", "Look at this issue", "Fix this bug" |
| Error description | "Throwing an error", "Exception", "Crash", "500 error" |
| Result question | "Why is this wrong?", "Why is the result empty?", "Why undefined?" |
| Pasted diagnostics | User pastes a stack trace, error log, console output, screenshot |

**Decision**: Immediate trigger — enter Phase 0.

## Signal Type B: Implicit Problem Signals

User does NOT explicitly say "there's a problem", but their description implies expected ≠ actual:

### B1: Phenomenon Description

User describes abnormal behavior, with or without stating expectations:

| Pattern | Examples |
|---------|----------|
| Result anomaly | "Output is A but should be B", "Returns null", "Data not saved" |
| Behavior anomaly | "Button click does nothing", "Page is blank", "Request stuck pending" |
| State anomaly | "Variable became undefined", "Extra element in array", "State not updating" |
| Performance anomaly | "Loading is very slow", "Memory keeps growing", "CPU at 100%" |

### B2: Expectation Description

User states desired effect but context implies it's currently not achieved:

| Pattern | Examples |
|---------|----------|
| Feature expectation | "I want a dialog to pop up on click" (implies: currently doesn't) |
| Result expectation | "This function should return a sorted array" (implies: currently doesn't) |
| Behavior expectation | "After submit, should redirect to home" (implies: currently doesn't) |
| Performance expectation | "This endpoint should respond within 200ms" (implies: currently slower) |

> **Rule**: When user describes "should/expect/want" behavior and context (code, history, project state) suggests the current implementation doesn't match, trigger this skill.

### B3: Comparison/Difference

User implies a problem through contrast:

| Pattern | Examples |
|---------|----------|
| Temporal contrast | "Worked yesterday, broken today", "Broke after upgrade" |
| Environmental contrast | "Works locally, fails in production", "Chrome OK, Safari broken" |
| Expectation contrast | "Docs say returns an object, but I get a string" |

### B4: Failed Attempt

User tried something but it didn't work, or is uncertain:

| Pattern | Examples |
|---------|----------|
| Failed attempt | "I added try-catch but still errors", "I changed this but no effect" |
| Uncertain solution | "Is this correct?", "Should this be async?", "Use map or forEach?" |
| Seeking confirmation | "Will this fix work?", "Could this have side effects?" |

**Decision**: Inferred trigger — confirm understanding with user before entering workflow.

## Signal Type C: Contextual Problem Signals

Problems detected from conversation context or environment:

| Signal | Examples |
|--------|----------|
| Code review findings | Logic flaws, potential null pointers, race conditions |
| Test failures | CI reports test failures, coverage drops |
| Monitoring alerts | ERROR/WARN in system logs, performance threshold alerts |
| Dependency anomalies | Version conflicts in package.json, security vulnerability scan results |

**Decision**: Proactive alert and trigger.

## Decision Flow

```
User Input
    │
    ▼
┌─────────────────────────────────────┐
│  Type A — Explicit signal?          │
│  → Yes → Trigger immediately        │
└─────────────────────────────────────┘
    │ No
    ▼
┌─────────────────────────────────────┐
│  Type B — Implicit signal?          │
│  → Yes → Inferred trigger           │
│          (confirm with user first)   │
└─────────────────────────────────────┘
    │ No
    ▼
┌─────────────────────────────────────┐
│  Type C — Context signal?           │
│  → Yes → Proactive alert + trigger  │
└─────────────────────────────────────┘
    │ No
    ▼
  No trigger — normal response
```

## Confirmation Phrases for Implicit Triggers

When triggering via Type B signals, confirm understanding first:

> "I understand that currently [actual behavior], but you expect [desired behavior]. Is that correct? If so, let me investigate."

or:

> "It sounds like [observed phenomenon] is a case where expectations aren't being met. May I analyze the potential causes?"

Only proceed to Phase 0 after user confirms.
