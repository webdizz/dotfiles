# AGENTS.md

## Project Overview

Personal dotfiles repository for macOS (primary) and Linux development environments.
Managed via symlinks from `~/.dotfiles/` to `~/.{file}` using a POSIX shell setup script.

**Key technologies & tools:**

- **Shell:** Zsh + [Prezto](https://github.com/sorin-ionescu/prezto) framework
- **Terminal:** Ghostty
- **Editor:** Vim (Vundle plugins), Visual Studio Code
- **Multiplexer:** Rex (already installed; only `config/rex/init.lua` and `config/rex/themes/` are tracked)
- **Package manager:** Homebrew + `Brewfile` (kept in separate repo `~/.homebrew-brewfile`)
- **Version manager:** mise (Node, Java, Python, Terraform)
- **Window management:** Hammerspoon (custom Lua scripts)
- **Keyboard customization:** Karabiner-Elements

## Setup Commands

### Fresh machine installation

```bash
# 1. Clone with submodules and symlink dotfiles (also runs script/install-brew: installs brew if missing, pulls the Brewfile repo, runs brew bundle)
git clone --recursive https://github.com/webdizz/dotfiles ~/.dotfiles
cd ~/.dotfiles && ./script/setup

# 2. Post-setup: installs Homebrew + Brewfile repo (script/install-brew),
#    mise runtimes, VS Code extensions, macOS defaults, Vim plugins
./script/strap-after-setup
```

### Existing machine — update dotfiles

```bash
cd ~/.dotfiles
git pull --recurse-submodules
cd ~/.dotfiles && ./script/setup
```

### Homebrew dependency management

```bash
# Install all packages from Brewfile
git clone https://github.com/webdizz/homebrew-brewfile ~/.homebrew-brewfile
cd ~/.homebrew-brewfile && brew bundle

# Update Brewfile after installing new packages
brew bundle dump --describe --force --file=~/.homebrew-brewfile/Brewfile
```

## Development Workflow

### Shell startup files (Zsh + Prezto)

Zsh reads files in this order:

1. `~/.zshenv` — environment variables only
2. `~/.zprofile` — login shell setup
3. `~/.zshrc` — interactive shell (aliases, functions, key bindings, tools)
4. `~/.zpreztorc` — Prezto framework configuration
5. `~/.zlogin` — login shell (messages, file cleanup)
6. `~/.zlogout` — logout cleanup

**Important:** `~/.zshrc` sources Prezto and initializes modern CLI tools:

- `fzf` (fuzzy finder)
- `zoxide` (smart cd)
- `atuin` (shell history)
- `mise` (language versions)

### Language versions (via mise)

Configured in `~/.config/mise/config.toml`:

- Node: `24`
- Java: `corretto-17`
- Terraform: `1.9.5`
- Python: `3.14`

```bash
# Install configured tool versions
mise install

# Update versions in config then reinstall
mise install
```

### Vim

Vim uses [Vundle](https://github.com/VundleVim/Vundle.vim) for plugin management.

```bash
# Install/update plugins
vim +PluginInstall +qall

# Clean removed plugins
vim +PluginClean +qall
```

Plugins include: fugitive, syntastic, gundo, solarized theme, and language support for Clojure, Elixir, Go, Haskell, Docker, CoffeeScript, etc.

## Dotfiles Structure

Files at the repository root are symlinked to `~/.{filename}` by `script/setup`:

| Repo file | Symlink target | Purpose |
|-----------|---------------|---------|
| `zshrc` | `~/.zshrc` | Interactive Zsh configuration |
| `zshenv` | `~/.zshenv` | Zsh environment variables |
| `zprofile` | `~/.zprofile` | Zsh login shell setup |
| `zlogin` | `~/.zlogin` | Zsh post-login |
| `zlogout` | `~/.zlogout` | Zsh logout cleanup |
| `zpreztorc` | `~/.zpreztorc` | Prezto framework config |
| `bash_profile` | `~/.bash_profile` | Bash profile (legacy) |
| `profile` | `~/.profile` | POSIX profile |
| `gitconfig` | `~/.gitconfig` | Git configuration & extensive aliases |
| `gitignore` | `~/.gitignore` | Global gitignore |
| `vimrc` | `~/.vimrc` | Vim configuration |
| `condarc` | `~/.condarc` | Conda configuration |

### Directories

| Repo directory | Symlink target | Contents |
|---------------|---------------|----------|
| `config/` | `~/.config` | Application configs: ghostty, mise, atuin, karabiner, git, etc. |
| `zprezto/` | `~/.zprezto` | Prezto framework (git submodule) |
| `vim/` | `~/.vim` | Vim colors, bundles |
| `hammerspoon/` | `~/.hammerspoon` | Window management Lua scripts |
| `vscode/` | `~/.vscode` | VS Code settings |
| `jupyter/` | `~/.jupyter` | JupyterLab settings |
| `karabiner.d/` | `~/.karabiner.d` | Karabiner configuration |

### Notable configs in `config/`

- **`config/ghostty/`** — Ghostty terminal emulator config (Solarized Dark theme, tab navigation, shell integration)
- **`config/mise/config.toml`** — Language version definitions
- **`config/atuin/config.toml`** — SQLite-backed shell history with sync
- **`config/karabiner/`** — Keyboard remapping and shortcuts
- **`config/git/`** — Additional Git configurations

### Git submodules

- `vim/bundle/Vundle.vim` — Vim plugin manager
- `zprezto/` — Zsh Prezto framework

```bash
# Initialize/update all submodules
git submodule update --init --recursive
```

## macOS System Configuration

`script/macos` applies system-wide macOS defaults:

- Trackpad: tap to click
- Finder: show extensions, path bar, sort folders first, search current folder
- Dock: auto-hide, show only open apps, 36px icons
- Screenshots: PNG format, saved to Downloads
- Display: sleep after 3 minutes, require password immediately
- Languages: Portuguese (Portugal) + English + Ukrainian, metric units, EUR currency
- Hot corner: bottom-left starts screen saver

```bash
# Run macOS system defaults setup
./script/macos

# Re-apply even if the script is unchanged (after a macOS update or manual change)
./script/macos --force

# Test the skip logic (system commands stubbed)
sh script/test-macos.sh
```

A run is skipped when the script's checksum matches the one stored after the last run
(`~/.local/state/dotfiles/macos.sha256`).

**Requires:** Administrator password. Keep-alive sudo for the duration.

## Hammerspoon Window Management

Hyper key (`cmd + ctrl + alt + shift`) +:

- `a` / `g` — left / right half
- `f` — full screen
- `r`, `t`, `c`, `v` — quarters (top-left, top-right, bottom-left, bottom-right)
- `q` / `w` — 80% width left / right
- `s` / `d` — move left / right by 50px
- `h` / `j` — resize horizontally ±10%
- `1`, `2`, `3` — move to display 1/3/2
- `0` — reload Hammerspoon config

## VS Code Extensions

```bash
# Install all listed extensions
./script/install-vscode-extensions

# The list is maintained in ./vscode-extensions
```

## Code Style & Conventions

- **Zsh:** Follow Prezto conventions; aliases and functions go in `~/.zshrc`, env vars in `~/.zshenv`
- **Git:** Extensive aliases defined in `gitconfig` (e.g., `git co` → checkout, `git lg` → one-line graph log)
- **Vim:** Solarized Dark theme, 120-character text width for Markdown
- **Shell:** Prefer `zsh` for interactive use; `bash_profile` maintained for compatibility

## Testing / Validation

```bash
# Verify all symlinks are correct
ls -la ~ | grep '\.dotfiles'

# Check Zsh config syntax
zsh -n ~/.zshrc

# Verify Homebrew bundle is valid
brew bundle check --file=~/.homebrew-brewfile/Brewfile
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `~/.zshrc` not loading Prezto | Ensure `zprezto` submodule is initialized: `git submodule update --init --recursive` |
| Vim plugins missing | Run `vim +PluginInstall +qall` |
| Homebrew not found | Ensure `/opt/homebrew/bin` is in PATH (M1/Apple Silicon) |
| Ghostty config not applied | Config lives in `~/.config/ghostty/config` (symlinked from `config/ghostty/`) |
| Hammerspoon not responding | Reload with `hyper + 0` or via Hammerspoon menu |

## Security Notes

- `gitconfig` contains `excludesfile` pointing to `/opt/boxen/config/git/gitignore` (legacy Boxen path)
- Git credential helper uses `osxkeychain` on macOS
- `zshenv` and `zshrc` are frequently modified by external tools (Kiro CLI, Conda) — review automated blocks before committing
- Do **not** commit personal secrets; `gitconfig-user` is intentionally skipped by `script/setup` for non-`mike` users

## Pi profiles

The `sdlc-factory`, `superpowers` and `unipi` pi profiles are tracked in `config/pi/`
(aliases in `zsh/aliases.zsh`). The default `~/.pi/agent` profile is not tracked.

- `config/pi/<profile>/` — per-profile files; `config/pi/shared/` — `models.json` and `permissions.json` for all
- `config/pi/kit/` — local pi package with own extensions and skills, listed in each profile's `settings.json`
- `script/setup-pi` — links the files into `~/.pi/profiles/<name>/` (run by `script/setup`; test: `sh script/test-setup-pi.sh`)
- `script/setup-mempalace` — installs MemPalace (`uv tool`), the `@pi-unipi/memory` backend (run by `script/setup-pi`; the extension keeps it up to date)
- `script/setup-codemie` — installs the pinned CodeMie CLI (`npm -g`) for the kit's `codemie-proxy` extension (run by `script/setup-pi`; bump `CODEMIE_VERSION` to upgrade)

New machine: run `script/setup`, create `~/.pi/secrets.zsh` (mode 600) exporting
`LITELLM_LOCAL_API_KEY` and `LITELLM_OPENROUTER_API_KEY`, start each alias once, then `/login`.
For CodeMie models, run `codemie setup` once; the kit starts the proxy when a CodeMie model is requested.
The `sdlc-factory` profile also needs the `codemie-public-skills` checkout under `~/dev/projects/sandbox/`.

This repo is public: `apiKey` values in `models.json` must stay `$VAR` references, and no client names.
pi writes to `settings.json`, so review its diff before committing.

`pi-rtk-optimizer` replaces its link with a plain file when you change its settings. Before re-running
`script/setup-pi`, copy that `extensions/pi-rtk-optimizer/config.json` back into `config/pi/<profile>/`.
