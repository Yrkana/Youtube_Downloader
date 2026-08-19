#!/usr/bin/env bash
set -euo pipefail

APP_NAME="Téléchargeur YouTube"

for cmd in yt-dlp ffmpeg zenity; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        zenity --error --title="$APP_NAME" --text="Dépendance manquante : $cmd" --width=400
        exit 1
    fi
done

URL=$(zenity --entry --title="$APP_NAME" --text="URL YouTube :" --width=500)
[ -z "$URL" ] && exit 0

FORMAT=$(zenity --list --title="$APP_NAME" --text="Format :" --radiolist \
    --column="" --column="Format" \
    TRUE "Vidéo + Son (.mov)" \
    FALSE "Son seul (.wav)" \
    --width=400 --height=200)

[ -z "$FORMAT" ] && exit 0

OUTDIR=$(zenity --file-selection --directory --title="$APP_NAME - Dossier de destination" \
    --filename="$HOME/")

[ -z "$OUTDIR" ] && exit 0

mkdir -p "$OUTDIR"

if [[ "$FORMAT" == *"Vidéo"* ]]; then
    notify_msg="Téléchargement vidéo…"
    TMP_FILE=$(mktemp --suffix=.mp4)

    yt-dlp --no-check-certificates -f "bestvideo+bestaudio/best" -o "$TMP_FILE" "$URL" 2>/dev/null || {
        zenity --error --title="$APP_NAME" --text="Téléchargement échoué" --width=400
        rm -f "$TMP_FILE"
        exit 1
    }

    FINAL_FILE="$OUTDIR/$(basename "$TMP_FILE" .mp4).mov"
    zenity --info --title="$APP_NAME" --text="Conversion en MOV…" --width=400

    ffmpeg -i "$TMP_FILE" -c:v dnxhd -profile:v dnxhr_hq -c:a pcm_s16le "$FINAL_FILE" \
        > /dev/null 2>&1 || {
        zenity --error --title="$APP_NAME" --text="Conversion échouée" --width=400
        rm -f "$TMP_FILE" "$FINAL_FILE"
        exit 1
    }

    rm -f "$TMP_FILE"
    zenity --info --title="$APP_NAME" --text="Enregistré :\n$FINAL_FILE" --width=500

else
    notify_msg="Téléchargement audio…"
    TMP_FILE=$(mktemp --suffix=.m4a)

    yt-dlp --no-check-certificates -x --audio-format m4a -o "$TMP_FILE" "$URL" 2>/dev/null || {
        zenity --error --title="$APP_NAME" --text="Téléchargement échoué" --width=400
        rm -f "$TMP_FILE"
        exit 1
    }

    FINAL_FILE="$OUTDIR/$(basename "$TMP_FILE" .m4a).wav"
    zenity --info --title="$APP_NAME" --text="Conversion en WAV PCM 48kHz…" --width=400

    ffmpeg -i "$TMP_FILE" -acodec pcm_s16le -ar 48000 "$FINAL_FILE" \
        > /dev/null 2>&1 || {
        zenity --error --title="$APP_NAME" --text="Conversion échouée" --width=400
        rm -f "$TMP_FILE" "$FINAL_FILE"
        exit 1
    }

    rm -f "$TMP_FILE"
    zenity --info --title="$APP_NAME" --text="Enregistré :\n$FINAL_FILE" --width=500
fi

exit 0
