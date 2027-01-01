#!/bin/bash
# Deinstalliert appimage-installer (nur die Integration, nicht die
# installierten AppImages in ~/Applications – die bleiben erhalten).
set -e

rm -f "$HOME/.local/bin/appimage-install"
rm -f "$HOME/.local/bin/appimage-install-inbox"
rm -f "$HOME/.local/bin/appimage-installer-gui"

systemctl --user disable --now appimage-inbox.path 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/appimage-inbox.path"
rm -f "$HOME/.config/systemd/user/appimage-inbox.service"
systemctl --user daemon-reload

rm -f "$HOME/.local/share/nemo/actions/appimage-install.nemo_action"
rm -f "$HOME/.local/share/applications/appimage-installer.desktop"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo "Deinstallation abgeschlossen."
echo "Hinweis: Installierte AppImages in ~/Applications und deren"
echo "Menueeintraege wurden nicht entfernt. Zum Entfernen einzelner Apps"
echo "die Datei in ~/Applications sowie ~/.local/share/applications/<app>.desktop loeschen."
