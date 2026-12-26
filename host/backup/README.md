# Restic backups on igncore

`igncore-backup` is a systemd oneshot service driven by a timer. The timer starts
after boot and checks once per minute. A nonblocking lock prevents overlapping
runs, and attempts are at least one hour apart.

## When a backup runs

- On battery, the machine must have been without mains power for at least 3
  minutes, battery capacity must be at least 50%, and the last successful
  backup must be at least 24 hours old.
- On mains, a backup can run during the 04:00 hour when the last successful
  backup is at least 20 hours old.

The script's mains comment says “nothing for 7 days,” but the code checks
`72000` seconds, which is 20 hours. The comment and code disagree; neither is
changed here.

## Backup contents and destination

Restic writes to `/var/backups/igncore-restic`, using the password file at
`/etc/igncore-backup/password`. It backs up:

- `/home/igncore`
- `/etc`
- `/opt`
- `/var/lib/jellyfin`
- `/usr/local/bin`
- `/var/lib/tailscale`
- `/var/lib/docker/volumes/homepage_wud-data`

The exclusions in [`excludes`](./excludes) omit the listed data and cache
paths, logs, package files, `node_modules`, and matching files. Before restic
runs, the script stops running Docker containers and stops AdGuardHome if it
was active. It attempts to start them again after the backup, including when a
backup fails or the service is stopped.

## Fresh install

Install `restic`, `docker`, and the system utilities used by the script
(`flock`, `xargs`, `systemctl`, and standard core utilities). Create the state
directory and group, then install the files with these locations and modes.
Run these commands from inside `host/backup/`:

```sh
sudo groupadd --system backuppull
sudo install -d -o root -g root -m 0700 /var/lib/igncore-backup
sudo install -d -o root -g root -m 0700 /etc/igncore-backup
sudo install -o root -g root -m 0755 igncore-backup /usr/local/bin/igncore-backup
sudo install -o root -g root -m 0644 igncore-backup.service /etc/systemd/system/igncore-backup.service
sudo install -o root -g root -m 0644 igncore-backup.timer /etc/systemd/system/igncore-backup.timer
sudo install -o root -g root -m 0644 excludes /etc/igncore-backup/excludes
```

The script reads `/sys/class/power_supply/AC/online` and
`/sys/class/power_supply/BAT0/capacity`. Check that these names exist on a
machine before installing there.

Create `/etc/igncore-backup/password` separately with the restic password,
owned by `root:root` and mode `0600`. Keep an independent copy of that password
somewhere off the server; the repository cannot be decrypted without it.

For a new, empty repository only, initialize it after the password file is in
place:

```sh
sudo install -d -o root -g backuppull -m 2770 /var/backups/igncore-restic
sudo env RESTIC_PASSWORD_FILE=/etc/igncore-backup/password \
  restic -r /var/backups/igncore-restic init
```

Do not run `restic init` against an existing repository. The backup script
sets its own password and cache paths. After initialization, enable the timer:

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now igncore-backup.timer
```

Successful backups set the repository's group to `backuppull` and grant that
group read and directory traversal access. The script stores its state under
`/var/lib/igncore-backup` and uses `/var/cache/igncore-restic` for restic's
cache.

## Check the last result

Inspect recent service output with:

```sh
sudo journalctl -u igncore-backup.service -n 100 --no-pager
```

The script prints `Backup OK` with the repository size after the backup step
succeeds, or `BACKUP FAILED` with restic's exit code when that step fails.
`Backup OK` does not confirm that the later retention cleanup or repository
permission commands succeeded. To see the latest invocation and its result,
use `--since` with an appropriate time, for example
`sudo journalctl -u igncore-backup.service --since today --no-pager`.

## Restore safely

Restore into a new temporary directory and inspect the files there. Do not
point `--target` at `/` or overlay the live system:

```sh
restore_dir=$(mktemp -d /tmp/igncore-restore.XXXXXX)
sudo env RESTIC_PASSWORD_FILE=/etc/igncore-backup/password \
  restic -r /var/backups/igncore-restic restore latest --target "$restore_dir"
printf 'Restored snapshot into %s\n' "$restore_dir"
```

After checking the restored files, delete the temporary restore directory; it
can contain secrets.

The `igncore-backup restore` script subcommand only starts services left
stopped by an interrupted backup; it does not restore repository files.

## Pull a copy to a laptop

The laptop pull job copies the restic repository to `~/Backups/igncore` every
15 minutes while the laptop user's systemd services are running and the pull
timer is enabled. This gives the laptop a separate copy, but `rsync
--delete-after` mirrors deletions: if the server repository is wiped, the next
successful pull can wipe the laptop copy too. This is not protection against
the server repository being wiped.

### Server setup

The `backuppull` group is created during the backup system setup above. Create
a system user in that existing group, with the specified home and shell:

```sh
sudo apt install rsync openssh-server
sudo useradd --system --create-home --home-dir /home/backuppull \
  --shell /bin/sh --gid backuppull backuppull
sudo install -d -o backuppull -g backuppull -m 0700 /home/backuppull/.ssh
sudo install -o backuppull -g backuppull -m 0600 /dev/null \
  /home/backuppull/.ssh/authorized_keys
```

Add the laptop's public key as one line in
`/home/backuppull/.ssh/authorized_keys`, using this forced read-only command
and replacing the placeholder with the complete public key:

```text
command="/usr/bin/rrsync -ro /var/backups/igncore-restic",restrict <laptop public key>
```

Allow SSH connections from the laptop in the server firewall and Tailscale
rules.

The backup does not include `/home/backuppull`, so recreate this account,
`.ssh` directory, and `authorized_keys` by hand after a server reinstall.

### Laptop setup

Install `rsync`, `openssh`, `libnotify`, and `restic`. Create an SSH key with
no passphrase so the scheduled pull can use it without an interactive prompt:

```sh
ssh-keygen -t ed25519 -N '' -f "$HOME/.ssh/igncore_pull"
chmod 0600 "$HOME/.ssh/igncore_pull"
```

Put the corresponding `.pub` key in the server account's `authorized_keys` as
described above.

From inside `host/backup/`, install the script and user units, and create the
local repository directory:

```sh
mkdir -p "$HOME/Backups/igncore" "$HOME/.local/bin" \
  "$HOME/.config/systemd/user"
install -m 0755 igncore-pull "$HOME/.local/bin/igncore-pull"
install -m 0644 igncore-pull.service igncore-pull.timer \
  "$HOME/.config/systemd/user/"
```

Replace `YOUR_SERVER_TAILSCALE_IP` in `~/.local/bin/igncore-pull` with the
server's Tailscale IP. The placeholder in this repository copy is intentional.
Then connect once to accept the server host key:

```sh
ssh -i ~/.ssh/igncore_pull -o IdentitiesOnly=yes backuppull@YOUR_SERVER_TAILSCALE_IP
```

Verify the server host key fingerprint before accepting it. An `rrsync` error
followed by the connection closing is expected because this account only
allows the restricted rsync command. After that, enable the timer:

```sh
systemctl --user daemon-reload
systemctl --user enable --now igncore-pull.timer
```

Check the timer and last pull with:

```sh
systemctl --user status igncore-pull.timer igncore-pull.service
journalctl --user -u igncore-pull.service -n 100 --no-pager
```

### Restore from the laptop copy

If the server disk is dead, restore from the local repository into a temporary
folder and inspect it there. Restic will prompt for the repository password.

```sh
restore_dir=$(mktemp -d "$HOME/Backups/igncore-restore.XXXXXX")
restic -r "$HOME/Backups/igncore" restore latest --target "$restore_dir"
printf 'Restored snapshot into %s\n' "$restore_dir"
```

After checking the restored files, delete the temporary restore directory; it
can contain secrets.
