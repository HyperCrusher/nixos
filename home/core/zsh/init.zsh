export PATH="$HOME/.cargo/bin:$PATH:$HOME/.local/bin"

setopt hist_verify

typeset -g ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#ad8ee6"
typeset -g ZSH_AUTOSUGGEST_STRATEGY=(completion)

if command -v paru >/dev/null 2>&1; then
  alias yay="paru"
  alias update="yay -Syu"
  alias search="yay -Ss"
  alias install="yay -S"
  alias remove="yay -Rns"
fi

if command -v nixos-rebuild >/dev/null 2>&1; then
  alias rebuild="nixos-rebuild switch --sudo --flake $HOME/Repos/nixos"
  alias update="nix flake update --flake $HOME/Repos/nixos && nixos-rebuild switch --sudo --flake $HOME/Repos/nixos"
  alias relaunch="git -C $HOME/Repos/nixos pull && nixos-rebuild boot --sudo --flake $HOME/Repos/nixos && sudo systemctl reboot"
  edit-keys() {
    local file="${1:-personal}"
    (cd "$HOME/Repos/nix-secrets" && SOPS_EDITOR="emacsclient -c" sops "secrets/$file.yaml" && git add -A && git commit -qm "Update $file" && git push -q) \
      && nix flake update nix-secrets --flake "$HOME/Repos/nixos" && rebuild
  }
fi

if command -v emacsclient >/dev/null 2>&1; then
  alias nvim="emacsclient -n"
  alias vi="nvim"
  alias vim="nvim"
  alias e="emacsclient -n"
  alias emacs-rebuild="emacsclient -e '(progn (straight-thaw-versions) (straight-rebuild-all) (kill-emacs))' && emacs --daemon"
  alias emacs-update="emacsclient -e '(progn (straight-pull-all) (straight-rebuild-all) (straight-freeze-versions t) (kill-emacs))' && emacs --daemon"
fi

if command -v cecli >/dev/null 2>&1; then
  alias aider="cecli"
fi

unpack() {
  local archive="$1"
  [[ -f "$archive" ]] || { echo "unpack: not a file: $archive" >&2; return 1; }

  local file
  file=$(basename "$archive")
  local target_dir="$file"

  local ext
  for ext in .tar.gz .tar.zst .tar.bz2 .tar.xz .tar.lz .tar.lzma \
             .tgz .tbz2 .txz .zip .rar .7z .gz .bz2 .xz .zst \
             .iso .jar; do
    if [[ "$target_dir" == *"$ext" ]]; then
      target_dir="${target_dir%$ext}"
      break
    fi
  done

  [[ -n "$target_dir" ]] || target_dir="unpacked"

  command mkdir -p "$target_dir"

  local password=""
  if ! command 7z t "$archive" -p >/dev/null 2>&1; then
    printf "Password: "
    read -s password
    echo
  fi

  if [[ -n "$password" ]]; then
    command 7z x "$archive" -o"$target_dir" -bso0 -p"$password"
  else
    command 7z x "$archive" -o"$target_dir" -bso0
  fi

  eza
}

if [[ "$INSIDE_EMACS" == *vterm* ]]; then
    export EDITOR="emacsclient -c"
    vterm_printf() {
        if [ -n "$TMUX" ] \
            && { [ "${TERM%%-*}" = "tmux" ] \
                || [ "${TERM%%-*}" = "screen" ]; }; then
            printf "\eptmux;\e\e]%s\007\e\\" "$1"
        elif [ "${TERM%%-*}" = "screen" ]; then
            printf "\ep\e]%s\007\e\\" "$1"
        else
            printf "\e]%s\e\\" "$1"
        fi
    }

    vterm_cmd() {
        local vterm_elisp=""
        while [ $# -gt 0 ]; do
            vterm_elisp="$vterm_elisp""$(printf '"%s" ' "$(printf "%s" "$1" | sed -e 's|\\|\\\\|g' -e 's|"|\\"|g')")"
            shift
        done
        vterm_printf "51;E$vterm_elisp"
    }

    ff() {
        vterm_cmd find-file "${@:-.}"
    }

    vterm_prompt_end() {
        vterm_printf "51;A$USER@${HOST%%.*}:$PWD" > /dev/tty
    }

    autoload -Uz add-zsh-hook
    add-zsh-hook precmd vterm_prompt_end
fi

eza

bindkey -M emacs '^[[A' history-substring-search-up
bindkey -M viins '^[[A' history-substring-search-up
bindkey -M vicmd '^[[A' history-substring-search-up

bindkey -M emacs '^[[B' history-substring-search-down
bindkey -M viins '^[[B' history-substring-search-down
bindkey -M vicmd '^[[B' history-substring-search-down

bindkey -M emacs '^[OA' history-substring-search-up
bindkey -M viins '^[OA' history-substring-search-up
bindkey -M vicmd '^[OA' history-substring-search-up

bindkey -M emacs '^[OB' history-substring-search-down
bindkey -M viins '^[OB' history-substring-search-down
bindkey -M vicmd '^[OB' history-substring-search-down

HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1

export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

if [[ -d /opt/vintagestory ]]; then
  export VINTAGE_STORY=/opt/vintagestory
fi

[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

term=xterm-256color
