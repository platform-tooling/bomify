#!/usr/bin/env bash
# Generates compose.yaml's secrets beside it, once: the database's password
# (pg-password), the same in a libpq password file for bomify-ui (pgpass),
# and the token a registry's notifications send (hook-token). Each is
# kept if it's already there.
set -euo pipefail
cd "$(dirname "$0")"

random() {
	head -c 24 /dev/urandom | base64 | tr -d '/+='
}

[ -s pg-password ] || random > pg-password
[ -s pgpass ] || printf 'postgres:5432:bomify:bomify:%s\n' "$(cat pg-password)" > pgpass
[ -s hook-token ] || random > hook-token
# Readable by the containers' users: postgres's, and BOMIFY_UI_USER.
chmod 644 pg-password pgpass hook-token
echo "secrets in $(pwd): pg-password, pgpass, hook-token"
