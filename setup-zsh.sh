#!/usr/bin/env bash
set -Eeuo pipefail

log() {
  printf '\n==> %s\n' "$*"
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

run_privileged() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not root."

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
oh_my_zsh_dir=${ZSH:-"$HOME/.oh-my-zsh"}
custom_dir="$oh_my_zsh_dir/custom"
plugin_dir="$custom_dir/plugins"
theme_dir="$custom_dir/themes"

case $(uname -s) in
Darwin)
  platform=macos
  ;;
Linux)
  [[ -r /etc/os-release ]] || die "Cannot identify the Linux distribution."
  # shellcheck disable=SC1091
  source /etc/os-release
  [[ ${ID:-} == ubuntu ]] ||
    die "This installer supports macOS and Ubuntu (found ${PRETTY_NAME:-unknown})."
  platform=ubuntu
  ;;
*)
  die "This installer supports macOS and Ubuntu only."
  ;;
esac

required_commands=(curl git zsh direnv)
missing_commands=()
for required_command in "${required_commands[@]}"; do
  command -v "$required_command" >/dev/null 2>&1 ||
    missing_commands+=("$required_command")
done

if ((${#missing_commands[@]} > 0)); then
  log "Installing missing dependencies: ${missing_commands[*]}"
  case $platform in
  macos)
    command -v brew >/dev/null 2>&1 ||
      die "Homebrew is required on macOS: https://brew.sh/"
    brew install "${missing_commands[@]}"
    ;;
  ubuntu)
    command -v sudo >/dev/null 2>&1 || die "sudo is required on Ubuntu."
    run_privileged apt-get update
    run_privileged env DEBIAN_FRONTEND=noninteractive \
      apt-get install -y "${missing_commands[@]}"
    ;;
  esac
fi

zsh_cmd=$(command -v zsh)

if [[ -d $oh_my_zsh_dir ]]; then
  log "Oh My Zsh is already installed"
else
  log "Installing Oh My Zsh"
  ZSH="$oh_my_zsh_dir" RUNZSH=no CHSH=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    "" --unattended
fi

mkdir -p "$plugin_dir" "$theme_dir"

install_repository() {
  local repository_name=$1
  local repository_url=$2
  local destination=$3

  if [[ -d $destination/.git ]]; then
    log "Updating $repository_name"
    git -C "$destination" pull --ff-only
  elif [[ -e $destination ]]; then
    die "$destination exists but is not a Git checkout."
  else
    log "Installing $repository_name"
    git clone --depth=1 "$repository_url" "$destination"
  fi
}

install_repository \
  powerlevel10k \
  https://github.com/romkatv/powerlevel10k.git \
  "$theme_dir/powerlevel10k"
install_repository \
  k \
  https://github.com/supercrabtree/k \
  "$plugin_dir/k"
install_repository \
  zsh-autosuggestions \
  https://github.com/zsh-users/zsh-autosuggestions \
  "$plugin_dir/zsh-autosuggestions"
install_repository \
  zsh-completions \
  https://github.com/zsh-users/zsh-completions \
  "$plugin_dir/zsh-completions"
install_repository \
  zsh-history-substring-search \
  https://github.com/zsh-users/zsh-history-substring-search \
  "$plugin_dir/zsh-history-substring-search"
install_repository \
  zsh-syntax-highlighting \
  https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "$plugin_dir/zsh-syntax-highlighting"

link_config() {
  local source=$1
  local target=$2

  if [[ -L $target && $target -ef $source ]]; then
    return
  fi

  if [[ -e $target || -L $target ]]; then
    local backup="${target}.before-zsh-config"
    if [[ -e $backup || -L $backup ]]; then
      backup="${backup}.$(date +%Y%m%d%H%M%S)"
    fi
    mv "$target" "$backup"
    log "Moved existing $target to $backup"
  fi

  ln -s "$source" "$target"
}

log "Linking zsh configuration"
mkdir -p "$custom_dir"
link_config "$script_dir/zshrc" "$HOME/.zshrc"
link_config "$script_dir/aliases.zsh" "$custom_dir/aliases.zsh"
link_config "$script_dir/autosuggest.zsh" "$custom_dir/autosuggest.zsh"

if [[ -r /etc/shells ]] && ! grep -Fxq "$zsh_cmd" /etc/shells; then
  log "Adding zsh to /etc/shells"
  printf '%s\n' "$zsh_cmd" | run_privileged tee -a /etc/shells >/dev/null
fi

login_shell=
if [[ $platform == macos ]] && command -v dscl >/dev/null 2>&1; then
  login_shell=$(dscl . -read "/Users/$(id -un)" UserShell 2>/dev/null | awk '{print $2}' || true)
elif command -v getent >/dev/null 2>&1; then
  login_shell=$(getent passwd "$(id -un)" | awk -F: '{print $7}' || true)
else
  login_shell=${SHELL:-}
fi
login_shell=${login_shell:-${SHELL:-}}

if [[ $login_shell == "$zsh_cmd" ]]; then
  log "zsh is already the login shell"
elif command -v chsh >/dev/null 2>&1; then
  log "Changing the login shell to zsh"
  if chsh -s "$zsh_cmd"; then
    log "Login shell changed; reconnect or start a new session to use it"
  else
    printf 'Warning: could not change the login shell. Run: chsh -s %s\n' \
      "$zsh_cmd" >&2
  fi
else
  printf 'Warning: chsh is unavailable. Run this manually: chsh -s %s\n' \
    "$zsh_cmd" >&2
fi

printf '\nZsh setup complete.\n'
