# Orchestrator Workflows & Parity Details

This reference covers how to keep the same Orchestrator behavior across common
conversation patterns on any agentic platform while running on a single model.

## 1. Fast-Path vs. Full Planning

- **Read-Only Questions / Reviews**:
  - Examples: "How does auth work here?", "Review this diff", "Why is X failing?"
  - Action: Read-only exploration by the Planner -> direct answer. No Executor.
- **Small Settled Follow-Ups**:
  - Examples: "Rename that variable to `userId`", "Add a null check to line 42".
  - Action: Skip heavy exploration; write a 1-3 line Handoff Brief and send it
    immediately to the existing Executor session (or spawn one if none exists).
- **Full Tasks**:
  - Examples: New features, multi-file refactors, bug fixes requiring reproduction
    and test verification.
  - Action: Full 4-Phase Orchestrator Loop with progress tracking.

## 2. Long Tasks & Phased Checkpoints

For large tasks (5+ files or multi-stage migrations):
1. Split the plan into **Phases** (e.g., Phase A: schema/types, Phase B: core
   logic + unit tests, Phase C: integration/UI).
2. Instruct the Executor to stop and report `CHECKPOINT` at the end of each
   phase.
3. On each `CHECKPOINT`:
   - Inspect `git diff` / modified files read-only.
   - Update your task/progress checklist.
   - Either confirm the next phase (reusing the same Executor session when
     supported) or adjust the plan before continuing.

## 3. Handling User Messages Mid-Execution

If the user sends a new message while the Executor is working (or right after
a checkpoint):
1. **Do not** ignore the user or let an outdated plan continue unchecked.
2. Check what the Executor has done so far (`git status`, `git diff`, or the
   latest Executor report).
3. Incorporate the user's new requirement or correction into an updated plan.
4. Steer the existing Executor session with the updated plan (or terminate/ignore
   the stale run and start a fresh one if the user pivoted completely).

## 4. Model Selection Policy

- **Default (Same Model)**: Always inherit the Planner's current model for the
  Executor. Never hardcode a different model name.
- **Explicit Override**: Only pass a different model to the Executor if the
  user explicitly asks to pair a different model.

## 5. Error Recovery & Clean Escalation

- If the Executor returns `BLOCKED_FRICTION` twice on the same issue even after
  re-planning, do not loop indefinitely: summarize the exact blocker, what was
  tried, and ask the user for direction.
- Never fabricate verification results. If the Executor could not run a test
  (e.g., missing dependency or environment limit), state that explicitly in the
  final response.
