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

_login_all_set_reminder() {
  /usr/bin/osascript <<'APPLESCRIPT'
set alertTime to (current date) + (24 * hours)
set reminderTitle to "Renew Google Cloud login"
set reminderNotes to "Run login_all in a terminal to renew Google Cloud and Firebase."

tell application "Reminders"
    set targetList to default list
    if name of container of targetList is not "iCloud" then
        error "Set your default Reminders list to an iCloud list."
    end if

    tell targetList
        set matchingReminders to every reminder whose name is reminderTitle and body is reminderNotes
        if matchingReminders is {} then
            make new reminder with properties {name:reminderTitle, body:reminderNotes, due date:alertTime, remind me date:alertTime}
        else
            set targetReminder to item 1 of matchingReminders
            set completed of targetReminder to false
            set due date of targetReminder to alertTime
            set remind me date of targetReminder to alertTime
        end if
    end tell
end tell

return alertTime as text
APPLESCRIPT
}

login_all() {
  local missing_commands=()
  local command_name reminder_time login_status
  for command_name in gcloud firebase; do
    (( $+commands[$command_name] )) || missing_commands+=("$command_name")
  done
  if (( ${#missing_commands[@]} > 0 )); then
    printf 'Missing commands: %s\n' "${missing_commands[*]}" >&2
    return 127
  fi

  (
    gcloud auth login --update-adc || exit $?
    if [[ $OSTYPE == darwin* ]]; then
      if reminder_time=$(_login_all_set_reminder); then
        printf 'iCloud reminder set for %s\n' "$reminder_time"
      else
        printf 'login_all: Could not schedule the iCloud reminder.\n' >&2
      fi
    fi
    firebase login --reauth
  ) || {
    login_status=$?
    echo "If you get: \`ERROR: There was a problem with web authentication.\`, try to invoke the command \`gcloud auth revoke --all\` and run \`login_all\` again"
    return "$login_status"
  }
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
