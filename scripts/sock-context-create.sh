#!/usr/bin/env bash
# doInstance --path=sms_goku/ [--use]
set -euo pipefail

USE=0
for a in "$@"; do
  case "$a" in
    --path=*) P="${a#*=}" ;;
    --use)    USE=1 ;;
  esac
done

NAME="$(basename "${P%/}")"
SOCK="/run/user/$(id -u)/docker-${NAME}/docker.sock"

systemctl --user enable --now "docker@${NAME}"
for _ in $(seq 30); do [ -S "$SOCK" ] && break; sleep 1; done

docker context update "$NAME" --docker "host=unix://${SOCK}" 2>/dev/null \
  || docker context create "$NAME" --docker "host=unix://${SOCK}"

[ "$USE" = 1 ] && docker context use "$NAME"
