#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Téléchargeur YouTube"
LOG_FILE="/tmp/youtube-downloader.log"

log() {
    echo "[$(date '+%H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "=== Démarrage ==="

for cmd in yt-dlp ffmpeg zenity; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        zenity --error --title="$APP_NAME" --text="Dépendance manquante : $cmd" --width=400
        exit 1
    fi
done

URL=$(zenity --entry --title="$APP_NAME" --text="URL YouTube :" --width=500)
[ -z "$URL" ] && exit 0

log "URL: $URL"

FORMAT=$(zenity --list --title="$APP_NAME" --text="Format :" --radiolist \
    --column="" --column="Format" \
    TRUE "Vidéo + Son (.mov)" \
    FALSE "Son seul (.wav)" \
    --width=400 --height=200)

[ -z "$FORMAT" ] && exit 0

log "Format: $FORMAT"

OUTDIR=$(zenity --file-selection --directory --title="$APP_NAME - Dossier de destination" \
    --filename="$HOME/")

[ -z "$OUTDIR" ] && exit 0

log "Dossier: $OUTDIR"

mkdir -p "$OUTDIR"

if [[ "$FORMAT" == *"Vidéo"* ]]; then
    log "Téléchargement vidéo..."
    TMP_FILE="/tmp/yt_download.mkv"
    rm -f "$TMP_FILE"

    if yt-dlp --no-check-certificates -f "bestvideo+bestaudio/best" -o "$TMP_FILE" "$URL" >> "$LOG_FILE" 2>&1; then
        log "Téléchargement OK"
    else
        log "ERREUR: Téléchargement vidéo échoué"
        zenity --error --title="$APP_NAME" --text="Téléchargement échoué" --width=400
        rm -f "$TMP_FILE"
        exit 1
    fi

    FINAL_FILE="$OUTDIR/video.mov"
    log "Conversion vers: $FINAL_FILE"

    if ffmpeg -y -i "$TMP_FILE" -c:v dnxhd -profile:v dnxhr_hq -c:a pcm_s16le "$FINAL_FILE" >> "$LOG_FILE" 2>&1; then
        log "Conversion OK"
        rm -f "$TMP_FILE"
        zenity --info --title="$APP_NAME" --text="Enregistré :\n$FINAL_FILE" --width=500
    else
        log "ERREUR: Conversion échouée"
        zenity --error --title="$APP_NAME" --text="Conversion échouée" --width=400
        rm -f "$TMP_FILE"
        exit 1
    fi

else
    log "Téléchargement audio..."
    TMP_FILE="/tmp/yt_audio.mkv"
    rm -f "$TMP_FILE"

    if yt-dlp --no-check-certificates -f "bestaudio/best" -o "$TMP_FILE" "$URL" >> "$LOG_FILE" 2>&1; then
        log "Téléchargement OK"
    else
        log "ERREUR: Téléchargement audio échoué"
        zenity --error --title="$APP_NAME" --text="Téléchargement échoué" --width=400
        rm -f "$TMP_FILE"
        exit 1
    fi

    FINAL_FILE="$OUTDIR/audio.wav"
    log "Conversion vers: $FINAL_FILE"

    if ffmpeg -y -i "$TMP_FILE" -acodec pcm_s16le -ar 48000 "$FINAL_FILE" >> "$LOG_FILE" 2>&1; then
        log "Conversion OK"
        rm -f "$TMP_FILE"
        zenity --info --title="$APP_NAME" --text="Enregistré :\n$FINAL_FILE" --width=500
    else
        log "ERREUR: Conversion audio échouée"
        zenity --error --title="$APP_NAME" --text="Conversion échouée" --width=400
        rm -f "$TMP_FILE"
        exit 1
    fi
fi

log "=== Terminé ==="
exit 0
