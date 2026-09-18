alias gb="git branch"
alias gp="git pull"
alias gs="git status"
alias gl="git log"

gm() {
  if git branch | grep -q '^[* ]*master$'; then
    git checkout master
  else
    git checkout main
  fi
}

gc() {
  git branch --merged main \
    | sed 's/^[*+ ]*//' \
    | grep -v '^main$' \
    | while read -r branch; do
        git branch -d "$branch"
      done

  git fetch --all --prune
}

login_all() {
  local missing_commands=()
  for command_name in gcloud firebase; do
    (( $+commands[$command_name] )) || missing_commands+=("$command_name")
  done
  if (( ${#missing_commands[@]} > 0 )); then
    printf 'Missing commands: %s\n' "${missing_commands[*]}" >&2
    return 127
  fi

  if ! (gcloud auth application-default login && gcloud auth login && firebase login --reauth); then
    echo "If you get: \`ERROR: There was a problem with web authentication.\`, try to invoke the command \`gcloud auth revoke --all\` and run \`login_all\` again"
  fi
}

if (( $+commands[podman] )); then
  alias docker="podman"

  docker_rm() {
    local container
    podman ps -aq -f status=exited | while IFS= read -r container; do
      [[ -n $container ]] && podman rm "$container"
    done
  }

  docker_rmi() {
    local image
    podman images -q -f 'dangling=true' | while IFS= read -r image; do
      [[ -n $image ]] && podman rmi "$image"
    done
  }

  docker_clean() {
    docker_rm && docker_rmi
  }
fi

bd() {
  if [[ "${1:-}" == "dolt" || "${1:-}" == "bootstrap" ]]; then
    GOOGLE_APPLICATION_CREDENTIALS="$HOME/.config/gcloud/beads-dolt.json" \
      command bd "$@"
  else
    command bd "$@"
  fi
}

if (( $+commands[lsof] )); then
  listeners() {
    lsof -nP -iTCP:"$@" -sTCP:LISTEN
  }
else
  listeners() {
    printf 'listeners: lsof is not installed\n' >&2
    return 127
  }
fi

add_secret_version() {
  local project="$1" secret="$2" value
  read -rs "value?Value for ${project}/${secret}: "
  printf '\n'
  printf '%s' "$value" |
    gcloud secrets versions add "$secret" \
      --project="$project" \
      --data-file=-
  unset value
}
