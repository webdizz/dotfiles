# Replicating pi profiles via dotfiles

## Goal
A new machine gets the `sdlc-factory`, `superpowers` and `unipi` pi profiles from this repo.
The default `agent` profile is not replicated. The aliases in `zsh/aliases.zsh` do not change.

## Layout
    config/pi/
      shared/{models,permissions}.json      identical in all three profiles
      sdlc-factory/{settings,keybindings,open-tui,factory-floor-pi}.json
      superpowers/{settings,open-tui}.json
      unipi/settings.json
      <profile>/extensions/<name>/config.json   where the profile has one
      kit/                                  local pi package, own code
        package.json
        extensions/{copy-all.ts,codemie-proxy/index.ts}
        skills/<own skills>
    script/setup-pi

## Linking
`script/setup-pi` (also called from `script/setup`) creates `~/.pi/profiles/<name>/` and links
individual files, never whole directories. An existing regular file is moved to
`<file>.bak-<timestamp>` first. Re-running changes nothing. pi writes through the links,
so its settings changes appear in `git diff`.

## Packages
Each profile's `settings.json` keeps its package list and adds `~/.config/pi/kit`.
pi installs missing npm and git packages on first start. Versions stay unpinned.
`sdlc-factory` also needs the `codemie-public-skills` checkout at its current relative path;
`setup-pi` warns if it is missing.

## Public repo rules
- `models.json`: every `apiKey` is a `$VAR` reference. One client-specific provider is dropped.
- Values live in `~/.pi/secrets.zsh` (mode 600, outside the repo), sourced by `zshrc`.
- `codemie-proxy`: the header comment's internal hostname is removed.
- Own skills are checked for client data before they are added; any doubt means leave out and ask.
- Never tracked: `auth.json`, `trust.json`, sessions, caches, `npm/`, `git/`, `bin/`.
- `script/setup` skips `docs/`, otherwise it would link it to `~/.docs`.
- `permissions.json` additionally denies reading every profile's `auth.json` and `secrets.zsh`
  (today only the default profile's `auth.json` is covered).

## New machine
Run `script/setup`, fill in `~/.pi/secrets.zsh`, start each alias once, `/login`.

## Verification
- Dry run of `setup-pi` against a temporary `HOME`, twice, to show it is repeatable.
- `pi list` per profile matches before and after, plus the kit.
- Staged diff is scanned for literal keys, the internal hostname and client names.
