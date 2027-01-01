#!/bin/bash
# Installs appimage-installer for the current user.
# No root rights needed – everything goes to ~/.local and ~/.config.
set -e

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_BIN="$HOME/.local/bin"
DEST_SYSTEMD="$HOME/.config/systemd/user"
DEST_NEMO="$HOME/.local/share/nemo/actions"
DEST_APPS="$HOME/.local/share/applications"
DEST_LOCALE="$HOME/.local/share/locale"

echo "Installing scripts to $DEST_BIN ..."
install -Dm755 "$SRC/bin/appimage-install"       "$DEST_BIN/appimage-install"
install -Dm755 "$SRC/bin/appimage-install-inbox" "$DEST_BIN/appimage-install-inbox"
install -Dm755 "$SRC/bin/appimage-installer-gui" "$DEST_BIN/appimage-installer-gui"

echo "Installing version file ..."
install -Dm644 "$SRC/VERSION" "$HOME/.local/share/appimage-installer/VERSION"

echo "Installing systemd user units to $DEST_SYSTEMD ..."
install -Dm644 "$SRC/systemd/appimage-inbox.path"    "$DEST_SYSTEMD/appimage-inbox.path"
install -Dm644 "$SRC/systemd/appimage-inbox.service" "$DEST_SYSTEMD/appimage-inbox.service"

echo "Installing Nemo action to $DEST_NEMO ..."
mkdir -p "$DEST_NEMO"
sed "s|@HOME@|$HOME|g" "$SRC/nemo/appimage-install.nemo_action" \
    > "$DEST_NEMO/appimage-install.nemo_action"

echo "Installing desktop entry to $DEST_APPS ..."
mkdir -p "$DEST_APPS"
sed "s|@HOME@|$HOME|g" "$SRC/desktop/appimage-installer.desktop" \
    > "$DEST_APPS/appimage-installer.desktop"

echo "Installing translations to $DEST_LOCALE ..."
if [ -d "$SRC/locale" ]; then
    (cd "$SRC/locale" && find . -name '*.mo' \
        -exec install -Dm644 {} "$DEST_LOCALE/{}" \;)
fi

echo "Creating folders ~/AppImages (inbox) and ~/Applications ..."
mkdir -p "$HOME/AppImages" "$HOME/Applications"

echo "Enabling inbox watcher ..."
systemctl --user daemon-reload
systemctl --user enable --now appimage-inbox.path

update-desktop-database "$DEST_APPS" 2>/dev/null || true

echo
echo "Done! Three ways to install an AppImage:"
echo "  1. GUI:         application menu -> 'AppImage Installer'"
echo "  2. Right-click: Nemo -> 'Install as app'"
echo "  3. Automatic:   drop an AppImage file into ~/AppImages"
