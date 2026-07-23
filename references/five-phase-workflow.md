# Five-Phase Workflow — Detailed Procedures

## Phase 1: Context Gathering

**Goal**: Obtain complete problem context to avoid misdiagnosis from insufficient information.

### Required Information

1. **Error Details**
   - Full error message (do not truncate)
   - Complete stack trace (from error point through call chain)
   - File path and line number where error occurred

2. **Environment**
   - Programming language and version
   - Operating system
   - Relevant dependency versions (package.json, requirements.txt, etc.)
   - Runtime environment (local/dev/staging/production)

3. **Reproduction Conditions**
   - What operation triggered the error?
   - 100% reproducible or intermittent?
   - What are the minimal reproduction steps?
   - What input data/parameters?

4. **Recent Changes**
   - Which files were recently modified?
   - Were dependencies upgraded?
   - Were there configuration changes?
   - Is it tied to a specific commit/PR?

5. **Expected vs. Actual**
   - What behavior does the user expect?
   - What behavior is actually observed?
   - What is the specific gap between the two?

### Collection Strategy

- If user provides partial information, analyze what's available first
- If insufficient, proactively ask for missing items (ask all at once, not iteratively)
- If user provides logs/screenshots, read every relevant detail carefully

---

## Phase 2: Reproduce

**Goal**: Confirm the problem is real and establish a verifiable baseline.

### Steps

1. **Attempt Reproduction**
   - Trace execution path mentally based on user's description
   - If code problem, attempt to reproduce mentally or in actual environment
   - If logic problem, construct minimal test case

2. **Confirm Reproduction Result**
   - Reproducible → proceed to Phase 3
   - Not reproducible → check for missing critical conditions, confirm with user
   - Intermittent → document known trigger conditions, analyze potential race conditions / state dependencies

3. **Record Baseline**
   - Record current code state (commit hash or file snapshot)
   - Record complete input and output at time of reproduction

### Deliverables
- Reproduction confirmation: Yes / No / Intermittent
- Reproduction steps (precise, step-by-step)
- Observed error output

---

## Phase 3: Isolate Root Cause

**Goal**: Find the true source of the problem, not the surface symptom.

### Analysis Methods

#### 2.1 Top-Down Analysis
Start from the error point and trace up the call stack:
- What called this function?
- What arguments were passed?
- Are the arguments correct?
- Is there a problem in the upstream logic?

#### 2.2 Bottom-Up Analysis
Start from the data/state origin and trace downstream:
- What was the variable's initial value?
- What transformations did it go through?
- At which step did it become incorrect?

#### 2.3 Diff Analysis
- Was this code working before? When did it break?
- What differs between the working and broken versions?
- Can git bisect locate the change?

#### 2.4 Hypothesis Testing
Form verifiable hypotheses for each possible root cause:
- Hypothesis A: null pointer → verify: can this location be null?
- Hypothesis B: type mismatch → verify: check type definitions and actual values
- Hypothesis C: concurrency issue → verify: check for shared state, locking mechanisms

### Root Cause Categories

| Category | Characteristics | Common Causes |
|----------|----------------|---------------|
| Syntax/Compile | Code won't run | Typos, missing semicolons, bracket mismatch, type errors |
| Runtime | Crashes during execution | Null pointer, array out of bounds, division by zero, memory overflow |
| Logic | Runs but result is wrong | Incorrect conditions, algorithm errors, missed boundary handling |
| Data | Input/output anomalies | Data format errors, encoding issues, dirty data |
| Environment | Only in specific environments | Dependency version conflicts, missing config, permissions, timezone |
| Performance | Slow or resource-exhausting | High complexity, memory leaks, blocking I/O, infinite loops |
| Concurrency | Intermittent, hard to reproduce | Race conditions, deadlocks, state races |

### Deliverables
- Root cause description (one sentence capturing the essence)
- Root cause location (file + line number / function name)
- Root cause type (from table above)
- Excluded hypotheses and reasons for exclusion

---

## Phase 4: Design Fix

**Goal**: Design the minimal, safest, most correct fix.

### Design Constraints

1. **Minimal Change**
   - Only modify code directly related to root cause
   - No "incidental" refactoring, optimization, or renaming
   - If fix requires large changes, first consider if a smaller workaround exists

2. **Safety First**
   - Fix must not introduce new bugs
   - Fix must not break existing functionality
   - If risk exists, prefer conservative approach

3. **Verifiability**
   - Fix must be verifiable after implementation (tests, logs, manual checks)
   - If unverifiable, redesign the fix

### Strategy Selection

| Scenario | Recommended Strategy | Example |
|----------|---------------------|---------|
| Null/undefined | Add null check or default value | `if (x) { ... }` → `if (x != null) { ... }` |
| Type error | Type conversion or type guard | Add TypeScript type check, runtime validation |
| Missing boundary | Add boundary condition handling | Check array index range before access |
| Concurrency | Synchronization or immutable design | Add locks, use atomic operations, avoid shared state |
| Dependency | Version pinning or compatibility | Downgrade dependency, add polyfill |
| Missing config | Default value or config validation | Validate required config at startup, provide defaults |
| Algorithm error | Correct algorithm logic | Reimplement core logic, keep interface unchanged |

### Deliverables
- Fix description
- Files and code locations involved
- Change preview (diff)
- Risk assessment (high/medium/low)

---

## Phase 5: Implement Fix

**Goal**: Execute the fix precisely while maintaining code quality.

> **Backup policy**: Skip backups, stashes, or temporary branches unless the user explicitly requests one. The fix should be small and easily reversible by design.

### Steps

1. **Implement as Designed**
   - Strictly follow Phase 4 plan
   - No unplanned additions
   - Match coding style of surrounding code

2. **Self-Review**
   - Does the fix truly address the root cause (not the symptom)?
   - Is there a cleaner implementation?
   - Are all related edge cases handled?
   - Are variable names clear?

3. **Documentation (if needed)**
   - If fix involves non-obvious logic, add explanatory comment
   - Format: `// FIX: [brief description] - [reason]`
   - Don't add redundant comments for obvious fixes

### Deliverables
- Actual code diff
- Explanation of changes

---

## Phase 6: Validate

**Goal**: Confirm the fix works and no regressions were introduced.

### Validation Levels

#### 6.1 Direct Validation (Required)
- Re-execute reproduction steps
- Confirm error no longer occurs
- Confirm expected behavior is correct

#### 6.2 Related Tests (Strongly Recommended)
- Run unit tests for modified files
- Run integration tests (if interface/module interaction involved)
- Run type checks (TypeScript / Flow / mypy, etc.)
- Run linter (ESLint / Prettier / Black, etc.)

#### 6.3 Regression Check (Important)
- Did the change affect other functionality?
- Are there side effects?
- If public API was modified, is backward compatibility preserved?

#### 6.4 Boundary Validation (As Needed)
- Test edge conditions
- Test invalid inputs
- Test concurrent scenarios (if concurrency fix)

### Result Handling

| Result | Action |
|--------|--------|
| Validation passes | Fix complete, proceed to summary |
| Validation fails | Return to Phase 3, re-analyze root cause |
| New issues discovered | Document, handle after current fix is complete |
| Cannot validate | Inform user of risk, suggest adding tests |

### Deliverables
- Validation result (pass/fail)
- Validation steps executed
- Issues discovered (if any)
