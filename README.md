# zsh-config

To set up zsh with reasonable configurations on macOS or Ubuntu:
```bash
./setup-zsh.sh
```

The installer uses Homebrew on macOS and `apt` on Ubuntu. It installs zsh,
direnv, Oh My Zsh, Powerlevel10k, and the configured plugins, then links the
configuration files and offers to make zsh the login shell.

It is safe to rerun: missing dependencies are installed, plugin checkouts are
fast-forwarded, and existing non-symlink configuration files are backed up
before they are replaced. Plugin updates and the login-shell check can still
make network or system changes on each run.

If that fails, you can allow the default shell with:
```bash
sudo sh -c "echo $(which zsh) >> /etc/shells"
```

Inspired by: https://github.com/jotyGill/quickz-sh

Reminder to self, for personal settings:
* work laptop is in `work` branch 
* personal laptop branch is in `personal`
