#!/bin/bash
# Baut das Debian-Paket appimage-installer_<VERSION>_all.deb mit dpkg-deb.
# Keine Root-Rechte und keine zusätzlichen Bau-Werkzeuge nötig.
set -e

cd "$(dirname "${BASH_SOURCE[0]}")"
PKG="appimage-installer"
# Version kommt aus der zentralen VERSION-Datei (einzige Pflege-Stelle),
# optional per Argument überschreibbar: ./build-deb.sh 1.0.3
VERSION="${1:-$(tr -d '[:space:]' < VERSION)}"
OUT="../${PKG}_${VERSION}_all.deb"

STAGE="$(mktemp -d)/${PKG}_${VERSION}_all"
trap 'rm -rf "$(dirname "$STAGE")"' EXIT

echo "Baue ${PKG} ${VERSION} nach $OUT ..."

mkdir -p "$STAGE/DEBIAN" \
         "$STAGE/usr/bin" \
         "$STAGE/usr/lib/systemd/user" \
         "$STAGE/usr/share/appimage-installer" \
         "$STAGE/usr/share/applications" \
         "$STAGE/usr/share/nemo/actions" \
         "$STAGE/usr/share/locale/de/LC_MESSAGES" \
         "$STAGE/usr/share/doc/$PKG"

# Skripte
install -m755 bin/appimage-install        "$STAGE/usr/bin/"
install -m755 bin/appimage-install-inbox  "$STAGE/usr/bin/"
install -m755 bin/appimage-installer-gui  "$STAGE/usr/bin/"

# systemd-User-Units (systemweit, Aktivierung pro Benutzer)
# .path hat kein ExecStart und ist für beide Installationsarten gleich;
# .service kommt in der System-Variante mit festem /usr/bin-Pfad.
install -m644 systemd/appimage-inbox.path       "$STAGE/usr/lib/systemd/user/"
install -m644 packaging/appimage-inbox.service  "$STAGE/usr/lib/systemd/user/"

# Desktop-Eintrag und Nemo-Aktion (System-Varianten mit PATH-Aufruf)
install -m644 packaging/appimage-installer.desktop  "$STAGE/usr/share/applications/"
install -m644 packaging/appimage-install.nemo_action "$STAGE/usr/share/nemo/actions/"

# Übersetzungen
install -m644 locale/de/LC_MESSAGES/appimage-installer.mo \
    "$STAGE/usr/share/locale/de/LC_MESSAGES/"

# Dokumentation + Versionsdatei (von CLI und GUI zur Laufzeit gelesen)
install -m644 README.md README.de.md LICENSE "$STAGE/usr/share/doc/$PKG/"
install -m644 VERSION "$STAGE/usr/share/appimage-installer/VERSION"

# DEBIAN/control + postinst
sed "s|@VERSION@|$VERSION|" packaging/control > "$STAGE/DEBIAN/control"
install -m755 packaging/postinst "$STAGE/DEBIAN/postinst"

dpkg-deb --build --root-owner-group "$STAGE" "$OUT"
echo
echo "Fertig: $OUT"
echo "Prüfen:   dpkg-deb --info $OUT && dpkg-deb --contents $OUT"
echo "Installieren (mit Root): sudo apt install ./$(basename "$OUT")"
echo "Danach pro Benutzer:     systemctl --user enable --now appimage-inbox.path"
