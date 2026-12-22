# Pi Profiles via Dotfiles Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A new machine gets the `sdlc-factory`, `superpowers` and `unipi` pi profiles from this repo.

**Architecture:** Profile config lives in `config/pi/`; `script/setup-pi` links individual files into `~/.pi/profiles/<name>/`. Own extensions and skills form one local pi package, `config/pi/kit`, listed by every profile.

**Tech Stack:** POSIX sh, jq, pi 1.10.0, zsh.

**Spec:** `docs/superpowers/specs/2027-01-pi-profiles-design.md`

## Global Constraints

- The repo is **public**. No literal key, no client name, nothing from the client-specific providers.
- Never print a key value in command output. Deny rules block commands containing `env`, `| sh` or `sudo `; rephrase, do not work around.
- Never tracked: `auth.json`, `trust.json`, sessions, caches, `npm/`, `git/`, `bin/`.
- The default `agent` profile and `zsh/aliases.zsh` stay unchanged.
- Package versions stay unpinned.
- Commit only the files each task names (the tree has unrelated untracked files). Do not push.

## Review Focus

- A key variable is unset (no `secrets.zsh` yet): pi still starts; only that provider fails.
- `~/.pi/profiles/<name>/<file>` is already a different symlink: it is backed up, not followed or overwritten.
- `setup-pi` runs as a second run or from another working directory: no changes, same link targets.
- pi rewrites `settings.json`: the link survives and the change lands in the repo.
- A repo path contains a file the profile does not have (`unipi` has no `keybindings.json`): nothing is invented.

---

### Task 1: Linking script

**Files:**
- Create: `script/setup-pi`, `script/test-setup-pi.sh`
- Modify: `script/setup` (skip `^docs/$` in the exclusion regex; call `"$DOTFILESDIR/script/setup-pi"` after install-brew, warning on failure as the macos step does)

**Interfaces:**
- Produces: `script/setup-pi`, no arguments, honours `$HOME`, finds the repo from its own path. For each `config/pi/<profile>/` (every directory except `shared` and `kit`) it links each file, keeping relative subpaths, to `$HOME/.pi/profiles/<profile>/`. It links both `config/pi/shared/*.json` into every such profile. Existing non-matching target is moved to `<target>.bak-<YYYYmmddHHMMSS>`.

- [ ] **Step 1: Write `script/test-setup-pi.sh`.** It runs `setup-pi` with `HOME=$(mktemp -d)`, after pre-creating a regular `.pi/profiles/unipi/settings.json` and a foreign symlink at `.pi/profiles/unipi/models.json`. It asserts: every expected target is a symlink to the repo file; both pre-created entries have one `.bak-*`; the foreign link's destination is untouched; a second run from `/` adds no backup and changes no link; writing through a link changes no link; `unipi/keybindings.json` does not exist. It uses a fixture copy of the repo layout in a temp directory, so it passes before Task 2.
- [ ] **Step 2: Run** `sh script/test-setup-pi.sh`. Expected: FAIL, `setup-pi` not found.
- [ ] **Step 3: Implement `script/setup-pi`** and make it executable. It also warns (exit 0) if `$HOME/dev/projects/sandbox/codemie-public-skills/ai-packages/factory-floor-pi` is missing.
- [ ] **Step 4: Run** the test again. Expected: PASS.
- [ ] **Step 5: Modify `script/setup`**, then commit these three files: `feat: link pi profile config from dotfiles`.

### Task 2: Profile config and secrets

**Files:**
- Create: `config/pi/shared/{models,permissions}.json`, `config/pi/<profile>/...` per the spec layout, `~/.pi/secrets.zsh` (mode 600, outside the repo)
- Modify: `zshrc` (add `[[ -f ~/.pi/secrets.zsh ]] && source ~/.pi/secrets.zsh`)

**Interfaces:**
- Produces: variables `LITELLM_LOCAL_API_KEY`, `LITELLM_OPENROUTER_API_KEY`; the config tree Task 1 links.

- [ ] **Step 1: Save the baseline** `pi list` output for each profile to a temp directory outside the repo.
- [ ] **Step 2: Copy each profile's existing files** into `config/pi/`. Copy only files that exist. `shared/` comes from `sdlc-factory` (all three are identical).
- [ ] **Step 3: Write `~/.pi/secrets.zsh`** with jq from the current `models.json`, redirecting straight to the file.
- [ ] **Step 4: Sanitise `shared/models.json`:** delete the client-specific providers, set each `apiKey` to its `$VAR`. Inspect remaining `baseUrl`, `headers` and model names for client data or account ids; stop and ask if any.
- [ ] **Step 5: Add deny rules** to `shared/permissions.json`: `Read(*/.pi/profiles/*/auth.json)`, `Read(*/.pi/secrets.zsh)`, `Bash(cat *auth.json*)`, `Bash(cat *secrets.zsh*)`.
- [ ] **Step 6: Verify** `jq -e '[.providers[].apiKey | startswith("$")] | all' config/pi/shared/models.json` prints `true`, `jq empty config/pi/*/*.json` is silent, and `zsh -n zshrc` passes.
- [ ] **Step 7: Commit** `config/pi` and `zshrc`: `feat: track pi profile config`. Before committing, check the `zshrc` diff contains only the source line.

### Task 3: Kit package and cutover

**Files:**
- Create: `config/pi/kit/package.json` (name `dotfiles-pi-kit`, `keywords: ["pi-package"]`, `pi.extensions: ["./extensions"]`, `pi.skills: ["./skills"]`)
- Create: `config/pi/kit/extensions/{copy-all.ts,codemie-proxy/index.ts}` from `~/.pi/agent/extensions/`
- Create: `config/pi/kit/skills/{graphify-pptx,xlsx-sheet-to-markdown}/` from `~/.pi/agent/skills/`
- Modify: the three `config/pi/<profile>/settings.json` (append `"~/.config/pi/kit"` to `packages`)

- [ ] **Step 1: Copy the four items** and read each in full for client names, keys and personal paths. Leave out anything doubtful and ask. Replace hard-coded paths to `~/.pi/agent/skills` with paths relative to the skill.
- [ ] **Step 2: Write `package.json`** and append the kit to each profile.
- [ ] **Step 3: Run** `script/setup-pi` against the real `HOME` (not `script/setup`, which also runs brew and macOS defaults).
- [ ] **Step 4: Verify** per profile: `pi list` equals the baseline plus the kit; starting pi reports no extension error or duplicate-resource warning; `codemie-proxy` models appear in `--list-models` when the proxy runs; `git diff` shows only expected changes.
- [ ] **Step 5: Scan the staged diff** for literal keys (compare against the values in `secrets.zsh` with `grep -F`, printing only file names) and for client names (kept out of this file). Expected: no matches.
- [ ] **Step 6: Add a "Pi profiles" section to `AGENTS.md`** (layout, `setup-pi`, new-machine steps from the spec) and commit `config/pi` and `AGENTS.md`: `feat: add pi kit package`.
