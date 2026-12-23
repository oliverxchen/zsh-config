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

On macOS, `login_all` schedules **Renew Google Cloud login** in your default
iCloud Reminders list for 24 hours after Google Cloud sign-in. The first run
may ask your terminal for permission to control Reminders. Run `login_all`
when the reminder arrives, since an early sign-in may leave Google's
reauthentication deadline unchanged.

Inspired by: https://github.com/jotyGill/quickz-sh

Reminder to self, for personal settings:
* work laptop is in `work` branch 
* personal laptop branch is in `personal`
