# Orchestrator Skill (Cross-Platform Same-Model Orchestrator)

A portable Agent Skill (`SKILL.md`) that turns the main chat agent into an **Orchestrator (Planner)** paired with an **Executor**—replicating Antigravity's Orchestrator workflow (read-only planning, delegated execution, friction-driven re-planning, and progress review) on **any agentic platform** while running **both** roles on the **same model** by default.

## How It Works

When the `orchestrator` skill is loaded, the main chat agent adopts a strict Planner/Executor split:

1. **Request Routing**:
   - **Questions / Reviews** (no code changes): Answered directly by the Planner without spawning an Executor.
   - **Small Settled Follow-Ups**: Brief plan + immediate hand-off to the Executor.
   - **Full Tasks**: Runs the 4-Phase Orchestrator Loop.
2. **Phase 1 — Read-Only Planning (Main Agent)**:
   - Explores the codebase using read-only tools, resolves ambiguities, and produces a concrete plan with scope boundaries, verification commands, and **Re-Plan Triggers**.
3. **Phase 2 — Execution Hand-Off (Executor)**:
   - Delegates execution to your platform's subagent/task tool with write & command access enabled, inheriting the **same model** as the Planner (or falls back to strict phase-gating in single-agent environments).
4. **Phase 3 — Friction & Re-Planning**:
   - If a verification step fails twice, an interface behaves unexpectedly, or an unsettled design choice/scope issue arises, the Executor stops (`BLOCKED_FRICTION`) and returns control to the Planner to inspect, repair the plan, and re-dispatch.
5. **Phase 4 — Progress Review & Final Verification**:
   - Checks phase checkpoints (`CHECKPOINT`) and final `COMPLETED` reports read-only against the plan before summarizing verified results to the user.

## Structure

```text
.agents/skills/orchestrator/
├── SKILL.md                              # Platform-agnostic main orchestrator skill
└── references/
    ├── executor-protocol.md              # Executor prompt, handoff brief & status schema
    ├── orchestrator-workflows.md         # Fast-paths, checkpoints, interruptions, model policy
    └── platform-adapters.md              # Mappings for Antigravity, Claude Code, Codex/Cursor, fallback
scripts/
└── install.ps1                           # Install globally (~/.agents/skills, Antigravity, Claude, or all)
```

## Installation & Usage

### 1. Project-Local (Cross-Platform Standard)
The skill lives at `.agents/skills/orchestrator/SKILL.md`, which follows the open Agent Skills standard supported by Antigravity, Codex, Cursor, OpenCode, and other compatible agents.

### 2. Global Installation
Run the PowerShell installer for your platform:

```powershell
# Default: ~/.agents/skills/orchestrator (cross-platform standard)
.\scripts\install.ps1

# Antigravity (~/.gemini/config/skills/orchestrator)
.\scripts\install.ps1 -Platform antigravity

# Claude Code (~/.claude/skills/orchestrator)
.\scripts\install.ps1 -Platform claude

# All of the above
.\scripts\install.ps1 -Platform all
```

Or on macOS/Linux, copy `.agents/skills/orchestrator` to `~/.agents/skills/orchestrator` (or `~/.claude/skills/orchestrator` / `~/.gemini/config/skills/orchestrator`).

### Tip: Always-On Orchestrator Mode
If you want the main chat agent to *always* run in Orchestrator mode without needing to invoke the skill each session, add a one-line instruction in your project or global `AGENTS.md` / `GEMINI.md` / `CLAUDE.md` telling the agent to load and follow the `orchestrator` skill for every task.
