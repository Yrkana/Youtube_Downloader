#!/usr/bin/env bash
set -euo pipefail

INSTALL_PATH="/usr/local/bin/youtube-downloader.sh"
DESKTOP_FILE="$HOME/.local/share/applications/youtube-downloader.desktop"

if [[ -e "$INSTALL_PATH" ]]; then
    sudo rm -f "$INSTALL_PATH"
fi
rm -f "$DESKTOP_FILE"

if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
    kbuildsycoca5 >/dev/null 2>&1 || true
fi

echo "Désinstallation terminée."
