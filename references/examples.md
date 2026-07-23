# Examples — Annotated Walkthroughs

## Example 1: Runtime Error (Null Reference)

### User Input

> My Node.js service is throwing: `TypeError: Cannot read property 'name' of undefined`
> at userController.js line 45

### Execution

**Phase 0 — Context Gathering**
- Error: TypeError on `undefined.name`
- Location: `userController.js:45`
- Environment: Node.js (implicit from context)
- Collection: Read `userController.js` around line 45

**Phase 1 — Reproduce**
- Code at line 45: `const userName = req.user.name;`
- Confirmed: accessing `.name` on `req.user` which is `undefined`

**Phase 2 — Root Cause**
- Trace back: `req.user` should be set by authentication middleware
- Inspection reveals the auth middleware is not properly mounted in the route chain
- Root cause: **Missing auth middleware** — requests reach the handler without `req.user` being populated
- Type: Runtime error

**Phase 3 — Design Fix**
- Strategy: Add null check for safety + fix middleware mounting
- Files: `userController.js`, `routes.js` (or wherever middleware is configured)
- Risk: Low

**Phase 4 — Implement**
```diff
- const userName = req.user.name;
+ const userName = req.user?.name;
+ if (!req.user) {
+   return res.status(401).json({ error: 'Authentication required' });
+ }
```
Plus: ensure auth middleware is mounted in the route.

**Phase 5 — Validate**
- Direct: Unauthenticated request now returns 401 instead of 500
- Test: Existing auth tests still pass
- Regression: No impact on authenticated flow

---

## Example 2: Logic Error (Algorithm)

### User Input

> My sort function gives wrong output. Input `[3,1,4,1,5]` produces `[1,1,3,4,5]` but I want `[5,4,3,1,1]` (descending).

### Execution

**Phase 0 — Context Gathering**
- Actual: ascending sort `[1,1,3,4,5]`
- Expected: descending sort `[5,4,3,1,1]`
- Input: `[3,1,4,1,5]`

**Phase 1 — Reproduce**
- Confirmed: sort direction is reversed

**Phase 2 — Root Cause**
- Code inspection: `arr.sort((a, b) => a - b)` → this is ascending
- Root cause: **Wrong comparison direction** — using ascending when descending is needed
- Type: Logic error

**Phase 3 — Design Fix**
- Strategy: Flip comparison sign
- Files: sort function
- Risk: Low

**Phase 4 — Implement**
```diff
- arr.sort((a, b) => a - b);
+ arr.sort((a, b) => b - a);
```

**Phase 5 — Validate**
- Direct: `[3,1,4,1,5]` → `[5,4,3,1,1]` ✅
- Test: Added test cases for empty array, single element, already sorted, duplicates — all pass

---

## Example 3: Environment Issue

### User Input

> Works on my machine but fails in CI. Getting `Module not found: @company/internal-lib`.

### Execution

**Phase 0 — Context Gathering**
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

**Phase 2 — Root Cause**
- Type: Environment
- Root cause: `.npmrc` with registry credentials is gitignored, CI can't resolve private package

**Phase 3 — Design Fix**
- Strategy: Set registry auth via CI environment variables
- Risk: Low

**Phase 4 — Implement**
- Add `NPM_TOKEN` secret to CI
- Use it in CI config to authenticate before `npm ci`

**Phase 5 — Validate**
- CI build passes after fix ✅

---

## Example 4: Intermittent Bug

### User Input

> Sometimes the payment webhook processes twice, creating duplicate charges. Happens maybe 1 in 50 times.

### Execution

**Phase 0 — Context Gathering**
- Intermittent: ~2% occurrence rate
- Impact: Duplicate charges (critical)
- No stack trace available

**Phase 2 — Root Cause**
- Analysis: webhook endpoint lacks idempotency check
- Hypothesis: Payment provider may send duplicate webhooks, or network causes retry
- Root cause: **Missing idempotency** — no deduplication mechanism
- Type: Logic error (missing guard)

**Phase 3 — Design Fix**
- Strategy: Add idempotency key check using webhook event ID
- Risk: Medium (modifies payment flow)

**Phase 4 — Implement**
```diff
+ // Idempotency check
+ const existing = await db.findPaymentByWebhookId(event.id);
+ if (existing) {
+   return res.json({ status: 'already_processed' });
+ }
  // ... existing payment processing logic
```

**Phase 5 — Validate**
- Direct: Send duplicate webhook → second returns "already_processed"
- Plus: Add logging to monitor for future duplicates
- Plus: Recommend database unique constraint on webhook_id as defense-in-depth
