#!/bin/bash
# Baut das .deb und aktualisiert den APT-Repository-Zweig gh-pages
# (veröffentlicht über GitHub Pages: https://hschepp.github.io/appimage-installer).
#
# Voraussetzung: Der Zweig gh-pages existiert bereits (einmalig initial
# angelegt, enthält index.html). Aufruf nach jeder neuen Version:
#   VERSION-Datei erhöhen, dann: ./update-apt-repo.sh
set -e

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

VERSION=$(tr -d '[:space:]' < VERSION)
echo "==> Baue appimage-installer $VERSION ..."
./build-deb.sh > /dev/null
DEB="$ROOT/../appimage-installer_${VERSION}_all.deb"

WT=$(mktemp -d)/gh-pages
cleanup() {
    cd "$ROOT"
    git worktree remove --force "$WT" 2>/dev/null || true
    rm -rf "$(dirname "$WT")"
}
trap cleanup EXIT

echo "==> Aktualisiere Zweig gh-pages ..."
git worktree add "$WT" gh-pages > /dev/null
cp "$DEB" "$WT/"
cd "$WT"

# Alte Index-Dateien entfernen, damit sie nicht mitgeprüfsummt werden
rm -f Release Release.gpg InRelease Packages Packages.gz
# Paketindex + Release-Datei mit Prüfsummen (Release wird außerhalb des
# gescannten Verzeichnisses geschrieben, damit es sich nicht selbst erfasst)
dpkg-scanpackages --arch all . /dev/null > Packages
gzip -9kf Packages
apt-ftparchive \
    -o APT::FTPArchive::Release::Origin="appimage-installer" \
    -o APT::FTPArchive::Release::Label="appimage-installer" \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="stable" \
    -o APT::FTPArchive::Release::Architectures="all" \
    -o APT::FTPArchive::Release::Components="main" \
    -o APT::FTPArchive::Release::Description="AppImage Installer APT repository" \
    release . > "$ROOT/.Release.tmp"
mv "$ROOT/.Release.tmp" Release

# Release-Datei GPG-signieren (Schlüssel: "appimage-installer APT Repository",
# Fingerprint wird unten ausgegeben; privater Schlüssel bleibt im
# GPG-Heimverzeichnis des Repo-Besitzers)
KEY=$(gpg --batch --with-colons --list-keys "appimage-installer APT Repository" \
       | awk -F: '/^fpr/{print $10; exit}')
if [ -n "$KEY" ]; then
    gpg --batch --yes --local-user "$KEY" --digest-algo SHA256 \
        --clearsign --output InRelease Release
    gpg --batch --yes --local-user "$KEY" --digest-algo SHA256 \
        --detach-sign --output Release.gpg Release
    echo "==> Signiert mit Fingerprint: $KEY"
else
    echo "==> WARNUNG: kein Signierschlüssel gefunden – Repo bleibt unsigniert!" >&2
fi

# Öffentlichen Schlüssel + Landingpage mitveröffentlichen
cp "$ROOT/packaging/repo-key.asc" appimage-installer-repo-key.asc
cp "$ROOT/packaging/index.html" index.html

git add -A
git commit --quiet -m "APT-Repo: appimage-installer $VERSION"
git push origin gh-pages

echo "==> Fertig: https://hschepp.github.io/appimage-installer"
echo "    Quelle: deb [trusted=yes] https://hschepp.github.io/appimage-installer ./"
