# MySQL Import Guide

These dumps are native MySQL exports. The fastest way to load all benchmark data is to run MySQL in Docker and import the files directly.

## Startup First
Before a non-trivial import, validation, or schema-analysis session, orient the repo with:

```bash
bash scripts/agent_init.sh
```

This confirms:
- current plan and run-state
- artifact inventory
- benchmark fixture visibility
- Docker/MySQL readiness when available

## What Gets Imported
- `exportedsql/keystone.sql`
- `exportedsql/csail_stata_glance.sql`
- `exportedsql/csail_stata_cinder.sql`
- `exportedsql/csail_stata_neutron.sql`
- `exportedsql/csail_stata_nova.sql`

`csail_stata_nova.sql` is about 1.9 GB, so the full import will take noticeably longer than the others.

## Docker Import Path
Start the database:

```bash
docker compose up -d mysql
```

Import everything:

```bash
bash scripts/import_all.sh
```

## Local MySQL Import Path
Import everything into a local MySQL instance:

```bash
bash scripts/import_all_local.sh
```

You can override the local client settings, for example:

```bash
MYSQL_USER=root MYSQL_PASSWORD=your_password bash scripts/import_all_local.sh
```

## Useful Commands
Open a MySQL shell:

```bash
docker exec -it sqlazy-mysql mysql -uroot -proot
```

List databases:

```bash
docker exec sqlazy-mysql mysql -uroot -proot -e "SHOW DATABASES;"
```

Reset and reimport from scratch:

```bash
docker compose down -v
bash scripts/import_all.sh
```

## Recommended Validation Checks
After import, verify at minimum:
1. the expected databases exist,
2. the import command exits successfully,
3. `CREATE DATABASE`, `USE`, and table definitions execute cleanly,
4. any changed dump has a reviewed diff,
5. validation evidence is recorded in `AGENT_PROGRESS.md` for significant work.

Example review command:

```bash
git diff -- exportedsql/keystone.sql
```

## Recommendation
For NL-to-SQL iteration, keep MySQL as the source-of-truth environment because the dumps are already in MySQL format. Build your schema introspection, benchmark queries, and agent prompts against this local instance first.

## Resume Discipline
If the import session is interrupted:
1. rerun `bash scripts/agent_init.sh`,
2. read `AGENT_PROGRESS.md`,
3. confirm the active artifact in `PLAN.md` and `task_manifest.yaml`,
4. continue from the recorded next step instead of reconstructing state from memory.