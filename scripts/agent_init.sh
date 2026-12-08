#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

REPO_NAME="$(basename "$ROOT_DIR")"
MYSQL_CONTAINER_NAME="${MYSQL_CONTAINER_NAME:-sqlazy-mysql}"

print_header() {
  printf '\n== %s ==\n' "$1"
}

print_file_presence() {
  local path="$1"
  if [ -f "$path" ]; then
    printf '[ok] %s\n' "$path"
  else
    printf '[missing] %s\n' "$path"
  fi
}

print_section_from_markdown() {
  local file_path="$1"
  local heading="$2"

  if [ ! -f "$file_path" ]; then
    return 0
  fi

  awk -v heading="$heading" '
    $0 == heading { found=1; next }
    found && /^## / { exit }
    found { print }
  ' "$file_path"
}

print_header "Repository"
printf 'name: %s\n' "$REPO_NAME"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf 'branch: %s\n' "$(git rev-parse --abbrev-ref HEAD)"
else
  printf 'branch: unknown\n'
fi

print_header "Working Tree"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git status --short || true
else
  printf 'git unavailable\n'
fi

print_header "Critical Files"
for path in \
  AGENTS.md \
  WORKFLOW.md \
  PLAN.md \
  DECISIONS.md \
  LESSONS.md \
  AGENT_PROGRESS.md \

do
  print_file_presence "$path"
done

print_header "Plan Objective"
objective="$(print_section_from_markdown PLAN.md "## Current Objective" | sed -n '1,5p')"
if [ -n "${objective:-}" ]; then
  printf '%s\n' "$objective"
else
  printf 'No current objective found in PLAN.md\n'
fi

print_header "Immediate Next Steps"
next_steps="$(print_section_from_markdown PLAN.md "## Immediate Next Steps")"
if [ -n "${next_steps:-}" ]; then
  printf '%s\n' "$next_steps"
else
  printf 'No immediate next steps found in PLAN.md\n'
fi

print_header "Run-State Snapshot"
run_state="$(print_section_from_markdown AGENT_PROGRESS.md "## Current Status")"
if [ -n "${run_state:-}" ]; then
  printf '%s\n' "$run_state"
else
  printf 'No current status found in AGENT_PROGRESS.md\n'
fi

print_header "Exact Next Step"
exact_next_step="$(print_section_from_markdown AGENT_PROGRESS.md "## Exact Next Step")"
if [ -n "${exact_next_step:-}" ]; then
  printf '%s\n' "$exact_next_step"
else
  printf 'No exact next step found in AGENT_PROGRESS.md\n'
fi

print_header "Benchmark Fixture Inventory"
if [ -d exportedsql ]; then
  sql_count="$(find exportedsql -maxdepth 1 -type f -name '*.sql' | wc -l | tr -d ' ')"
  printf 'sql dumps: %s\n' "$sql_count"
else
  printf 'exportedsql directory not found\n'
fi

print_header "Environment Checks"
if command -v docker >/dev/null 2>&1; then
  printf 'docker: available\n'
  if docker inspect "$MYSQL_CONTAINER_NAME" >/dev/null 2>&1; then
    health="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$MYSQL_CONTAINER_NAME" 2>/dev/null || true)"
    printf 'mysql container (%s): %s\n' "$MYSQL_CONTAINER_NAME" "${health:-unknown}"
  else
    printf 'mysql container (%s): not found\n' "$MYSQL_CONTAINER_NAME"
  fi
else
  printf 'docker: unavailable\n'
fi

if command -v mysql >/dev/null 2>&1; then
  printf 'mysql client: available\n'
else
  printf 'mysql client: unavailable\n'
fi

print_header "Recommended Resume Flow"
printf '%s\n' \
  "1. Read AGENT_PROGRESS.md." \
  "2. Confirm PLAN.md and task_manifest.yaml agree on the active artifact." \
  "3. Work one artifact-sized unit at a time." \
  "4. Record validation evidence before claiming completion." \
  "5. Update AGENT_PROGRESS.md before ending the session."