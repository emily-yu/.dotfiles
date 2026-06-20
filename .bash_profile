# Source shared utilities
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
source "$DOTFILES_DIR/.shared-utils.sh"

# --- Git aliases ---
# Status / info
alias gs="git status"
alias gw="git show"
alias gb="git branch"
alias gbm="git branch -m"

# Commit
alias gc="git commit"
alias gca="git commit --amend"
alias gcm="git commit -m"
alias gcam="git add --all && git commit -m"

# Stage / diff
alias ga="git add"
alias gA="git add -A"
alias gd="git diff"
alias gdd="git diff --staged"

# Branch / checkout
alias gco="git checkout"
alias gcb="git checkout -b"
alias gcom="git checkout master"
alias gomp="git checkout master && git pull"
alias gcoa="git checkout alpha"
alias goap="git checkout alpha && git pull"

# Push / pull / rebase
alias gp="git push --follow-tags"
alias gpr="git pull --rebase"
alias grc="git rebase --continue"
alias grs="git rebase --skip"

# Stash
alias gst="git stash"
alias gsa="git stash apply"

# --- Convenience aliases (kept as shortcuts to canonical aliases above) ---
alias go="gco"
alias gob="gcb"
alias gom="gcom"
alias goa="gcoa"
alias gacm="gcam"
alias qga="ga"
alias qgd="gd"
alias qgdd="gdd"

# --- Language aliases ---
alias python="python3"
alias pipi="python3 -m pip install \"\$@\" --user"
