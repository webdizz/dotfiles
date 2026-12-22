dotfiles
========

.files used by myself

Usage
========

```bash
# 1. Clone recursively (submodules: zprezto, Vundle) and symlink dotfiles.
#    If Homebrew is missing, setup also installs it, clones the Brewfile repo
#    to ~/.homebrew-brewfile (Ubuntu: ~/.linuxbrew-brewfile) and runs `brew bundle`.
git clone --recursive https://github.com/webdizz/dotfiles ~/.dotfiles
cd ~/.dotfiles && ./script/setup

# 2. Post-setup (idempotent). Installs, in order:
#    - Homebrew + Brewfile packages (re-synced via script/install-brew)
#    - language runtimes via `mise install`
#    - VS Code extensions, macOS defaults, Vim plugins
./script/strap-after-setup
```

The Brewfile lives in a separate repo:
[homebrew-brewfile](https://github.com/webdizz/homebrew-brewfile) (macOS),
[linuxbrew-brewfile](https://github.com/webdizz/linuxbrew-brewfile) (Ubuntu).
