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
zinit light zsh-users/zsh-autosuggestions
#zinit ice wait lucid
zinit light zdharma-continuum/fast-syntax-highlighting

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
ZSH_AUTOSUGGEST_USE_ASYNC=true
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_DELAY=0.2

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
alias ll="eza --icons -la --no-time --octal-permissions --no-permissions"
alias :wq!="exit"
alias nixos-release="sudo nixos-rebuild switch 2>&1 | nom"

export VISUAL="nvim"
export EDITOR="nvim"
export NNN_OPENER="nvim"
export FZF_DEFAULT_OPTS="--color=bg+:-1,bg:-1,spinner:0,hl:51"
export FZF_DEFAULT_COMMAND="rg --files --hidden -g !.git"
export HELM_EXPERIMENTAL_OCI="1"
export LANG="en_US.UTF-8"
export VAULT_ADDR="https://vault.homeserver.local"
export PASSAGE_DIR="$HOME/Git/agenix"
export PASSAGE_IDENTITIES_FILE="$HOME/.ssh/agenix"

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
zstyle ':completion:*' completer _complete _match
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:approximate:*' max-errors 1 numeric
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# ==============================================================================
# 7. MISC & FUNCTIONS
# ==============================================================================

# Change directory by typing its path without 'cd'
setopt AUTOCD

# --- Zsh History Settings ---
# Stores up to 100,000 commands in ~/.zsh_history, shares them across sessions in real time,
# strips duplicates and extra spaces, ignores space-prefixed commands, and requires confirmation before execution.

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt SHARE_HISTORY
setopt HIST_VERIFY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

commit() {
  git status --short --untracked-files=all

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
  local gitea="git@git.homeserver.local:devopsfaith"
  local workdir="$HOME/Infrastructure/git"
  local default_branch="main"

  # project branch [force]
  local -a projects=(
    "nixos main"
    "agenix main"
    "library main"
    "kubernetes release force"
    "zmq-store main"
  )

  # Remote name -> URL prefix
  declare -A mirrors=(
    [github]="git@github.com:alexmalder"
    [gitlab]="git@gitlab.com:devopsfaith"
  )
  local -a mirror_order=(github gitlab)

  local project branch force repo remote url output
  local ahead behind action

  for entry in "${projects[@]}"; do
    read -r project branch force <<< "$entry"
    branch="${branch:-$default_branch}"
    repo="$workdir/$project"

    printf '\n========== %s [%s] ==========\n' "$project" "$branch"

    # 1. Clone or update from Gitea
    if [[ ! -d "$repo/.git" ]]; then
      action="clone"

      if ! output=$(git clone -b "$branch" "$gitea/$project" "$repo" 2>&1); then
        printf "[%-15s] ❌ Clone failed: %s\n" \
          "$project" "$output"
        continue
      fi
    else
      action="pull"

      git -C "$repo" checkout "$branch" &>/dev/null ||
        git -C "$repo" checkout -b "$branch" "origin/$branch" &>/dev/null || {
          printf "[%-15s] ❌ Checkout failed\n" "$project"
          continue
        }

      if ! output=$(git -C "$repo" pull --ff-only origin "$branch" 2>&1); then
        printf "[%-15s] ❌ Gitea pull failed: %s\n" \
          "$project" "$output"
        continue
      fi
    fi

    printf "[%-15s] ✅ %s from Gitea\n" "$project" "$action"

    # 2. Synchronize all mirrors
    for remote in "${mirror_order[@]}"; do
      url="${mirrors[$remote]}/$project.git"

      # Ensure remote exists and URL is correct
      git -C "$repo" remote get-url "$remote" &>/dev/null &&
        git -C "$repo" remote set-url "$remote" "$url" ||
        git -C "$repo" remote add "$remote" "$url"

      # Fetch current remote state
      if ! output=$(git -C "$repo" fetch "$remote" 2>&1); then
        printf "[%-15s] ❌ %s fetch failed: %s\n" \
          "$project" "$remote" "$output"
        continue
      fi

      # Calculate commits to push and commits on remote only
      ahead=""
      behind=""

      if git -C "$repo" show-ref --verify --quiet \
        "refs/remotes/$remote/$branch"; then

        ahead=$(git -C "$repo" log --oneline \
          "$remote/$branch..$branch")

        behind=$(git -C "$repo" log --oneline \
          "$branch..$remote/$branch")
      else
        ahead=$(git -C "$repo" log --oneline "$branch")
      fi

      # Preview
      if [[ -z "$ahead" && -z "$behind" ]]; then
        printf "[%-15s] ⚪ %s up to date\n" "$project" "$remote"
        continue
      fi

      printf "\n[%-15s] → %s\n" "$project" "$remote"

      if [[ -n "$ahead" ]]; then
        printf "  📤 Commits to push:\n"
        printf '%s\n' "$ahead" | sed 's/^/    /'
      else
        printf "  📤 No new commits\n"
      fi

      if [[ -n "$behind" ]]; then
        printf "  ⚠️ Commits only on remote:\n"
        printf '%s\n' "$behind" | sed 's/^/    /'
      fi

      # Skip push if nothing to send (unless force is requested)
      if [[ -z "$ahead" && "$force" != "force" ]]; then
        printf "[%-15s] ⚪ Nothing to push\n" "$project"
        continue
      fi

      # 3. Push
      if [[ "$force" == "force" ]]; then
        output=$(git -C "$repo" push \
          --force-with-lease "$remote" "$branch" 2>&1)
      else
        output=$(git -C "$repo" push \
          "$remote" "$branch" 2>&1)
      fi

      if [[ $? -eq 0 ]]; then
        printf "[%-15s] ✅ Pushed to %s\n" "$project" "$remote"
      else
        printf "[%-15s] ❌ Push to %s failed: %s\n" \
          "$project" "$remote" "$output"
      fi
    done
  done

  printf '\n========== Sync completed ==========\n'
}


passwords() {
  pass edit $(cd ${PASSWORD_STORE_DIR} && find . -type f ! -iname .gpg-id | grep gpg | sed 's/.gpg//g' | sed 's/\.\///g' | fzf)
}
