#!/bin/bash
# Uninstalls appimage-installer (only the integration, not the
# installed AppImages in ~/Applications – those are kept).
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
rm -f "$HOME/.local/share/locale"/*/LC_MESSAGES/appimage-installer.mo
rm -f "$HOME/.local/share/appimage-installer/VERSION"
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true

echo "Uninstallation complete."
echo "Note: installed AppImages in ~/Applications and their menu entries"
echo "were NOT removed. To remove a single app, delete its file in"
echo "~/Applications and ~/.local/share/applications/<app>.desktop."
