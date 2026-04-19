---
name: recover
description: Error recovery protocol for cascading implementation failures. Stops work, traces changes in reverse order, identifies root cause, and proposes recovery path before acting.
disable-model-invocation: true
---

Activate error recovery protocol.

## Step 1: Stop
Do not attempt any more fixes. Do not write or modify any code.

## Step 2: Assess
1. What was the original task?
2. What is the current error?
3. Is this the first error, or have previous fixes made it worse?

## Step 3: Trace changes

List ALL changes since the issue started, in **reverse chronological order**:

```
File: [exact path]
Action: [created | modified | deleted]
What changed: [description]
Error after: [what went wrong]
```

## Step 4: Identify root cause

- Which was the FIRST change that introduced the problem?
- Did subsequent fixes address root cause or just symptoms?
- Are there cascading failures?

## Step 5: Choose recovery path

**A — Revert**: Small number of changes, working state is recent. List exact reverts needed.

**B — Targeted fix**: Root cause identified and isolated. Explain cause, propose minimal fix, explain why it works.

**C — Clean restart**: Changes too tangled. Capture with `git diff`, return to clean state, propose new approach.

## Step 6: Execute

Only after user confirmation:
1. Apply chosen recovery path
2. Verify the fix
3. Confirm working state

## Rules

- NEVER apply speculative fixes without understanding root cause
- NEVER modify files the user didn't ask you to change
- NEVER skip the trace step
- Prefer reverting over forward-fixing when multiple cascading failures exist
- Always show plan before executing
