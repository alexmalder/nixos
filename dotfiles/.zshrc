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
  # Список проектов
  declare -a projects=("nixos" "agenix" "library" "kubernetes" "zmq-store")

  # Маппинг нестандартных веток (для остальных по умолчанию используется main)
  declare -A custom_branches=(
    ["kubernetes"]="release"
  )
  local default_branch="main"

  local github_prefix="git@github.com:alexmalder"
  local gitea_prefix="git@git.homeserver.local:devopsfaith"
  local workdir="$HOME/Infrastructure/git"
  local gitea_origin="origin"
  local github_origin="github"

  for project in "${projects[@]}"; do
    local repo_dir="$workdir/$project"
    local branch="${custom_branches[$project]:-$default_branch}"
    local action=""
    local output=""

    # 1. Pull или Clone из Gitea
    if [[ -d "$repo_dir" ]]; then
      action="pull"
      
      # Убеждаемся, что находимся на нужной ветке (на случай переключения с main на release)
      git -C "$repo_dir" checkout "$branch" &>/dev/null || git -C "$repo_dir" checkout -b "$branch" "$gitea_origin/$branch" &>/dev/null

      output=$(git -C "$repo_dir" pull "$gitea_origin" "$branch" 2>&1) || {
        printf "[%-15s] ❌ Failed during %s (%s): %s\n" "$project" "$action" "$branch" "${output//$'\n'/ }"
        continue
      }

      # Пропускаем, если изменений нет и нечего пушить в GitHub
      if [[ "$output" == *"up to date"* ]] && [[ -z $(git -C "$repo_dir" log "$github_origin/$branch..$branch" 2>/dev/null) ]]; then
        printf "[%-15s] ⚪ Skipped (%s is up to date)\n" "$project" "$branch"
        continue
      fi
    else
      action="clone"
      # Клонируем сразу нужную ветку (-b)
      output=$(git clone -b "$branch" "$gitea_prefix/$project" "$repo_dir" 2>&1) || {
        printf "[%-15s] ❌ Failed during %s (%s): %s\n" "$project" "$action" "$branch" "${output//$'\n'/ }"
        continue
      }
    fi

    # 2. Добавляем remote GitHub, если его еще нет
    if ! git -C "$repo_dir" remote get-url "$github_origin" &>/dev/null; then
      git -C "$repo_dir" remote add "$github_origin" "$github_prefix/$project" &>/dev/null
    fi

    # 3. Пушим целевую ветку в GitHub
    output=$(git -C "$repo_dir" push -u "$github_origin" "$branch" 2>&1) || {
      printf "[%-15s] ❌ Failed during push (%s): %s\n" "$project" "$branch" "${output//$'\n'/ }"
      continue
    }

    # 4. Итоговый статус с указанием ветки
    printf "[%-15s] ✅ Synced (%s [%s] -> github)\n" "$project" "$action" "$branch"
  done
}

passwords() {
  pass edit $(cd ${PASSWORD_STORE_DIR} && find . -type f ! -iname .gpg-id | grep gpg | sed 's/.gpg//g' | sed 's/\.\///g' | fzf)
}
