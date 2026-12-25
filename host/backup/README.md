# Backups

A systemd backup timer/service and protected backup script names were observed. Their contents, schedule, retention, repository, exclusions, and password source were not read. Do not substitute this folder for the private backup runbook. Use Restic with `RESTIC_PASSWORD_FILE` pointing to a protected file outside the repo, define explicit excludes for credentials and application databases, and test restores. No backup script is supplied because the live policy was not safely observable.
