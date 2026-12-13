# shellcheck shell=bash
# Interactive bash setup, from the dotfiles repo: applying it overwrites local
# changes. Sourced from /etc/bash.bashrc (system scope: every account) or from
# ~/.bashrc (user scope); the tools' configs sit next to this file. Put
# machine-only settings in ~/.config/bash/local.sh, which is never deployed.

[[ $- == *i* ]] || return
[[ -n ${DOTFILES_DIR:-} ]] && return   # both scopes on one machine: load once
DOTFILES_DIR=$(dirname "${BASH_SOURCE[0]}")

# --- PATH and tools --------------------------------------------------------
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$PATH" ;; esac
export PATH
if command -v mise >/dev/null; then
  eval "$(mise activate bash)"
  eval "$(mise hook-env -s bash)"   # tools on PATH now, not at the first prompt
fi

export EDITOR=nvim VISUAL=nvim
export LESS=-R

# --- History ----------------------------------------------------------------
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T  '
shopt -s histappend checkwinsize globstar

# --- Completion (Arch's ~/.bashrc does not load it; Debian's does) -----------
if ! declare -F _init_completion >/dev/null && [[ -r /usr/share/bash-completion/bash_completion ]]; then
  . /usr/share/bash-completion/bash_completion
fi

# --- Monokai-og colours (the Zed terminal theme) ----------------------------

# LS_COLORS, the same palette as eza/theme.yml: dust and fd take their file
# colours from it (as do ls and tree), and would otherwise use the
# terminal's own blue for directories.
_dotfiles_ls_colors="di=1;38;2;102;217;239:ln=38;2;174;129;255:or=38;2;249;38;114:mi=38;2;249;38;114:pi=38;2;117;113;94:so=38;2;117;113;94:bd=38;2;230;219;116:cd=38;2;230;219;116:ex=1;38;2;166;226;46:su=38;2;253;151;31:sg=38;2;253;151;31:st=1;38;2;102;217;239:ow=1;38;2;102;217;239:tw=1;38;2;102;217;239:\
*.tar=38;2;253;151;31:*.tgz=38;2;253;151;31:*.gz=38;2;253;151;31:*.bz2=38;2;253;151;31:*.xz=38;2;253;151;31:*.zst=38;2;253;151;31:*.zip=38;2;253;151;31:*.7z=38;2;253;151;31:*.rar=38;2;253;151;31:*.deb=38;2;253;151;31:*.rpm=38;2;253;151;31:\
*.png=38;2;174;129;255:*.jpg=38;2;174;129;255:*.jpeg=38;2;174;129;255:*.gif=38;2;174;129;255:*.webp=38;2;174;129;255:*.svg=38;2;174;129;255:*.ico=38;2;174;129;255:*.avif=38;2;174;129;255:*.mp4=38;2;174;129;255:*.mkv=38;2;174;129;255:*.webm=38;2;174;129;255:*.mov=38;2;174;129;255:*.avi=38;2;174;129;255:\
*.mp3=38;2;102;217;239:*.flac=38;2;102;217;239:*.ogg=38;2;102;217;239:*.opus=38;2;102;217;239:*.wav=38;2;102;217;239:*.m4a=38;2;102;217;239:\
*.md=38;2;230;219;116:*.pdf=38;2;230;219;116:*.txt=38;2;230;219;116:*.odt=38;2;230;219;116:*.docx=38;2;230;219;116:\
*.gpg=38;2;249;38;114:*.asc=38;2;249;38;114:*.age=38;2;249;38;114:*.pem=38;2;249;38;114:*.key=38;2;249;38;114:\
*.tmp=38;2;117;113;94:*.bak=38;2;117;113;94:*.swp=38;2;117;113;94:*.o=38;2;117;113;94:*.pyc=38;2;117;113;94:*.lock=38;2;117;113;94:*.log=38;2;117;113;94"
export LS_COLORS=$_dotfiles_ls_colors

# Debian's ~/.bashrc sets LS_COLORS again (dircolors), after this file in the
# system scope: give dust and fd ours whatever the variable has become. eza
# puts LS_COLORS above its theme, so it gets none.
command -v eza >/dev/null && eza() { LS_COLORS='' command eza "$@"; }
command -v dust >/dev/null && dust() { LS_COLORS=$_dotfiles_ls_colors command dust "$@"; }
command -v fd >/dev/null && fd() { LS_COLORS=$_dotfiles_ls_colors command fd "$@"; }
export EZA_CONFIG_DIR=$DOTFILES_DIR/eza
export STARSHIP_CONFIG=$DOTFILES_DIR/starship.toml

# Remote session: the prompt then shows the hostname. `sudo -i` drops
# SSH_CONNECTION, so an sshd among the ancestors counts too.
_dotfiles_remote() {
  [ -n "${SSH_CONNECTION:-}" ] && return 0
  local pid=$PPID comm stat
  while [ "${pid:-0}" -gt 1 ]; do
    read -r comm 2>/dev/null <"/proc/$pid/comm" || return 1
    case $comm in sshd*) return 0 ;; esac
    read -r stat 2>/dev/null <"/proc/$pid/stat" || return 1
    read -r _ pid _ <<<"${stat##*) }" # "pid (comm) state ppid …"
  done
  return 1
}
if _dotfiles_remote; then export DOTFILES_REMOTE=1; else unset DOTFILES_REMOTE; fi
unset -f _dotfiles_remote

# bat: syntax highlighting, and coloured man pages through it
export BAT_THEME="Monokai Extended Origin"
if command -v bat >/dev/null; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT="-c"
fi

# fzf: colours, fd for the file lists, bat/eza previews
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --border=rounded --info=inline-right \
  --color=fg:#f8f8f2,bg:-1,hl:#f92672,fg+:#f8f8f2,bg+:#3e3d32,hl+:#f92672:bold \
  --color=info:#75715e,prompt:#66d9ef,pointer:#f92672,marker:#a6e22e,spinner:#ae81ff \
  --color=header:#75715e,border:#49483e,label:#e6db74,query:#f8f8f2,gutter:-1"
export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git"
export FZF_ALT_C_OPTS="--preview 'eza -1 --color=always --icons=always {}'"

# --- Prompt and helpers -----------------------------------------------------
command -v starship >/dev/null && eval "$(starship init bash)"
# cd learns, cdi picks. Not for coding agents: their shells call cd blindly.
[[ -z ${CLAUDECODE:-} ]] && command -v zoxide >/dev/null && eval "$(zoxide init bash --cmd cd)"
command -v fzf >/dev/null && eval "$(fzf --bash)"                     # Ctrl-R, Ctrl-T, Alt-C

# --- Aliases ----------------------------------------------------------------
if command -v eza >/dev/null; then
  alias l='eza -lg --git --icons=auto --group-directories-first'
  alias ll='eza -lag --git --icons=auto --group-directories-first'
  alias lt='eza --tree --level=2 --icons=auto'
else
  alias l='ls -lh --color=auto --group-directories-first'
  alias ll='ls -lah --color=auto --group-directories-first'
fi
alias ip='ip -color=auto'
alias diff='diff --color=auto'
alias grep='grep --color=auto'
alias vi=nvim
alias nv=nvim
alias sc=systemctl
# procs has no system-wide config: point it at ours.
alias procs='procs --load-config "$DOTFILES_DIR/procs.toml"'
# btop keeps its settings per account (it saves them from its UI): ours are
# only the starting point of an account without any, and the theme's home.
btop() {
  [[ -e ~/.config/btop/btop.conf ]] ||
    install -D -m 0644 "$DOTFILES_DIR/btop/btop.conf" ~/.config/btop/btop.conf
  command btop --themes-dir "$DOTFILES_DIR/btop/themes" "$@"
}

# Services of a rootless podman user: `ujctl infra status caddy`,
# `ujournal infra caddy -f`. Only where systemd user managers exist.
ujctl() { local u=$1; shift; sudo systemctl --user -M "$u@" "$@"; }
ujournal() { local u=$1 unit=$2; shift 2; sudo journalctl _UID="$(id -u "$u")" _SYSTEMD_USER_UNIT="$unit.service" "$@"; }

# --- Profiles and machine-only -----------------------------------------------
# Profiles (workstation…) deploy ~/.config/bash/<profile>.sh; local.sh is yours.
for _f in ~/.config/bash/*.sh; do
  # shellcheck source=/dev/null
  [[ -r $_f ]] && . "$_f"
done
unset _f
