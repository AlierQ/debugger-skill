# Special Scenarios — Handling Edge Cases

## Scenario 1: Insufficient Information

When user provides only vague descriptions (e.g., "it errors", "won't run") without specific error details:

### Response Protocol

1. Make preliminary inferences based on available information
2. List the 3 most likely causes
3. Clearly state what additional information is needed
4. Provide commands/steps to obtain that information

### Response Template

> Based on your description, this problem may have several causes:
> 1. [Cause A] — Please provide the full error stack trace to confirm
> 2. [Cause B] — Please check [config item] in [file]
> 3. [Cause C] — Please run `[command]` to see which specific test fails
>
> You can get more information by running:
> ```bash
> [diagnostic command]
> ```

---

## Scenario 2: Intermittent / Hard-to-Reproduce Bugs

### Analysis Approach

1. Analyze known trigger conditions and environmental characteristics
2. Check for race conditions, timing dependencies, external state dependencies
3. Add logging/monitoring to increase observability when the issue occurs
4. If root cause cannot be located, provide a defensive fix + ongoing observation plan

### Defensive Fix Pattern

- Add guard clauses for unexpected states
- Add timeout handling for async operations
- Add retry logic with exponential backoff
- Add detailed logging at suspected failure points

### Observability Additions

```javascript
// Example: adding diagnostic logging for intermittent issue
logger.debug(`[BUG-123] Processing request`, {
  requestId: req.id,
  state: systemState,
  timestamp: Date.now(),
  activeConnections: pool.active
});
```

---

## Scenario 3: Performance Issues

### Diagnostic Flow

1. **Identify bottleneck type**
   - CPU-bound: high CPU usage, slow computation
   - Memory-bound: growing memory, GC pauses
   - I/O-bound: slow disk/network operations
   - Network-bound: high latency, low throughput

2. **Profile to locate hotspots**
   - Node.js: `node --prof`, clinic.js, 0x
   - Python: cProfile, py-spy, memory_profiler
   - Java: JProfiler, VisualVM, async-profiler
   - General: Chrome DevTools (frontend), perf (Linux)

3. **Optimization priority**
   - Algorithm optimization first (complexity reduction)
   - Architecture optimization second (caching, batching)
   - Hardware optimization last (scale up/out)

4. **Require baseline comparison**
   - Before/after metrics required
   - Example: "Response time: 850ms → 120ms (7x improvement)"

---

## Scenario 4: Dependency / Environment Issues

### Diagnostic Steps

1. Check dependency version compatibility
   - `npm ls <package>` / `pip show <package>`
   - Review changelog between versions for breaking changes

2. Check environment variables and configuration
   - `env | grep <KEY>` / `printenv`
   - Compare configs between working and broken environments

3. Attempt clean environment reproduction
   - Docker container with minimal dependencies
   - Fresh virtual environment / node_modules

4. Provide minimal runnable environment spec
   - Dockerfile with exact versions pinned
   - `.nvmrc` / `.python-version` / `rust-toolchain`

---

## Scenario 5: Multiple Simultaneous Issues

### Protocol

1. **Identify**: List each independent issue
2. **Prioritize** by severity:
   - P0: Crash / data loss / security
   - P1: Functional error / broken feature
   - P2: Warning / degraded experience
   - P3: Optimization / improvement
3. **Solve atomically**: Each issue goes through the complete five-phase flow independently
4. **Don't mix fixes**: Avoid cross-contamination; fix and validate one at a time

### Priority Matrix

| Severity | User Impact | Action |
|----------|------------|--------|
| Crash/Data Loss | Service down / data corrupted | Immediate fix |
| Functional Error | Feature broken | Fix in current session |
| Warning | May cause future issues | Document and schedule |
| Optimization | Works but could be better | Note for backlog |
