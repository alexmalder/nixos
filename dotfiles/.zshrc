# ==============================================================================
# 1. ZINIT SETUP
# ==============================================================================
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d "$ZINIT_HOME" ] && mkdir -p "$(dirname "$ZINIT_HOME")"
[ ! -d "$ZINIT_HOME/.git" ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# ==============================================================================
# 2. PLUGINS
# ==============================================================================
# Pure theme 
zinit ice pick"async.zsh" src"pure.zsh"
zinit light sindresorhus/pure

# Autosuggestions и Syntax Highlighting
zinit ice wait lucid
zinit light zsh-users/zsh-autosuggestions

zinit ice wait lucid
zinit light zdharma-continuum/fast-syntax-highlighting

# ==============================================================================
# 3. FZF
# ==============================================================================
eval "$(fzf --zsh)"

# ==============================================================================
# 4. KEYBINDINGS & ZLE
# ==============================================================================
bindkey '^ ' autosuggest-accept
bindkey '^E' end-of-line

my-backward-delete-word() {
    local WORDCHARS=""
    zle backward-delete-word
}
zle -N my-backward-delete-word
bindkey '^W' my-backward-delete-word

bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word

# ==============================================================================
# 5. ENV VARS & ALIASES
# ==============================================================================
alias vim="nvim"
alias ff='vim $(fzf)'
alias ls="eza"
alias :wq!="exit"

export VISUAL="nvim"
export EDITOR="nvim"
export NNN_OPENER="nvim"
export FZF_DEFAULT_OPTS="--color=bg+:-1,bg:-1,spinner:0,hl:51"
export FZF_DEFAULT_COMMAND="rg --files --hidden -g !.git"
export GOPATH="$HOME/.go"
export PATH="$PATH:$HOME/.go/bin:$GOROOT/bin:$GOPATH/bin:$HOME/.cargo/bin:/usr/local/bin"
export HELM_EXPERIMENTAL_OCI="1"
export PASSWORD_STORE_DIR="$HOME/Git/store"
export LANG=en_US.UTF-8

# ==============================================================================
# 6. COMPLETION & AUTOCORRECT (with cache)
# ==============================================================================
autoload -Uz compinit

# Cache file
local zcompdump_file="${ZDOTDIR:-$HOME}/.zcompdump"

## Compile this
if [[ -s "$zcompdump_file" && (! -s "${zcompdump_file}.zwc" || "$zcompdump_file" -nt "${zcompdump_file}.zwc") ]]; then
    zcompile "$zcompdump_file"
fi

# Re-create cache every 1200 minutes
if [[ -s "$zcompdump_file" ]] && [[ $(find "$zcompdump_file" -mmin +1200 2>/dev/null) ]]; then
    compinit -i
else
    compinit -i -C
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# ==============================================================================
# 7. MISC & FUNCTIONS
# ==============================================================================
setopt AUTO_CD

commit() {
  if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "Error: Not a git repository."
    return 1
  fi

  read "msg?Commit message: "

  if [[ -z "$msg" ]]; then
    echo "Aborted: Commit message cannot be empty."
    return 1
  fi

  local branch=$(git branch --show-current)

  git add . && \
  git commit -m "$msg"
  git push -u origin ${branch}
}

sync_remotes() {
  declare -a local_arr=("nixos" "store" "library" "kubernetes" "zmq-store")

  github_prefix="git@github.com:alexmalder"
  gitea_prefix="https://git.homeserver.local/devopsfaith"
  workdir="$HOME/Infrastructure/git"
  gitea_origin="origin"
  github_origin="github"

  for project in "${local_arr[@]}"; do
    local repo_dir="$workdir/$project"
    local action=""
    local output=""

    # 1. Pull or Clone from Gitea
    if [[ -d "$repo_dir" ]]; then
        action="pull"
        output=$(git -C "$repo_dir" pull "$gitea_origin" main 2>&1) || {
        printf "[%-15s] ❌ Failed during %s: %s\n" "$project" "$action" "${output//$'\n'/ }"
        continue
      }

      # Skip if already up to date (and no unpushed local commits exist)
      if [[ "$output" == *"up to date"* ]] && [[ -z $(git -C "$repo_dir" log "$github_origin/main..main" 2>/dev/null) ]]; then
        printf "[%-15s] ⚪ Skipped (already up to date)\n" "$project"
        continue
      fi
    else
      action="clone"
      output=$(git clone "$gitea_prefix/$project" "$repo_dir" 2>&1) || {
        printf "[%-15s] ❌ Failed during %s: %s\n" "$project" "$action" "${output//$'\n'/ }"
        continue
      }
    fi

    # 2. Add GitHub remote only if it doesn't exist yet
    if ! git -C "$repo_dir" remote get-url "$github_origin" &>/dev/null; then
      git -C "$repo_dir" remote add "$github_origin" "$github_prefix/$project" &>/dev/null
    fi

    # 3. Push to GitHub
    output=$(git -C "$repo_dir" push -u "$github_origin" main 2>&1) || {
      printf "[%-15s] ❌ Failed during push: %s\n" "$project" "${output//$'\n'/ }"
      continue
    }

    # 4. Print success summary
    printf "[%-15s] ✅ Synced (%s -> github)\n" "$project" "$action"
  done
}

passwords() {
  pass edit $(cd ${PASSWORD_STORE_DIR} && find . -type f ! -iname .gpg-id | grep gpg | sed 's/.gpg//g' | sed 's/\.\///g' | fzf)
}
