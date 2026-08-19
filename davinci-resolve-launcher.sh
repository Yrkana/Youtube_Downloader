#!/usr/bin/env bash
set -euo pipefail

# Lanceur simple pour DaVinci Resolve installé selon le chemin standard Blackmagic.
RESOLVE_BIN="/opt/resolve/bin/resolve"
RESOLVE_LIB_DIR="/opt/resolve/libs"

notify() {
    local title="$1" message="$2" urgency="${3:-normal}"
    if command -v zenity >/dev/null 2>&1; then
        zenity --${urgency/critical/error} --title="$title" --text="$message" >/dev/null 2>&1 || true
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send -u "$urgency" "$title" "$message" || true
    else
        echo "${title}: ${message}" >&2
    fi
}

if [[ ! -x "$RESOLVE_BIN" ]]; then
    notify "DaVinci Resolve" "Binaire introuvable : $RESOLVE_BIN" critical
    exit 1
fi

# Bibliothèques Resolve et bibliothèques système déjà configurées sont conservées.
if [[ -n "${LD_LIBRARY_PATH:-}" ]]; then
    export LD_LIBRARY_PATH="$RESOLVE_LIB_DIR:$LD_LIBRARY_PATH"
else
    export LD_LIBRARY_PATH="$RESOLVE_LIB_DIR"
fi
# Variables d'API de script utilisées par les intégrations DaVinci Resolve.
export RESOLVE_SCRIPT_API="${RESOLVE_SCRIPT_API:-/opt/resolve/Developer/Scripting}"
export RESOLVE_SCRIPT_LIB="${RESOLVE_SCRIPT_LIB:-/opt/resolve/libs/Fusion/fusionscript.so}"

nohup "$RESOLVE_BIN" "$@" >/tmp/davinci-resolve-launcher.log 2>&1 &
disown 2>/dev/null || true
