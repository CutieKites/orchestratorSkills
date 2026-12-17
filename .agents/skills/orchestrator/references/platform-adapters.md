# Platform Adapters (How to Run on Any Agentic Platform)

Use the adapter below that matches your current environment. In **every**
adapter, keep the **same model** for both Orchestrator and Executor by default.

## 1. Antigravity
- **Define Executor**: Call `define_subagent` once per conversation with
  `Name: "executor"`, `EnableWriteTools: true`, `EnableMCPTools: true`,
  `EnableSubagentTools: false`, and the Executor System Prompt from
  [executor-protocol.md](./executor-protocol.md).
- **Invoke / Reuse**: Call `invoke_subagent` (`TypeName: "executor"`,
  `Role: "Task Executor"`, `Model: "inherit"`) for the first hand-off; reuse the
  returned `conversationId` via `send_message` for checkpoints and re-plans.
- **Progress UI**: Use `update_steps` and `update_focus`.

## 2. Claude Code (`Agent` / `Task` Subagents)
- **Invoke Executor**: Call the `Agent` (or `Task`) tool with write/bash access
  enabled and **omit model override** (or pass `inherit` / current model) so it
  uses the same model as the main session.
- **System Prompt + Brief**: Prepend the Executor System Prompt from
  [executor-protocol.md](./executor-protocol.md) to the Handoff Brief when
  spawning the subagent; resume the same agent ID for follow-ups/re-plans if
  supported.
- **Progress UI**: Use `TodoWrite` / `TaskCreate` / `TaskUpdate` if available.

## 3. Codex CLI / Cursor / OpenCode / Other Subagent Platforms
- **Invoke Executor**: Use your platform's native subagent/worker delegation
  tool (e.g., `spawn_agent`, `subagent`, `task`) with workspace write and
  command permissions, leaving the model set to default/inherited.
- **Stateless Subagents**: If the platform does not support messaging an
  existing subagent, spawn a new Executor for each phase/re-plan and include a
  brief "Current State" summary (from `git status` / `git diff`) in the Handoff
  Brief.

## 4. Single-Agent Fallback (No Subagent Tool Available)
If your environment has no subagent/delegation tool at all:
1. **Strict Phase 1 (Read-Only)**: Perform only read-only exploration and write
   out the complete **Implementation Plan** (Scope, Ordered Steps, Verification
   Criteria, Re-Plan Triggers) before calling any file-edit or write command.
2. **Explicit Mode Switch**: State `Entering Executor Phase` and follow the plan
   literally without expanding scope.
3. **Forced Re-Plan Gate**: If any Re-Plan Trigger fires, stop editing
   immediately, state `Re-Plan Trigger Hit -> Returning to Planner Phase`,
   re-assess read-only, output the repaired plan, and only then resume edits.
