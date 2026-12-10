# shellcheck shell=bash disable=SC2034
# Config for bin/backup. Copy to ~/.config/backup/config.sh and edit.
# Sourced by bash: arrays and $HOME work, quote paths with spaces.

# Secrets come from Bitwarden, fetched once per run; this prompts for the
# master password if the vault is locked.
export BW_SESSION="${BW_SESSION:-$(bw unlock --raw)}"
bw_get() {
  bw get "$1" "$2" || { echo "backup: no $1 for Bitwarden item '$2' (new item? run: bw sync)" >&2; exit 1; }
}

# An IAM access key limited to the backup bucket, stored as a Bitwarden login
# (key ID as username, secret as password).
AWS_ACCESS_KEY_ID="$(bw_get username aws-backup)"
AWS_SECRET_ACCESS_KEY="$(bw_get password aws-backup)"
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY

# The repository password encrypts everything. Lose it and the backups are
# unreadable, so keep a copy somewhere other than this machine.
RESTIC_PASSWORD="$(bw_get password restic-backup)"
export RESTIC_PASSWORD

# Each set's repository is $REPO_BASE/<set> unless <set>_repo is given.
# Use the bucket's regional endpoint.
REPO_BASE="s3:s3.ca-central-1.amazonaws.com/my-backups-bucket/restic"
# notes_repo="s3:s3.ca-central-1.amazonaws.com/my-notes-bucket/restic"

# Extra destinations, used with `backup -d <name> ...`. Format the stick as
# APFS; restic encrypts the repositories, so the drive needn't be.
usb_repo_base="/Volumes/BACKUP/restic"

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
