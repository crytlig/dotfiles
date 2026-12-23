#!/bin/zsh

## Terraform
alias tf='terraform'
alias tfa='terraform apply'
alias tfaa='terraform apply -auto-approve'
alias tfc='terraform console'
alias tfd='terraform destroy'
alias tfda='terraform destroy -auto-approve'
alias tfi='terraform init'
alias tfip='terraform init && terraform plan'
alias tfp='terraform plan'

# git
alias g='git'
alias ga='git add'
alias gb='git branch'
alias gba='git branch --all'
alias gc='git commit --verbose'
alias gcm='git checkout main'
alias gco='git checkout'
alias gd='git diff'
alias gfa='git fetch --all --tags --prune'
alias gl='git pull'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpr='git pull --rebase'
alias gpu='git push upstream'
alias gsb='git status --short --branch'
alias gsh='git show'
alias gss='git status --short'
alias gst='git status'

# gh cli
alias ghs='gh auth switch'

# worktrunk
alias wtl='wt list'
alias wtm='wt switch main'
alias wtr='wt remove'
alias wts='wt switch'

# kube
alias kdev='kubectl config use-context k8sdev'
alias kpro='kubectl config use-context k8sprod'
alias argo='argocd'

myip() {
  local ip=$(curl -s icanhazip.com)

  if [ $(uname) = "Darwin" ]; then
    echo $ip | tee >(pbcopy)
  else
    echo "$ip" | tee >(xclip -selection clipboard)
  fi
}

delete_workflow_runs() {
    set -eo pipefail

    error_exit() {
        echo -e "$1" 1>&2
        return 1
    }

    owner_repo=$(gh repo view --json owner,name -q '.owner.login + "/" + .name') || error_exit "Failed to fetch repository information."
    owner=$(echo "$owner_repo" | cut -d'/' -f1) || error_exit "Failed to extract owner."
    repo=$(echo "$owner_repo" | cut -d'/' -f2) || error_exit "Failed to extract repository name."


    workflows=$(gh workflow list --json name,id) || error_exit "Failed to retrieve workflows."
    workflow_name=$(echo "$workflows" | jq -r '.[].name' | gum choose) || error_exit "Workflow selection failed."

    if [ -z "$workflow_name" ]; then
        error_exit "No workflow selected."
    fi

    # F*** JQ and stupid bash syntax
    workflow_id=$(echo "$workflows" | jq -r --arg name "$workflow_name" '.[] | select(.name == $name) | .id') || error_exit "Failed to extract workflow ID."
    echo "Selected Workflow : $workflow_name ($workflow_id)"

    deletions=$(gum choose 1 2 3 5 10 20 25 --header="Choose number of deletions to make")

    echo "Deleting $deletions workflow runs from $workflow_name"
    # F*** this jq and xargs syntax in particular.............
    gh api -X GET "/repos/$owner/$repo/actions/workflows/$workflow_id/runs?per_page=$deletions" | jq '.workflow_runs[] | .id' -r \
    | xargs -t -I{} gh api --silent -X DELETE "/repos/$owner/$repo/actions/runs/{}" || error_exit "Failed to delete workflow run."
}

chat() {
    local harness="pi"
    if [[ $(whoami) == "clr" ]]; then
        harness="claude"
    fi;

    local dir=~/repos/chat
    mkdir -p "$dir"
    (cd "$dir" && "$harness")
}
