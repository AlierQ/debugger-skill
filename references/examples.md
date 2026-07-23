# Examples — Annotated Walkthroughs

## Example 1: Runtime Error (Null Reference)

### User Input

> My Node.js service is throwing: `TypeError: Cannot read property 'name' of undefined`
> at userController.js line 45

### Execution

**Phase 1 — Context Gathering**
- Error: TypeError on `undefined.name`
- Location: `userController.js:45`
- Environment: Node.js (implicit from context)
- Collection: Read `userController.js` around line 45

**Phase 2 — Reproduce**
- Code at line 45: `const userName = req.user.name;`
- Confirmed: accessing `.name` on `req.user` which is `undefined`

**Phase 3 — Root Cause**
- Trace back: `req.user` should be set by authentication middleware
- Inspection reveals the auth middleware is not properly mounted in the route chain
- Hypothesis A: `req.user` is null due to missing auth header → falsified; the auth middleware itself is absent from the route
- Root cause: **Missing auth middleware** — requests reach the handler without `req.user` being populated
- Type: Runtime error

**Phase 4 — Design Fix**
- Core issue: unprotected route. Secondary issue: no defensive null check in handler.
- Option A: Only add null check → prevents crash but masks the missing middleware, leaving the route open
- Option B: Only mount middleware → fixes root cause but without defense-in-depth if middleware is misconfigured in the future
- **Chosen**: Both — mount middleware (fix root cause) + add null guard (defense-in-depth)
- Files: `userController.js`, `routes.js`
- Risk: Low

**Phase 5 — Implement**
```diff
- const userName = req.user.name;
+ const userName = req.user?.name;
+ if (!req.user) {
+   return res.status(401).json({ error: 'Authentication required' });
+ }
```
Plus: ensure auth middleware is mounted in the route.

**Phase 6 — Validate**
- Direct: Unauthenticated request now returns 401 instead of 500 ✅
- Test: Existing auth tests still pass ✅
- Regression: No impact on authenticated flow ✅
- Boundary: Request with malformed token → 401 ✅

---

## Example 2: Logic Error (Algorithm)

### User Input

> My sort function gives wrong output. Input `[3,1,4,1,5]` produces `[1,1,3,4,5]` but I want `[5,4,3,1,1]` (descending).

### Execution

**Phase 1 — Context Gathering**
- Actual: ascending sort `[1,1,3,4,5]`
- Expected: descending sort `[5,4,3,1,1]`
- Input: `[3,1,4,1,5]`

**Phase 2 — Reproduce**
- Confirmed: sort direction is reversed

**Phase 3 — Root Cause**
- Code inspection: `arr.sort((a, b) => a - b)` → this is ascending
- Root cause: **Wrong comparison direction** — using ascending when descending is needed
- Type: Logic error

**Phase 4 — Design Fix**
- Option A: Call `.reverse()` after sorting ascending → doubles the work, unnecessary pass
- Option B: Flip comparison to `(a, b) => b - a` → minimal, single-pass, correct
- **Chosen**: Option B — flip comparison sign
- Files: sort function (single line)
- Risk: Low

**Phase 5 — Implement**
```diff
- arr.sort((a, b) => a - b);
+ arr.sort((a, b) => b - a);
```

**Phase 6 — Validate**
- Direct: `[3,1,4,1,5]` → `[5,4,3,1,1]` ✅
- Test: Added test cases for empty array, single element, already sorted, duplicates — all pass ✅
- Boundary: Large arrays, negative numbers, floating point — all pass ✅

---

## Example 3: Environment Issue

### User Input

> Works on my machine but fails in CI. Getting `Module not found: @company/internal-lib`.

### Execution

**Phase 1 — Context Gathering**
- Error: Module resolution failure
- Environment: CI (different from local)
- No further info provided

→ Trigger Scenario 1 (Insufficient Information):

> Based on your description, the likely causes are:
> 1. **Missing `.npmrc` in CI** — The `@company` scope may need a private registry configured
> 2. **Version mismatch** — CI may be installing a different version that doesn't export the module
> 3. **Node version difference** — The module may require a specific Node version not available in CI
>
> Please check:
> - Does CI have access to the private npm registry?
> - Run `npm ls @company/internal-lib` in CI
> - Compare `node --version` locally vs. CI

(User provides: CI uses `npm ci` and `.npmrc` is gitignored)

**Phase 2 — Reproduce**
- Confirmed: `npm ci` in clean environment without `.npmrc` fails with same `Module not found` error

**Phase 3 — Root Cause**
- Type: Environment
- Root cause: `.npmrc` with registry credentials is gitignored, CI can't resolve private package

**Phase 4 — Design Fix**
- Strategy: Set registry auth via CI environment variables (e.g., `NPM_TOKEN` secret)
- Risk: Low

**Phase 5 — Implement**
- Add `NPM_TOKEN` secret to CI
- Use it in CI config to authenticate before `npm ci`

**Phase 6 — Validate**
- CI build passes after fix ✅

---

## Example 4: Intermittent Bug

### User Input

> Sometimes the payment webhook processes twice, creating duplicate charges. Happens maybe 1 in 50 times.

### Execution

**Phase 1 — Context Gathering**
- Intermittent: ~2% occurrence rate
- Impact: Duplicate charges (critical)
- No stack trace available

**Phase 2 — Reproduce**
- Cannot reliably reproduce; occurrence is ~2%
- Known pattern: duplicates tend to cluster during peak traffic periods
- Hypothesis: race condition under load or payment provider retry

**Phase 3 — Root Cause**
- Analysis: webhook endpoint lacks idempotency check
- Hypothesis: Payment provider may send duplicate webhooks, or network causes retry
- Root cause: **Missing idempotency** — no deduplication mechanism
- Type: Logic error (missing guard)

**Phase 4 — Design Fix**
- Strategy: Add idempotency key check using webhook event ID
- Risk: Medium (modifies payment flow, must not reject legitimate distinct events)

**Phase 5 — Implement**
```diff
+ // Idempotency check
+ const existing = await db.findPaymentByWebhookId(event.id);
+ if (existing) {
+   return res.json({ status: 'already_processed' });
+ }
  // ... existing payment processing logic
```

**Phase 6 — Validate**
- Direct: Send duplicate webhook → second returns "already_processed" ✅
- Add logging to monitor for future duplicates
- Recommend database unique constraint on webhook_id as defense-in-depth
