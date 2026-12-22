dotfiles
========

.files used by myself

Usage
========

Order matters: Homebrew and the Brewfile come first, because `script/strap-after-setup`
relies on tools they install (e.g. `mise` for Node/Java/Python/Terraform).
The Brewfile lives in a separate repo, not in this one.

```bash
# 1. Install Homebrew (macOS; on Ubuntu this installs Linuxbrew)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install.sh)"

# 2. Clone the Brewfile repo and install packages
#    (Ubuntu: https://github.com/webdizz/linuxbrew-brewfile ~/.linuxbrew-brewfile)
git clone https://github.com/webdizz/homebrew-brewfile ~/.homebrew-brewfile
cd ~/.homebrew-brewfile && brew bundle

# 3. Clone dotfiles recursively (submodules: zprezto, Vundle) and symlink them
git clone --recursive https://github.com/webdizz/dotfiles ~/.dotfiles
cd ~/.dotfiles && ./script/setup

# 4. Post-setup: mise install, VS Code extensions, macOS defaults, Vim plugins
./script/strap-after-setup
```
