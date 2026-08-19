#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_PATH="/usr/local/bin/youtube-downloader.sh"
DESKTOP_DIR="$HOME/.local/share/applications"
DESKTOP_FILE="$DESKTOP_DIR/youtube-downloader.desktop"
ICON_DIR="$HOME/.local/share/icons"
ICON_FILE="$ICON_DIR/youtube-downloader-icon.png"

sudo install -m 0755 "$SCRIPT_DIR/youtube-downloader.sh" "$INSTALL_PATH"
mkdir -p "$DESKTOP_DIR" "$ICON_DIR"

if [[ -f "$SCRIPT_DIR/youtube-downloader-icon.png" ]]; then
    install -m 0644 "$SCRIPT_DIR/youtube-downloader-icon.png" "$ICON_FILE"
fi

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=Téléchargeur YouTube
Comment=Télécharger une vidéo YouTube en MOV ou en audio WAV
Exec=/usr/local/bin/youtube-downloader.sh
Icon=$ICON_FILE
Terminal=false
Categories=AudioVideo;Network;
StartupNotify=true
EOF

chmod 0755 "$SCRIPT_DIR"/*.sh

if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
    kbuildsycoca5 >/dev/null 2>&1 || true
fi

echo "Installation terminée : $INSTALL_PATH"
echo "Raccourci créé : $DESKTOP_FILE"

