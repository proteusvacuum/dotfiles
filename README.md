# dotfiles

Forked from https://github.com/holman/dotfiles

## install

```sh
git clone https://github.com/proteusvacuum/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
script/bootstrap
```

## macos

`script/bootstrap` finishes by running `bin/dot`, which installs Homebrew, everything in the `Brewfile`, and the settings in `macos/set-defaults.sh`. Log out and back in afterwards.

Regenerate the `Brewfile` from the current machine with:

```sh
brew bundle dump --force --file=~/.dotfiles/Brewfile
```

Not automated:

- Sign in to iCloud, Bitwarden, Tailscale, Slack, etc.
- Copy `~/.ssh` and `~/Library/LaunchAgents/com.emacs.daemon.plist` from the old machine.
- Set Firefox Developer Edition as the default browser.
- Grant Ghostty its Accessibility permission on first launch.
- `gh auth login`, `gh extension install github/gh-stack`.
