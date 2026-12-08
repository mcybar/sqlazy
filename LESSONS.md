# Lessons Log

## Purpose
Capture meaningful corrections, repeated mistakes, failed assumptions, and audit findings that should change future agent behavior in this repository.

## When To Add An Entry
- A user correction reveals a repeated pattern of error.
- A review-agent or audit finding exposes a preventable gap.
- A validation claim was made without enough evidence.
- A prompt, ontology, or schema mistake required a new guardrail.

## Entry Rules
- Keep entries operational and evidence-based.
- Record the smallest durable lesson that would have prevented the issue.
- Link policy-grade lessons back into `AGENTS.md`, `WORKFLOW.md`, or prompt assets when needed.
- Do not log one-off noise, personal reflection, or vague advice.
- Keep transient task state, retries, and session-local blockers in `AGENT_PROGRESS.md`, not here.

## Template
### [Short Lesson Title]
- Date: YYYY-MM-DD
- Trigger:
- Failure pattern:
- New guardrail:
- Verification:
- Propagated to:
- Status: active | superseded

## Active Lessons

### Cold-Start Drift Requires External Run-State
- Date: 2026-03-23
- Trigger: Long-running work relied too heavily on conversational context instead of durable repo artifacts.
- Failure pattern: A resumed session had to reconstruct plan state, missing files, and next actions from scattered docs or chat history.
- New guardrail: Start non-trivial sessions with `bash scripts/agent_init.sh`; keep `PLAN.md`, `AGENT_PROGRESS.md`, and `task_manifest.yaml` synchronized; record exact next step and meaningful failed attempts in `AGENT_PROGRESS.md`.
- Verification: A fresh session can identify the active artifact, current blocker state, and exact next action from repository files without reconstructing prior chat context.
- Propagated to: `AGENTS.md`, `WORKFLOW.md`, `PLAN.md`, `docs/DOCUMENT_RELATIONSHIPS.md`, `docs/agent-harness-playbook.md`
- Status: active