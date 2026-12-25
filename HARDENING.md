# Hardening status and verification

This note records read-only checks run on the Debian bookworm host on 2026-12-25. It contains no real addresses, device names, user identities, ACL file, scan output, or audit report. Use the examples only after replacing every placeholder with your own values.

## Findings

| Control | Status | Read-only finding |
| --- | --- | --- |
| SSH hardening | Partially verified | `/etc/ssh/sshd_config.d/00-hardening.conf` exists and explicitly sets root login, password authentication, and keyboard-interactive authentication to `no`. Effective settings were not verified because privileged `sshd -T` was unavailable in the read-only session. |
| UFW | Partially verified | UFW is active and its default incoming policy is `deny`. The observed allow rules had source restrictions and none were `Anywhere`, but two source entries could not be classified as trusted/private without disclosing their values. Trusted-network intent is unverified. |
| Tailscale ACL | Unverified | `tailscaled` is active. The tailnet policy is held in the Tailscale control plane and was not accessed, so device-by-device least access and the shared-user Jellyfin-only rule could not be confirmed. |
| FlareSolverr | Verified at Docker binding level | The running FlareSolverr container has no host-published port. This does not prove anything about external routing through a proxy. |
| Admin interfaces | Partially verified | Direct Docker bindings observed for web interfaces were on loopback or the Tailscale address range. qBittorrent's peer/torrent port is published on all interfaces for both TCP and UDP (host port 6881 to container port 6881). Its web interface is bound to the Tailscale address range. Jellyfin has no Docker port mapping listed, and Caddy routes and external routing were not inspected. Public reachability of admin interfaces is therefore unverified. No network scan was run. |
| Samba and Netdata | Verified | Samba-related packages and Netdata were reported not installed; their services were inactive. |
| Unattended upgrades and Lynis | Verified | `unattended-upgrades.service` and `lynis.timer` were active. No logs or audit reports were opened. |
| Jellyfin shared account | Unverified | The account database was not opened. Whether the shared account lacks admin rights and has video transcoding disabled could not be confirmed. |

## SSH

The drop-in is present and a server-side filter confirmed that it explicitly sets `PermitRootLogin no`, `PasswordAuthentication no`, and `KbdInteractiveAuthentication no`. Effective `sshd -T` output still could not be obtained without sudo. To verify the full effective configuration locally:

```sh
sudo /usr/sbin/sshd -t
sudo /usr/sbin/sshd -T | awk '$1 == "permitrootlogin" || $1 == "passwordauthentication" || $1 == "kbdinteractiveauthentication"'
```

Expected values include `permitrootlogin no` and `passwordauthentication no`. Check the effective output because another included file or `Match` block can change the result. Before disabling password login, keep the current SSH session open and test a new key-based login in a second session. Do not close the working session until the second login succeeds.

Generic drop-in example:

```text
# /etc/ssh/sshd_config.d/00-hardening.conf
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
```

## UFW

Verify locally with:

```sh
sudo ufw status verbose
sudo ufw status numbered
```

The host check confirmed UFW active and default incoming deny. It also found no unrestricted `Anywhere` allow rule. The source ranges behind two rules were not disclosed or compared to a trusted-network inventory, so the intended allowlist still needs an operator check.

Generic examples, with placeholders to replace before running:

```sh
sudo ufw default deny incoming
sudo ufw allow from <TRUSTED_LAN_CIDR> to any port 22 proto tcp
sudo ufw allow from <TAILSCALE_CIDR> to any port 22 proto tcp
sudo ufw allow from <TRUSTED_LAN_CIDR> to any port 8096 proto tcp
```

Do not apply a firewall change over your only SSH session. Keep a session open and test a second connection first. If sharing `ufw status` output, remove every source address/CIDR, host address, and device-specific label first.

## Tailscale least access

`tailscaled` is active, but this host cannot establish which users or devices the control-plane policy allows. Check the policy in the Tailscale admin console under **Access controls** and verify the applied policy against your intended source devices and destination ports. Do not export or paste the live policy here.

Generic grant fragment for a policy you maintain privately:

```json
{
  "grants": [
    {
      "src": ["tag:owner-device"],
      "dst": ["tag:homelab"],
      "ip": ["tcp:22", "tcp:443"]
    },
    {
      "src": ["group:shared-users"],
      "dst": ["tag:jellyfin"],
      "ip": ["tcp:8096"]
    }
  ]
}
```

Define the placeholder groups and tags in your own policy. Keep shared users out of broader device groups, and grant only the Jellyfin port to their group. Tailscale recommends grants for new policy rules; legacy ACL rules remain supported. See [Tailscale grant examples](https://tailscale.com/docs/reference/examples/grants).

## Container exposure and public access

Read-only Docker binding checks:

```sh
docker port flaresolverr
docker ps --format '{{.Names}}	{{.Ports}}'
```

FlareSolverr returned no host binding. Web UI bindings observed directly were loopback or within the Tailscale address range. qBittorrent's peer/torrent port (host 6881 to container 6881, both TCP and UDP) was published on all interfaces; its web interface was in the Tailscale range. Docker-published traffic can be diverted before it reaches UFW rules, so UFW default deny does not by itself block these ports ([Docker firewall documentation](https://docs.docker.com/engine/network/packet-filtering-firewalls/)). These bindings do not prove public reachability. Caddy configuration, router forwarding, and public reachability were not checked, and no `nmap` scan was run. Review reverse-proxy routes and firewall/router policy privately before claiming that no admin interface is public.

## Samba and Netdata

Read-only checks:

```sh
for package in samba samba-common samba-common-bin smbclient netdata; do
  dpkg-query -W -f='${db:Status-Status}' "$package" 2>/dev/null || printf '%s
' 'not-installed'
done
systemctl is-active smbd.service nmbd.service netdata.service
```

The package checks reported those packages absent, and all three service checks were inactive.

## Unattended upgrades and Lynis

Read-only checks:

```sh
systemctl is-active unattended-upgrades.service
systemctl is-active lynis.timer
systemctl list-timers lynis.timer --no-pager
```

Both the unattended-upgrades service and Lynis timer were active during inventory. This confirms service/timer state, not the contents or results of any audit.

## Jellyfin shared account

The account database was not read. Verify this in Jellyfin's administrator interface by checking the shared user's policy: the user must not have administrator permissions and video transcoding must be disabled for that user. Do not share the user database, logs, or an unredacted account export.
