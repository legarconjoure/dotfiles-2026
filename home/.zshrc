if [[ -n "$CURSOR_SESSION_ID" ]]; then
  eval "$(~/.local/bin/agent shell-integration zsh)"
fi
# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="gallois"

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion. Case
# sensitive completion must be off. _ and - will be interchangeable.
HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git pip python docker aws gcloud kubectl)

# User configuration
export PATH="$HOME/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
# export MANPATH="/usr/local/man:$MANPATH"

source $ZSH/oh-my-zsh.sh

# Starship prompt
eval "$(starship init zsh)"

# zsh plugins (independent)
if [ -f ~/.local/share/zsh/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
  source ~/.local/share/zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [ -f ~/.local/share/zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
  source ~/.local/share/zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
if [ -d ~/.local/share/zsh/zsh-completions ]; then
  fpath=($HOME/.local/share/zsh/zsh-completions/src $fpath)
fi

# eza (ls replacement)
alias ls='eza -la --icons --color=always'
alias ll='eza -l --icons --color=always --no-filesize'
alias lt='eza -R1 --icons --color=always'

# bat (cat replacement)
alias cat='bat --style=plain --color=always'


# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor as vim
export EDITOR='vim'

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
# export SSH_KEY_PATH="~/.ssh/dsa_id"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

set -o emacs

# Ensure Ctrl-L clears screen
bindkey '^L' clear-screen

# man page for bash builtins
bashman() { man bash | less -p "^       $1 "; }

export NEEDRESTART_MODE=a

# Workspace settings
export WORKSPACE=$HOME/workspace

set_dynamo_env() {
    set -a; source "$1"; set +a
}

export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# dynamo
autoload set_dynamo_env

# edit command line
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# source autojump
[ -f /opt/homebrew/etc/profile.d/autojump.sh ] && . /opt/homebrew/etc/profile.d/autojump.sh

# BEGIN ANSIBLE MANAGED BLOCK - YAZI
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}
# END ANSIBLE MANAGED BLOCK - YAZI

. "$HOME/.atuin/bin/env"

eval "$(atuin init zsh)"


# Mole shell completion
if output="$(mole completion zsh 2>/dev/null)"; then eval "$output"; fi

# bun completions
[ -s "/Users/vince/.bun/_bun" ] && source "/Users/vince/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Disable problematic shell features for Cursor Agent
if [[ -n "$CURSOR_AGENT" ]]; then
  # Use minimal prompt
  PROMPT='%~ %# '
  # Disable powerlevel10k if using it
  # Disable oh-my-zsh git plugin if using it
fi
export PATH="/opt/homebrew/bin:$PATH"

# . "$HOME/.local/bin/env"
# export PATH="$HOME/.local/bin:$PATH"

eval "$(zoxide init zsh)"


# opencode
export PATH=/Users/vince/.opencode/bin:$PATH

source $HOME/.local/bin/env

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/vince/.lmstudio/bin"
# End of LM Studio CLI section


# bug reporting tool completion
source /Users/vince/work/dynamo/tools/bug-reporting/_bug_completion.zsh

# linear CLI tool completion
source /Users/vince/work/dynamo/tools/linear/_linear_completion.zsh

# inf tool completion
source /Users/vince/work/dynamo/tools/inference/_inf_completion.zsh

# hermes completion (yes bash only for now)
eval "$(hermes completion bash)"
export PATH="$HOME/.local/bin:$PATH"
source /Users/vince/.safe-chain/scripts/init-posix.sh # Safe-chain Zsh initialization script

# pnpm
export PNPM_HOME="/Users/vince/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# >>> ghostty-terminal-config >>>
# 以下内容由 ghostty-terminal-config 安装脚本自动追加
# 删除方法: 移除从 >>> 到 <<< 之间的所有内容
# ==============================================================================
# 历史记录
# ==============================================================================
# zsh 历史命令配置，autosuggestions 和 fzf 都依赖历史记录
# HISTFILE: 历史记录文件路径
# HISTSIZE: 内存中保留的历史条数
# SAVEHIST: 写入文件的历史条数
# share_history: 多个终端窗口共享历史
# hist_ignore_all_dups: 有重复时只保留最新一条
# hist_ignore_space: 命令前加空格不记录（用于敏感命令）
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt share_history
setopt hist_ignore_all_dups
setopt hist_ignore_space

# ==============================================================================
# zsh-completions | 补全增强
# ==============================================================================
# 扩展 zsh 的 Tab 补全候选列表，支持更多命令的参数补全
# 使用方法: 输入命令后按 Tab 键
# 注意: fpath 必须在 compinit 之前，否则补全定义不会被扫描到
fpath=(/opt/homebrew/share/zsh-completions $fpath)
autoload -Uz compinit && compinit -u
# Tab 补全时显示候选菜单，连续按 Tab 可用光标在列表中移动选择
zstyle ':completion:*' menu select
# 补全大小写不敏感，输入 cd dow 可以补出 Downloads
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# ==============================================================================
# Starship | 终端提示符
# ==============================================================================
# 跨 shell 的提示符工具，显示当前目录、git 分支、语言版本等
# 配置文件: ~/.config/starship.toml（不创建则使用默认样式）
# 注意: 放在 compinit 之后，避免补全系统冲突
eval "$(starship init zsh)"

# ==============================================================================
# fzf | 模糊搜索
# ==============================================================================
# 交互式模糊搜索工具，为 zsh 注册快捷键和补全
# 使用方法:
#   Ctrl+R  模糊搜索历史命令
#   Ctrl+T  模糊搜索当前目录下的文件
#   命令 **<Tab>  触发 fzf 补全，如: cd **<Tab>、kill **<Tab>
source <(fzf --zsh)

# ==============================================================================
# zoxide | 智能目录跳转
# ==============================================================================
# 记录你访问过的目录，根据频率和时间智能匹配
# 使用方法:
#   z foo        跳转到路径包含 "foo" 的最常访问目录
#   z foo bar    匹配同时包含 "foo" 和 "bar" 的路径
#   zi foo       交互模式（配合 fzf 选择）
# 数据文件: ~/.local/share/zoxide/db.zo（自动衰减，无需清理）
# 注意: 不要设置 alias cd="z"，会导致 zoxide 无法正确记录访问
eval "$(zoxide init zsh)"

# ==============================================================================
# Yazi | 终端文件管理器
# ==============================================================================
# 使用方法:
#   yazi       打开文件管理器，退出后留在原目录
#   y          打开文件管理器，退出后自动 cd 到浏览的目录
# 常用键: j/k 上下移动, l 进入, h 返回, q 退出, 空格 选中, d 删除, r 重命名
# 注意: 函数中用 command cat 和 builtin cd 是为了避免被下面的 alias 干扰
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# ==============================================================================
# zsh-autosuggestions | 自动建议
# ==============================================================================
# 根据历史命令在光标后显示灰色建议
# 使用方法: 输入时自动出现灰色提示，按 → 或 Ctrl+F 接受
# 注意: 依赖历史记录，上面的 HISTFILE 配置不能少
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# ==============================================================================
# zsh-syntax-highlighting | 语法高亮
# ==============================================================================
# 命令输入时实时着色：存在的命令绿色，不存在的红色，字符串高亮等
# 注意: 官方要求必须是最后一个被 source 的插件，否则无法正确高亮其他插件的命令
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ==============================================================================
# 快捷键
# ==============================================================================
# Ctrl+F 接受 autosuggestions 的建议（默认是 → 键，Ctrl+F 更顺手）
bindkey '^F' autosuggest-accept

# ==============================================================================
# 别名
# ==============================================================================
# eza | 替代 ls，支持彩色输出、文件图标、目录优先
# 使用方法: ls 普通列表, ll 详细列表, lt 树形视图
alias ls="eza --icons --group-directories-first"
alias ll="eza -l --icons --sort=name"
alias lt="eza --tree --icons --level=2"

# bat | 替代 cat，支持语法高亮
# 使用方法: cat 文件名（实际调用 bat）
# 注意: --paging=never 禁用分页，--style=plain 去掉行号等装饰，只保留语法高亮
alias cat="bat --paging=never --style=plain"
# <<< ghostty-terminal-config <<<
# oMLX: CLI shim path begin
case ":$PATH:" in
  *":$HOME/.omlx/bin:"*) ;;
  *) export PATH="$HOME/.omlx/bin:$PATH" ;;
esac
# oMLX: CLI shim path end

# fnm
FNM_PATH="/opt/homebrew/opt/fnm/bin"
if [ -d "$FNM_PATH" ]; then
  eval "$(fnm env --shell zsh)"
fi

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

path=("${HOME}/.juliaup/bin" $path)
export PATH
# Tab completion for juliaup and julia channel selection
[ -f "${HOME}/.julia/juliaup/completions/zsh.zsh" ] && source "${HOME}/.julia/juliaup/completions/zsh.zsh"

# <<< juliaup initialize <<<

. ~/.ai-aliases

# >>> browser-use terminal installer >>>
unalias browser 2>/dev/null || true
alias browser="/Users/vince/.local/bin/browser"
# <<< browser-use terminal installer <<<

# Added by MTPLX.app — terminal command
export PATH="$HOME/.mtplx/bin:$PATH"

export PATH="/Users/vince/.bend/bin:$PATH"

# >>> Magnitude CLI PATH >>>
case "$PATH" in
  "$HOME/.magnitude/bin"|"$HOME/.magnitude/bin":*) ;;
  *) export PATH="$HOME/.magnitude/bin:$PATH" ;;
esac
# <<< Magnitude CLI PATH <<<

export PATH="$HOME/.blood/bin:$PATH"
export BAT_THEME=Foxberry

# Foxberry shell colors (eza/fzf/fast-syntax-highlighting)
source /Users/vince/.config/foxberry/themes/shell/foxberry.zsh 2>/dev/null || true

export PATH="$HOME/.ftlc/bin:$PATH"
