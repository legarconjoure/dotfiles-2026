# dotfiles

Version-controlled home config. Layout mirrors `$HOME` under `home/`.

## Setup (new machine)

```sh
brew install stow git
git clone <this-repo> ~/dotfiles
cd ~/dotfiles
stow home          # symlinks home/* into $HOME
stow -R home       # re-run after adding/removing files
```

Unstow with `stow -D home`.

## Contents

| Path | What |
|---|---|
| `.zshrc`, `.zprofile`, `.bashrc`, `.bash-preexec.sh`, `.profile` | shell |
| `.tmux.conf`, `.starship-zsh-init` | terminal |
| `.vimrc`, `.config/nvim` | editor |
| `.gitconfig`, `.config/gh` | git |
| `.config/{atuin,bat,fish,ghostty,htop,kitty,zed,zellij,yazi}` | tool config |
| `.agents/skills` | agent skills |
| `.claude/{CLAUDE.md,RTK.md,settings.json,hooks,skills}` | Claude Code |
| `.pi/agent/{AGENTS.md,mcp.json,extensions}` | pi |
| `.ssh/config` | ssh (keys stay out of repo) |
| `.splashd` | splashd models, conf files, binary (logs and pid stay out) |

## Excluded on purpose

- Caches/data: `.cache`, `.local`, `.npm`, `.bun`, `.cargo`, `.rustup`, `.oh-my-zsh`, history files, `.zcompdump*`
- Machine-specific: `.ssh` keys, `.claude.json`, `.claude/transcripts`, `.DS_Store`
- Regenerated: `.CFUserTextEncoding`, `gtk-*`

## Conventions

- One package (`home`), files at repo root mirror `$HOME`.
- No secrets except `.ssh/config` and `.config/gh` (check tokens before sharing).
- Update this README when contents change.