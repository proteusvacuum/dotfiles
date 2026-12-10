# shellcheck shell=bash disable=SC2034
# Config for bin/backup. Copy to ~/.config/backup/config.sh and edit.
# Sourced by bash: arrays and $HOME work, quote paths with spaces.

# AWS credentials come from the usual places (~/.aws/credentials, AWS_PROFILE,
# AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY).
export AWS_PROFILE=personal

# The repository password encrypts everything. Lose it and the backups are
# unreadable, so keep it in a password manager, not only on this machine.
# Fetched once per run; prompts for the master password if the vault is locked.
export BW_SESSION="${BW_SESSION:-$(bw unlock --raw)}"
RESTIC_PASSWORD="$(bw get password restic-backup)" || exit 1
export RESTIC_PASSWORD

# Each set's repository is $REPO_BASE/<set> unless <set>_repo is given.
REPO_BASE="s3:s3.amazonaws.com/my-backups-bucket"
# notes_repo="s3:s3.amazonaws.com/my-notes-bucket/restic"

SETS=(documents journal notes dev)

# STORAGE_CLASS=DEEP_ARCHIVE    # or GLACIER (faster, pricier thaw)
# RETENTION=(--keep-last 4 --keep-yearly 20)
# RESTORE_TIER=Standard         # Standard (≤12h), Bulk (≤48h, cheapest), Expedited

# ownCloud's sync state, rebuilt on the next sync.
owncloud_excludes=('._sync_*' '.csync_journal*' '.owncloudsync*')

# journal and notes are their own sets, so documents leaves them out.
documents_paths=("$HOME/Documents")
documents_excludes=("$HOME/Documents/journal" "$HOME/Documents/notes" "${owncloud_excludes[@]}")

journal_paths=("$HOME/Documents/journal")
journal_excludes=("${owncloud_excludes[@]}")

notes_paths=("$HOME/notes" "$HOME/Documents/notes")
notes_excludes=(.obsidian/workspace.json .obsidian/workspace-mobile.json "${owncloud_excludes[@]}")

# Excludes are restic patterns. A bare name (node_modules) skips it at any
# depth; an absolute path skips exactly that folder. Folders holding a
# .nobackup file, or a CACHEDIR.TAG (e.g. Cargo's target/), are skipped too.
dev_paths=("$HOME/dev")
dev_excludes=(
  "$HOME/dev/overstory"
  node_modules .venv venv __pycache__ .mypy_cache .pytest_cache .ruff_cache .tox .next .terraform
)
