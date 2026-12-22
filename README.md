dotfiles
========

.files used by myself

Usage
========

```bash
# 1. Clone recursively (submodules: zprezto, Vundle) and symlink dotfiles
git clone --recursive https://github.com/webdizz/dotfiles ~/.dotfiles
cd ~/.dotfiles && ./script/setup

# 2. Post-setup (idempotent). Installs, in order:
#    - Homebrew (if missing) + Brewfile repo cloned to ~/.homebrew-brewfile
#      (Ubuntu: ~/.linuxbrew-brewfile) + `brew bundle`
#    - language runtimes via `mise install`
#    - VS Code extensions, macOS defaults, Vim plugins
./script/strap-after-setup
```

The Brewfile lives in a separate repo:
[homebrew-brewfile](https://github.com/webdizz/homebrew-brewfile) (macOS),
[linuxbrew-brewfile](https://github.com/webdizz/linuxbrew-brewfile) (Ubuntu).
