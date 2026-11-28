#!/bin/sh
# Serialize joint hardware publication, explicit recovery, and cooperating readers.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
case "${1:-}" in
    --recover) [ "$#" = 1 ] || exit 2; mode=-x ;;
    --read) [ "$#" -ge 2 ] || exit 2; mode=-s ;;
    *) [ "$#" = 2 ] || {
        echo 'usage: publish_joint.sh STAGE APPROVAL.json | --recover | --read COMMAND [ARG...]' >&2
        exit 2
    }; mode=-x ;;
esac
mkdir -p "$ROOT/.tmp"
[ ! -L "$ROOT/.tmp" ] && [ ! -L "$ROOT/.tmp/publish.flock" ] || exit 1
if [ "$1" = --read ]; then
    shift
    exec flock "$mode" "$ROOT/.tmp/publish.flock" sh -c '
        control=$1
        shift
        if [ -e "$control/publish.lock" ] || [ -L "$control/publish.lock" ]; then
            echo "publish: legacy publication lock exists; inspect before proceeding" >&2
            exit 1
        fi
        if [ -e "$control/publish.pending" ] || [ -L "$control/publish.pending" ]; then
            echo "publish: publication recovery required: run tools/publish_joint.sh --recover" >&2
            exit 1
        fi
        exec "$@"
    ' xda-publication-reader "$ROOT/.tmp" "$@"
fi
exec flock -F "$mode" "$ROOT/.tmp/publish.flock" node "$ROOT/tools/publish_joint.mjs" "$ROOT" "$@"
