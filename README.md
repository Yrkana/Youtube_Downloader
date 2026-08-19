# youtube-tools

Deux outils indépendants pour Linux, pensés pour un poste KDE Plasma et un flux de travail DaVinci Resolve :

1. **Téléchargeur YouTube** — interface graphique Zenity pour télécharger une vidéo puis la convertir en `.mov` DNxHR HQ, ou extraire l'audio en `.mp3`.
2. **Lanceur DaVinci Resolve** — wrapper robuste qui démarre l'installation standard de DaVinci Resolve avec les variables d'environnement utiles.

> Utilisez ces scripts uniquement pour des contenus que vous êtes autorisé à télécharger et à convertir, conformément aux conditions d'utilisation applicables.

## Prérequis

### Téléchargeur YouTube

- `yt-dlp`
- `ffmpeg`
- `zenity`
- `libnotify` (facultatif mais recommandé pour les notifications `notify-send`)
- `konsole` pour le raccourci KDE installé par le script

Les trois commandes `yt-dlp`, `ffmpeg` et `zenity` sont vérifiées au démarrage du téléchargeur.

### Lanceur DaVinci Resolve

- DaVinci Resolve installé à l'emplacement standard `/opt/resolve/bin/resolve`
- Les pilotes GPU compatibles avec votre installation Resolve

## Installation

Depuis le dossier du dépôt :

```bash
chmod +x install.sh && ./install.sh
```

Le script :

- installe `youtube-downloader.sh` dans `/usr/local/bin` (avec `sudo`) ;
- crée `~/.local/share/applications/youtube-downloader.desktop` ;
- copie l'icône générique `youtube-downloader-icon.png` dans `~/.local/share/icons/` ;
- rafraîchit le cache KDE avec `kbuildsycoca6`, ou `kbuildsycoca5` en repli.

L'entrée du menu lance `konsole -e /usr/local/bin/youtube-downloader.sh`.

### Remplacer l'icône

Le dépôt contient une icône PNG générique de remplacement. Remplacez `youtube-downloader-icon.png` par votre propre fichier PNG (en conservant ce nom), puis relancez `./install.sh`.

## Utilisation

### Téléchargeur YouTube

Lancez-le depuis le menu des applications KDE, ou directement :

```bash
/usr/local/bin/youtube-downloader.sh
```

Collez l'URL, puis choisissez **Vidéo (.mov - DNxHR HQ)** ou **Audio (.mp3)**. Les fichiers sont enregistrés dans `~/Vidéos/YouTube` ou `~/Musique/YouTube`.

### Lanceur DaVinci Resolve

```bash
./davinci-resolve-launcher.sh
```

Le wrapper accepte également des arguments et démarre Resolve en arrière-plan avec `nohup`. Le journal de lancement est écrit dans `/tmp/davinci-resolve-launcher.log`.

## Épingler le téléchargeur à la barre des tâches KDE Plasma

1. Ouvrez le menu des applications et recherchez **Téléchargeur YouTube**.
2. Faites un clic droit sur l'entrée, puis choisissez **Ajouter aux favoris**.
3. Faites un clic droit sur l'icône ajoutée dans le gestionnaire des tâches et choisissez **Épingler au gestionnaire des tâches** (le libellé peut varier selon la version de Plasma).

Vous pouvez aussi faire glisser l'application depuis le menu vers le gestionnaire des tâches.

## Structure du dépôt

```text
youtube-tools/
├── youtube-downloader.sh
├── davinci-resolve-launcher.sh
├── install.sh
├── uninstall.sh
├── youtube-downloader-icon.png
├── README.md
├── LICENSE
└── .gitignore
```

## Désinstallation

```bash
./uninstall.sh
```

Cela supprime le script installé et le fichier `.desktop`.

## Licence

Ce projet est distribué sous licence MIT. Voir [`LICENSE`](LICENSE).
