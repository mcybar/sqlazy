# WORKFLOW

**Date:** 2026-03-23  
**POC:** AdaL Agent  
**TL;DR:** Use an evidence-first, abstention-first workflow with a long-running agent harness: standardized startup, persistent run-state, machine-readable artifact tracking, artifact-sized work units, explicit validation gates, and safe escalation when evidence is insufficient.

## 0) Canonical Guidance Source
- This repository uses **`AGENTS.md`** as the contributor/agent policy document.
- **`AGENT.md` is not present**.
- This workflow is aligned to `AGENTS.md`, with operational steps bridged from `PLAN.md`, `AGENT_PROGRESS.md`, `DECISIONS.md`, and `docs/mysql-import.md`.

## 1) Operating Principles
1. **Reproducibility over convenience**  
   Preserve benchmark comparability and stable diffs.
2. **Evidence over assumption**  
   Verify schema/table/relationship claims from source artifacts before acting.
3. **Abstention over hallucination**  
   If mapping or joins are ambiguous, ask for clarification instead of guessing.
4. **Harness over heroics**  
   Reliability comes from startup discipline, persistent state, and validation gates—not oversized one-shot sessions.
5. **Artifact-sized work only**  
   Non-trivial sessions should own one bounded deliverable at a time.
6. **Dynamic prompt architecture**  
   Prompts are runtime-loaded assets from `prompts/`, never hardcoded production strings.
7. **Value density over busywork**  
   Reject AI slop, placeholder abstractions, and cosmetic churn; each change must have clear, reviewable impact.

## 1.5) Slop Heuristics Checklist
Use this checklist before approving code/docs/prompt changes.

### Fast-fail indicators (likely AI slop / busywork)
- [ ] Adds boilerplate text or wrappers without changing behavior, reliability, or reproducibility.
- [ ] Introduces abstractions not used by current requirements.
- [ ] Splits files/functions without measurable readability or maintenance benefit.
- [ ] Rephrases documentation heavily without adding operational guidance.
- [ ] Adds “future-proofing” scaffolding with no concrete consumer.
- [ ] Expands prompt wording significantly without benchmark evidence of improvement.
- [ ] Produces large diffs with little or no user-visible impact.

### Value indicators (likely acceptable)
- [ ] Fixes a demonstrated bug or correctness issue.
- [ ] Improves import/validation reliability with reproducible evidence.
- [ ] Reduces benchmark risk (clearer checks, safer rollback, tighter constraints).
- [ ] Improves maintainability with concrete simplification (less duplication, clearer ownership).
- [ ] Updates prompts with versioned changes and benchmark-backed impact.

### Decision rule
- If **2+ fast-fail indicators** are checked and no strong value indicator is evidenced, request revision before merge.
- Require the PR to state the measurable outcome (correctness, benchmark quality, reliability, or maintainability).

## 1.6) Long-Running Agent Harness
The repository uses these harness artifacts together:

- `PLAN.md` — active objective, work packages, blockers, and next steps
- `AGENT_PROGRESS.md` — current run-state, retries, validation evidence, and exact next step
- `scripts/agent_init.sh` — standard startup and resume entrypoint

Rules:
- Start non-trivial sessions with `bash scripts/agent_init.sh`.
- Keep `PLAN.md` and `AGENT_PROGRESS.md` synchronized.
- Work one artifact-sized unit at a time.
- Update `AGENT_PROGRESS.md` after meaningful failures, validation events, or session handoff.
- Prefer small validated checkpoints over large unverified leaps.

## 2) Standard Execution Loop (for any task)
1. **Startup / resume**
   - Run `bash scripts/agent_init.sh` for non-trivial work.
   - Read `AGENT_PROGRESS.md` and `PLAN.md`.
   - Confirm the active artifact, blocker state, and validation target.
2. **Clarify scope**
   - Confirm deliverable, affected files, and validation criteria.
   - If multiple artifacts are implicated, choose one as the active unit and defer the rest.
3. **Gather context**
   - Read only relevant docs/files first.
   - For schema/data tasks, inspect targeted SQL dumps in `exportedsql/`.
4. **Plan**
   - State concise steps before implementation.
   - Update `PLAN.md` with the expected artifact, owner, exit criteria, and blocker state before implementation.
5. **Implement**
   - Apply minimal, reversible changes.
   - Keep naming conventions consistent (lowercase, underscore-separated where applicable).
   - Save any agent prompts and prompt templates in `prompts/`.
   - Load prompts/templates dynamically from `prompts/` at runtime.
   - Never hardcode production prompt text in source code.
6. **Validate**
   - Run import/consistency checks appropriate to the change.
   - Review diffs for accidental churn.
   - Record concrete validation evidence: commands run, files or schemas inspected, and the result that justifies completion.
7. **Document**
   - Record key decisions/rationale when direction or assumptions change.
   - If a correction, audit finding, or repeated mistake exposed a durable pattern, add or update an entry in `LESSONS.md`.
   - Update `AGENT_PROGRESS.md` with current status, validation evidence, and the exact next step.
8. **Handoff**
   - Summarize what changed, validation evidence, known limitations, and any remaining unverified assumptions.
   - Leave the next session with a clear resume path.

## 2.1) Standard Startup Sequence
For non-trivial work, the expected startup flow is:

1. Run:
   ```bash
   bash scripts/agent_init.sh
   ```
2. Confirm:
   - current branch and working tree state
   - presence of critical planning/governance files
   - current objective and immediate next steps from `PLAN.md`
   - current status and exact next step from `AGENT_PROGRESS.md`
   - benchmark fixture and environment readiness
3. If any critical file is missing or contradictory, stop and repair the harness state before proceeding.

## 2.2) Autonomous Debugging Rule
When a task involves a bug, failed import, incorrect SQL, broken prompt behavior, or review finding:
- Inspect the nearest evidence first: logs, diffs, schema definitions, failing commands, prompt versions, and benchmark artifacts.
- Attempt the smallest grounded fix before asking the user for steering.
- Record the failed attempt and resolution path in `AGENT_PROGRESS.md` when the failure meaningfully affects resume context.
- Ask for clarification only when ambiguity is material and repository evidence cannot resolve it safely.

## 2.3) Subagent Operating Rules
- Use delegation only when work is separable, bounded, and independently verifiable.
- Recommended role split:
  - `planner`: decomposes multi-step work and updates `PLAN.md` and `AGENT_PROGRESS.md` as needed.
  - `schema-evidence`: gathers facts from SQL dumps or MySQL.
  - `execution`: makes the scoped implementation change.
  - `review-agent`: performs adversarial review.
  - `audit`: validates claims, evidence, and benchmark impact before sign-off.
- Each subagent should own one artifact or one question at a time.
- Treat subagent outputs as drafts until checked against repository evidence and the required review flow.
- Subagents must not convert `unknown` mappings into asserted facts.

## 2.4) Checkpoint And Resume Discipline
Create a checkpoint whenever:
- a meaningful validation step completes,
- a blocker is discovered,
- an artifact changes status,
- or the session is about to end.

Each checkpoint should update `AGENT_PROGRESS.md` with:
- current status,
- latest validation evidence,
- open blocker state,
- exact next step,
- and any failed attempt that would matter to a future resume.

Use small commits for verified milestones when appropriate so git history becomes part of the harness memory.

## 2.5) Prompt Naming & Improvement Workflow
### Prompt folder structure and naming convention
- Organize prompt assets under `prompts/` by agent role.
- Recommended structure:
  - `prompts/router/`
  - `prompts/sql-agent/`
  - `prompts/retriever/`
  - `prompts/shared/` for reusable prompt fragments/templates
- Use lowercase, hyphen-separated versioned filenames:
  - `prompts/{agent-role}/{task-name}.v{major}.{minor}.md`
- Keep one task intent per file and increment version for material behavior changes.
- Examples:
  - `prompts/router/intent-classification.v1.0.md`
  - `prompts/sql-agent/query-generation.v2.1.md`

### Agent-driven prompt improvements
When agents identify a prompt optimization opportunity:
1. **Draft a new version**
   - Create a new versioned prompt file in `prompts/` (avoid destructive overwrite for material behavior changes).
2. **Record rationale**
   - Document the observed failure/limitation and expected benefit in task notes or PR notes.
3. **Validate**
   - Compare old vs new prompt behavior on representative benchmark queries; confirm no regression in trustworthiness/correctness.
4. **Promote**
   - Switch active reference only after validation passes.
5. **Rollback-ready**
   - Retain prior versions in Git history and keep promotion changes small for fast revert.

## 3) Environment & Data Handling
### 3.1 Benchmark fixtures
- Treat `exportedsql/*.sql` as benchmark fixtures; avoid unnecessary reformatting.
- One database per file; preserve generated dump style unless change is intentional.

### 3.2 Import/verification workflow
- Use documented import path (`docs/mysql-import.md`) for environment parity.
- Validate changed dumps by importing into disposable/local MySQL and checking:
  - `CREATE DATABASE`
  - `USE`
  - table definitions and basic execution success

### 3.3 Large artifacts
- Call out large binary/archive changes explicitly (e.g., `nw_mysql_dump.zip`) in review notes.

## 4) Abstention-First Query/Ontology Workflow
When handling retrieval, ontology mapping, or SQL generation tasks:
1. **Entity mapping check**
   - Mark mappings as: `proven`, `inferred`, or `unknown`.
2. **Ambiguity gate**
   - If critical links remain `unknown` or multiple plausible mappings exist, **stop and request clarification**.
3. **Grounded generation**
   - Produce SQL or ontology updates only from `proven`/well-justified `inferred` relationships.
4. **Audit**
   - If an audit finds unsupported mappings/joins, roll back or revise draft before merge.

## 5) Validation Checklist by Change Type
### 5.1 SQL dump updates
- [ ] Import succeeds in MySQL
- [ ] `git diff -- exportedsql/<name>.sql` reviewed
- [ ] No accidental formatting/data churn
- [ ] Manual validation notes prepared

### 5.2 Docs/process updates
- [ ] Consistent with `AGENTS.md`
- [ ] `PLAN.md` and `AGENT_PROGRESS.md` reflect the current active artifact as needed
- [ ] Any directional change reflected in `DECISIONS.md`
- [ ] Any durable correction reflected in `LESSONS.md` or explicitly deemed unnecessary
- [ ] Commands/paths are reproducible

### 5.3 Future code modules (retrieval/ontology/eval)
- [ ] Tests added/updated
- [ ] Edge cases covered
- [ ] No dead code or unused imports
- [ ] Prompts are runtime-loaded from `prompts/` (no hardcoded production prompt strings)
- [ ] Prompt naming follows `prompts/{agent-role}/{task-name}.v{major}.{minor}.md`
- [ ] Benchmark impact of prompt changes recorded
- [ ] Manual benchmark impact noted

### 5.4 Completion gates
- [ ] Completion claim is backed by concrete validation evidence
- [ ] Residual risks or unverified assumptions are stated explicitly
- [ ] Required review-agent or audit steps completed for significant changes
- [ ] No unsupported `proven` claim is based only on inference
- [ ] `AGENT_PROGRESS.md` records the exact next step or blocker


## 6) Escalation Triggers
Stop and request clarification when:
- multiple plausible mappings remain and current evidence cannot distinguish them,
- validation cannot be reproduced,
- required environment prerequisites are unavailable,
- a policy or prompt change would alter behavior without evaluation evidence,
- or synchronization across governance/workflow/docs creates contradictions.

## 7) Commit & PR Hygiene
- Use clear imperative commit messages (e.g., `Add keystone schema export`, `Define ontology mapping draft`).
- Keep commits scoped to one dataset/feature/evaluation change where possible.
- Prefer small verified checkpoints over large mixed-scope commits.
- PRs should include:
  1. Purpose and impact
  2. Affected files
  3. Validation results, including a `review-agent` report formatted with `prompts/review-agent/report-template.v1.0.md`
  4. Adversarial audit summary using `prompts/review-agent/sql-benchmark-review.v1.0.md`
  5. Notes on benchmark comparability risks
  6. Residual risk and exact next step if work is intentionally incomplete

## 8) Suggested Clarification Template (Abstention Path)
Use this when ambiguity blocks safe execution:

> I found multiple plausible mappings for this request and cannot verify a trustworthy join path from current evidence.  
> Please confirm:
> 1) intended entity/table,  
> 2) required time/window filters,  
> 3) acceptable fallback assumptions (if any).  
> I’ll proceed immediately once confirmed.

## 9) Alignment Note
- `WORKFLOW.md` is intentionally procedural and complements `AGENTS.md` (policy/conventions), not replaces it.
- If conflict appears, **`AGENTS.md` takes precedence**.