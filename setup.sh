#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
if [[ -e .env ]]; then
  printf '%s\n' '.env already exists; leaving it untouched.'
  exit 0
fi
read -r -p 'Timezone [Etc/UTC]: ' tz
read -r -p 'Container UID [1000]: ' puid
read -r -p 'Container GID [1000]: ' pgid
read -r -p 'Media root [/srv/media]: ' media_root
read -r -p 'Private monitoring network name [homelab-monitoring]: ' network
read -r -p 'Vaultwarden URL [https://vaultwarden.example.invalid]: ' vault_domain
read -r -p 'Homepage allowed host [localhost:3000]: ' homepage_host
read -r -p 'WUD admin username [set-your-own]: ' wud_user
read -r -s -p 'WUD admin password: ' wud_password
printf '\n'
read -r -s -p 'Vaultwarden admin token: ' admin_token
printf '\n'
: "${tz:=Etc/UTC}" "${puid:=1000}" "${pgid:=1000}" "${media_root:=/srv/media}" "${network:=homelab-monitoring}" "${vault_domain:=https://vaultwarden.example.invalid}" "${wud_user:=set-your-own}" "${homepage_host:=localhost:3000}"
if [[ ! "$puid" =~ ^[0-9]+$ || ! "$pgid" =~ ^[0-9]+$ ]]; then
  printf '%s\n' 'UID and GID must be numeric.' >&2; exit 1
fi
if [[ ! "$network" =~ ^[A-Za-z0-9_.-]+$ || ! "$tz" =~ ^[A-Za-z0-9_./+-]+$ || ! "$media_root" =~ ^/[A-Za-z0-9_./-]+$ || ! "$vault_domain" =~ ^https://[A-Za-z0-9.-]+(:[0-9]+)?(/[A-Za-z0-9_./-]*)?$ || ! "$homepage_host" =~ ^[A-Za-z0-9.*:-]+$ || ! "$wud_user" =~ ^[A-Za-z0-9_.-]+$ ]]; then
  printf '%s\n' 'A prompted value contains unsupported characters.' >&2; exit 1
fi
if [[ ! "$wud_password" =~ ^[A-Za-z0-9_-]{16,}$ || ! "$admin_token" =~ ^[A-Za-z0-9_-]{32,}$ ]]; then
  printf '%s\n' 'Use at least 16 safe characters for the WUD password and 32 for the Vaultwarden token.' >&2; exit 1
fi
umask 077
tmp="$(mktemp .env.XXXXXX)"
trap 'rm -f -- "$tmp"' EXIT
{
  printf 'TZ=%s\nPUID=%s\nPGID=%s\nMEDIA_ROOT=%s\nHOMELAB_MONITORING_NETWORK=%s\n' "$tz" "$puid" "$pgid" "$media_root" "$network"
  printf 'VAULTWARDEN_ADMIN_TOKEN=%s\nVAULTWARDEN_DOMAIN=%s\nWUD_AUTH_ADMIN_USER=%s\nWUD_AUTH_ADMIN_PASSWORD=%s\nHOMEPAGE_ALLOWED_HOSTS=%s\n' "$admin_token" "$vault_domain" "$wud_user" "$wud_password" "$homepage_host"
} > "$tmp"
if [[ -e .env ]]; then
  printf '%s\n' '.env appeared during setup; leaving it untouched.' >&2; exit 1
fi
mv -- "$tmp" .env
trap - EXIT
printf '%s\n' 'Created .env with mode 600. Review it before deployment.'
printf '%s\n' 'This script did not start containers or modify server state.'
