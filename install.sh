#!/bin/bash
# Installiert appimage-installer fuer den aktuellen Benutzer.
# Keine Root-Rechte noetig – alles landet in ~/.local und ~/.config.
set -e

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_BIN="$HOME/.local/bin"
DEST_SYSTEMD="$HOME/.config/systemd/user"
DEST_NEMO="$HOME/.local/share/nemo/actions"
DEST_APPS="$HOME/.local/share/applications"

echo "Installiere Skripte nach $DEST_BIN ..."
install -Dm755 "$SRC/bin/appimage-install"       "$DEST_BIN/appimage-install"
install -Dm755 "$SRC/bin/appimage-install-inbox" "$DEST_BIN/appimage-install-inbox"
install -Dm755 "$SRC/bin/appimage-installer-gui" "$DEST_BIN/appimage-installer-gui"

echo "Installiere systemd-User-Units nach $DEST_SYSTEMD ..."
install -Dm644 "$SRC/systemd/appimage-inbox.path"    "$DEST_SYSTEMD/appimage-inbox.path"
install -Dm644 "$SRC/systemd/appimage-inbox.service" "$DEST_SYSTEMD/appimage-inbox.service"

echo "Installiere Nemo-Aktion nach $DEST_NEMO ..."
mkdir -p "$DEST_NEMO"
sed "s|@HOME@|$HOME|g" "$SRC/nemo/appimage-install.nemo_action" \
    > "$DEST_NEMO/appimage-install.nemo_action"

echo "Installiere Desktop-Eintrag nach $DEST_APPS ..."
mkdir -p "$DEST_APPS"
sed "s|@HOME@|$HOME|g" "$SRC/desktop/appimage-installer.desktop" \
    > "$DEST_APPS/appimage-installer.desktop"

echo "Lege Ordner ~/AppImages (Inbox) und ~/Applications an ..."
mkdir -p "$HOME/AppImages" "$HOME/Applications"

echo "Aktiviere Inbox-Wächter ..."
systemctl --user daemon-reload
systemctl --user enable --now appimage-inbox.path

update-desktop-database "$DEST_APPS" 2>/dev/null || true

echo
echo "Fertig! Drei Wege, ein AppImage zu installieren:"
echo "  1. GUI:          Anwendungsmenü -> 'AppImage Installer'"
echo "  2. Rechtsklick:  Nemo -> 'Install as app' / 'Als App installieren'"
echo "  3. Automatik:    AppImage-Datei nach ~/AppImages legen"
