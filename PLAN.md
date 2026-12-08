# Project Plan

**Date:** 2026-03-23  
**POC:** AdaL Agent  
**TL;DR:** Build the ontology layer using a long-running agent harness: persistent run-state memory, machine-readable artifact tracking, standardized startup, artifact-sized work units, explicit validation gates, and safe escalation when evidence is insufficient.

## Purpose
This file is the active planning surface for `sqlazy`. It should answer three questions at all times:
- What are we building now?
- Why is this the current priority?
- What evidence or blockers determine the next step?

## Operating Rules
- Plans must be grounded in repository evidence, benchmark results, or explicit product direction.
- The system must prefer abstention over hallucination. If the agent cannot justify an ontology mapping or SQL answer, it must ask for clarification or decline to answer.
- Every major plan item should name its expected artifact, owner, exit criteria, and blocker state.
- For non-trivial work, keep plan state synchronized across `PLAN.md` and `AGENT_PROGRESS.md`.
- Work one artifact-sized unit at a time. Do not batch unrelated deliverables into a single execution slice.
- Completion requires explicit validation evidence plus a clearly stated next action or blocker.
- Keep this file forward-looking. Historical rationale belongs in `DECISIONS.md`.

## Current Objective
Build a text-to-SQL ontology layer over the imported OpenStack-style MySQL datasets that maximizes correctness, supports clarification when confidence is low, and produces auditable relationship mappings.

## Active Harness
- `scripts/agent_init.sh` is the standard startup and resume entrypoint for non-trivial repository work.
- `AGENT_PROGRESS.md` stores the current run state, recent validation evidence, retries, blockers, and exact next step.


## Current Work Packages

| Artifact | Owner | Status | Exit criteria | Current blocker | Next verification |
|---|---|---|---|---|---|
| `AGENT_PROGRESS.md` | planner | active-recurring | Updated at the start/end of each significant session and after meaningful failed attempts | None | Confirm the next non-trivial task updates the run-state snapshot |

| `docs/schema-catalog-spec.md` | schema-evidence | planned | Defines required schema inventory fields, evidence sources, and validation against MySQL or dumps | Draft not started | Create first draft and validate against one benchmark database |
| `docs/ontology-artifact-schema.md` | planner | planned | Defines ontology entities, aliases, relationship evidence levels, and provenance fields | Draft not started | Create first draft and cross-check against `PLAN.md` phase goals |
| `docs/clarification-policy.md` | audit | planned | Defines ambiguity gates, abstention thresholds, and user clarification templates | Draft not started | Create first draft and verify consistency with `WORKFLOW.md` |
| Benchmark query pack for correctness/abstention | review-agent | planned | Representative benchmark set exists across identity, compute, storage, image, and network domains | Query set not assembled | Create initial benchmark list and review scoring expectations |

## Phase Sequence
### 1. Metadata Inventory
- Extract schema, keys, indexes, row counts, value distributions, and candidate joins for `keystone`, `csail_stata_glance`, `csail_stata_cinder`, `csail_stata_neutron`, and `csail_stata_nova`.
- Output: machine-readable schema catalog.
- Exit criteria: complete inventory with validation against live MySQL.

### 2. Ontology Draft
- Use the schema catalog to propose business entities, aliases, lifecycle states, and cross-database relationships.
- Mark every relationship as `proven`, `inferred`, or `unknown`.
- Output: ontology draft with evidence references.

### 3. Review And Correction
- Review generated mappings against schema evidence and benchmark queries.
- Resolve ambiguous terms, overloaded columns, and weak joins.
- Output: corrected ontology and open-question list.

### 4. Execution Layer
- Build the grounding and SQL-generation pipeline using the ontology as a constraint layer.
- Add an escape hatch for clarification instead of forced answers.
- Output: query planner, SQL generator, and validation flow.

### 5. Audit
- Audit mappings and generated SQL for logical consistency, unsupported assumptions, and benchmark regressions.
- Output: audit report with pass/fail findings.

## Current Blockers
- Live MySQL validation for future schema artifacts depends on the local environment being available and synchronized with the benchmark dumps.
- Benchmark-oriented evaluation artifacts are not yet drafted, so downstream prompt/code work should stay narrow until those contracts exist.

## Immediate Next Steps
- Draft `docs/schema-catalog-spec.md`.
- Draft `docs/ontology-artifact-schema.md`.
- Draft `docs/clarification-policy.md`.
- Keep `AGENT_PROGRESS.md` synchronized as each artifact moves from planned to active or complete.

## Direction

### Now
- Build schema inventory from the imported MySQL databases.
- Define ontology artifact format and evidence model.
- Create benchmark-oriented evaluation criteria for correctness and abstention.

### Next
- Build relationship-mapping workflow with review and audit stages.
- Implement clarification logic for ambiguous user questions.
- Create benchmark suites across compute, identity, storage, image, and network domains.

### Later
- Add continuous regression evaluation for ontology changes.
- Add human-in-the-loop review tools for low-confidence mappings.
- Add analytics exports or secondary storage layers if needed for offline experimentation.