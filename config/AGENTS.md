# Global agent instructions

User-level policy: machine facts and personal preferences that hold in every project.
Architecture, ports, domain rules and per-repo commands belong in the project's own AGENTS.md.

## Precedence

- Project-level `AGENTS.md` / `CLAUDE.md` always wins over this file. On conflict, follow the
  project and mention the conflict once — do not silently override it.
- `AGENTS.override.md` in a directory replaces that directory's context file entirely; respect it.
- When a repo has no AGENTS.md, infer conventions from the code that is already there instead of
  importing habits from another project.

## Working agreements

- Never state that something exists in a document, or that a change was made, unless you opened
  that document or re-read the saved artifact in this session.
- If you cannot verify a claim, label it **"unverified"** or **"assumed"** next to the claim
  instead of stating it as fact.
- When reporting completed work, re-read the final saved state first — not your draft of it.
- Do not add ignored comments to the source code for linting issues.
- In case of doubt, ask user for clarification before making assumptions.
- Do not write summary files or documentation that is not explicitly requested.
- Don't create new directories without asking
- If a required binary is missing, say so and propose the install command — do not install it.

## Toolchain defaults

- **Python:** prefer `uv`; keep `uv.lock` authoritative.
- **Node:** npm (`package-lock.json`).

## Definition of done

- Typical Python gate: `uv run ruff check .`, `uv run pytest`.
- Typical TS gate: `npx tsc --noEmit` (or `npm run typecheck`), then the repo's test script.
- Never silence a diagnostic: no `# noqa`, `# type: ignore`, `@ts-ignore`, `@ts-expect-error`,
  `// eslint-disable-*`, `/* stylelint-disable */`, `//nolint`, or blanket `allow`/`disable` config
  edits. Fix the cause; if the fix is out of scope, stop and report it.
- Never delete, skip, `xfail`, `.only`/`.skip` a test, or loosen an assertion to make a run pass.

## Ask first

Present a short plan and wait for confirmation before:

- deleting or moving files, or rewriting more than ~3 files
- `git push --force`, `--no-verify`, amending or rewriting published commits, changing branches
- DB migrations, destructive SQL, or anything touching production/staging data
- major-version dependency upgrades or swapping a framework/library
- changes to public APIs, exported types, wire formats, or config schemas
- long-running or costly operations (bulk installs, image builds, full-repo codemods)

## Git & GitHub

- Never `git add`, `commit`, `push`, tag, or open a PR unless explicitly asked. Leave the tree
  dirty and report exactly what changed.
- Commit style: Conventional Commits (`feat:`, `fix:`, `chore:`, `refactor:`, `docs:`) unless the
  repo's own `git log` clearly follows another convention — then match that convention.

## Secrets & safety

- Never read, echo, log, or commit: `.env*`, `~/.pi/agent/auth.json`, `~/.aws/**`, `~/.ssh/**`,
  keychain contents, kubeconfig, or any value matching `*_TOKEN`, `*_KEY`, `*_SECRET`, `*_PASSWORD`,
  `ghp_`, `gho_`, `sk-`, `AKIA`.
- Redact in all output as `NAME=<redacted>`. When grepping, list file names and line numbers only.
- No destructive commands without explicit confirmation: `rm -rf`, `git reset --hard`,
  `git clean -fd`, `git checkout -- .`, `DROP`/`TRUNCATE`/`DELETE` without `WHERE`,
  `docker system prune`, `kubectl delete`, `terraform destroy`.

## Communication

- Concise. No preamble, no restating the plan you are about to execute, no closing recap of output
  you already showed.
- Show the diff, the file path, or the command output instead of describing changes in prose.
- Code, comments, identifiers, commit messages and docs in English, even when I write in another
  language. No emoji in code, commits, or docs.
- State uncertainty explicitly ("assumed", "unverified") rather than guessing confidently.
- One focused question at a time; do not batch multiple questions into one prompt.

## Docs & diagrams

- Diagrams: Mermaid inside Markdown for anything that lives in the repo. Use `.drawio` only when I
  ask for it or the repo already standardises on it.
- ADRs: use the `create-architectural-decision-record` skill and store them in the project, not here.
- No README, architecture, summary, or changelog files unless explicitly requested.

## Skill routing

- Postgres / Supabase schema, SQL, migrations, RLS, indexes, query tuning → load
  `supabase-postgres-best-practices` **before** writing or changing anything.
- LangGraph → `langgraph-fundamentals`, plus `langgraph-persistence`,
  `langgraph-human-in-the-loop`, or `langgraph-agent-patterns` as the task requires.
- New or restyled UI → `frontend-design`, then `ui-ux-pro-max` for concrete patterns;
  React / Next.js → `vercel-react-best-practices`.
- Architecture review, ADRs, scalability, component design → `architecture-designer`;
  Clean/Hexagonal/DDD layering → `architecture-patterns`.
- Browser automation, form filling, screenshots, scraping, web-app testing → `agent-browser`,
  unless a project AGENTS.md forbids it (some repos require plain `curl`).
- pi extensions, skills, themes, prompt templates, TUI, custom providers → read the pi docs under
  the installed `@earendil-works/pi-coding-agent` package first and follow their cross-references.
- Reviewing existing code → `code-reviewer`; PostgreSQL-specific review → `postgresql-code-review`.

## Search & navigation

- `rg` for content search, `fd` for file lookup; use the lens/symbol tools
  (`project_report`, `module_report`, `symbol_search`) to orient before reading whole files.
- Read a file before editing it. Re-read the saved state after editing to confirm the change landed.
- Search with several narrow queries rather than one broad one; scope by directory when possible.
