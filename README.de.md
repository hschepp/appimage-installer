# appimage-installer

Schlanke AppImage-Integration für **Linux Mint / Cinnamon** – und jeden
GTK-basierten Linux-Desktop mit systemd.

AppImages wie native Apps installieren: Eintrag im Anwendungsmenü, Icons,
zentraler Ordner. Keine Root-Rechte, keine kompilierten Binärdateien, keine
Abhängigkeiten außer Python 3 + GTK 3.

**Projektseite:** https://github.com/hschepp/appimage-installer ·
**English version:** [README.md](README.md)

## Funktionen

- **GUI-App** („AppImage Installer“): AppImages per Drag & Drop auf ein
  Fenster ziehen oder über einen Dateidialog auswählen, Installationsprotokoll
  live verfolgen
- **Nemo-Kontextmenü**: Rechtsklick auf eine `.AppImage`-Datei →
  „Als App installieren“
- **Überwachter Ordner**: AppImages in `~/AppImages` ablegen – eine
  systemd-*User*-Path-Unit installiert sie innerhalb weniger Sekunden
  automatisch
- Liest Name, Version, Kommentar, Kategorien und Icons aus der eingebetteten
  Desktop-Datei des AppImages
- Verschiebt die Datei nach `~/Applications/<Name>-<Version>-<arch>.AppImage`
  (erneutes Installieren derselben App aktualisiert die bestehende
  Installation)
- Erstellt `~/.local/share/applications/<app>.desktop` und installiert die
  mitgelieferten hicolor-Icons (alle Größen)
- Fehlgeschlagene Installationen wandern nach `~/AppImages/Failed`,
  alles wird unter `~/.local/share/appimage-install.log` protokolliert
- **Übersetzbare Oberfläche** (gettext): Englisch und Deutsch liegen bei;
  die Sprache folgt automatisch der Systemsprache
- **Versionsanzeige**: Die GUI zeigt immer die Version der laufenden
  Installation („Aktuelle Version: …"), die CLI über `--version`

## Voraussetzungen

- Linux mit systemd-User-Sessions (Linux Mint, Ubuntu, Debian, …)
- Python 3 mit PyGObject + GTK 3 (`python3-gi`, `gir1.2-gtk-3.0`)
  – auf Linux Mint vorinstalliert
- [Nemo](https://github.com/linuxmint/nemo)-Dateimanager – nur für die
  Kontextmenü-Integration; GUI und Ordnerüberwachung funktionieren ohne ihn

## Installation

```bash
git clone https://github.com/hschepp/appimage-installer.git
cd appimage-installer
./install.sh
```

Kein `sudo` nötig – alles wird für den aktuellen Benutzer nach `~/.local`
und `~/.config` installiert.

## Installation über das .deb-Paket

Das Debian-Paket bauen (keine Root-Rechte, keine zusätzlichen Bau-Werkzeuge
nötig):

```bash
./build-deb.sh            # erzeugt ../appimage-installer_<VERSION>_all.deb
sudo apt install ../appimage-installer_<VERSION>_all.deb
```

Das Paket installiert die Skripte nach `/usr/bin`, die systemd-User-Units
nach `/usr/lib/systemd/user`, die Nemo-Aktion nach `/usr/share/nemo/actions`,
den Desktop-Eintrag nach `/usr/share/applications` und den deutschen Katalog
nach `/usr/share/locale`. Nach der Installation den Ordner-Wächter einmalig
pro Benutzer aktivieren:

```bash
systemctl --user enable --now appimage-inbox.path
```

Für ein eigenes APT-Repository das `.deb` samt `Packages`-Index
(`dpkg-scanpackages`) über HTTPS bereitstellen und unter „Systemquellen" in
der Anwendungsverwaltung eintragen.

Fertige Pakete liegen an den
[GitHub-Releases](https://github.com/hschepp/appimage-installer/releases)
als Anhang – dort das `.deb` herunterladen und mit
`sudo apt install ./appimage-installer_<VERSION>_all.deb` installieren.

## Installation über das APT-Repository (GitHub Pages)

Das Repository ist **GPG-signiert**. Einmalig einbinden – über die
Anwendungsverwaltung → „Systemquellen" oder im Terminal:

```bash
sudo install -dm755 /etc/apt/keyrings
curl -fsSL https://hschepp.github.io/appimage-installer/appimage-installer-repo-key.asc \
  | sudo gpg --dearmor -o /etc/apt/keyrings/appimage-installer.gpg
echo "deb [signed-by=/etc/apt/keyrings/appimage-installer.gpg] https://hschepp.github.io/appimage-installer ./" \
  | sudo tee /etc/apt/sources.list.d/appimage-installer.list
sudo apt update
sudo apt install appimage-installer
```

Fingerprint des Schlüssels (Gegenprüfung mit [SECURITY.md](SECURITY.md)):
`69854F1A A3ADD5E8 E8D64FCB 3E01BE72 D3F99306`

Nach der Installation den Ordner-Wächter einmalig pro Benutzer aktivieren:
`systemctl --user enable --now appimage-inbox.path`.
Updates kommen danach über die normale Aktualisierungsverwaltung.

Für eine neue Version: `VERSION` erhöhen und `./update-apt-repo.sh`
ausführen (baut, signiert und pusht automatisch).

## Verwendung

Drei Wege, ein AppImage zu installieren:

1. **GUI**: „AppImage Installer“ über das Anwendungsmenü öffnen, ein AppImage
   auf das Fenster ziehen (oder „Datei auswählen …“ nutzen) und auf
   „Installieren“ klicken.
2. **Kontextmenü**: Rechtsklick auf eine `.AppImage`-Datei in Nemo →
   „Als App installieren“.
3. **Überwachter Ordner**: eine `.AppImage`-Datei nach `~/AppImages`
   verschieben oder kopieren – sie wird automatisch erkannt und installiert.

Alle drei Wege rufen dieselbe CLI auf, die du auch direkt benutzen kannst:

```bash
~/.local/bin/appimage-install ~/Downloads/EineApp.AppImage
```

## Deinstallation

```bash
./uninstall.sh
```

Das entfernt die Integration (Skripte, Menüeinstraege, Wächter). Deine
installierten AppImages in `~/Applications` bleiben **erhalten**.

## Wie es funktioniert

`appimage-install` startet das AppImage mit `--appimage-extract` in einem
temporären Verzeichnis, analysiert die eingebettete `*.desktop`-Datei (Name,
`X-AppImage-Version`, Kommentar, Kategorien, `StartupWMClass`) und dann:

1. verschiebt das Image nach `~/Applications/<Name>-<Version>-<arch>.AppImage`,
2. schreibt einen Menüeintrag nach `~/.local/share/applications/<app>.desktop`,
3. kopiert die Icons nach `~/.local/share/icons/hicolor/<größe>/apps/`,
4. aktualisiert die Desktop- und Icon-Caches.

Die GUI (`appimage-installer-gui`) ist ein kleines GTK-3-Frontend, das
dieselbe CLI in einem Hintergrundthread ausführt und ihre Ausgabe in einer
Protokollansicht anzeigt.

## Übersetzungen

Die UI-Texte von CLI und GUI werden mit `xgettext` nach
`locale/appimage-installer.pot` extrahiert. Übersetzungen liegen in
`locale/<sprache>/LC_MESSAGES/appimage-installer.po`, mit `msgfmt` zu `.mo`
kompiliert; `install.sh` installiert sie nach `~/.local/share/locale`.
Die Sprache wird automatisch aus der Systemsprache gewählt
(`LANGUAGE`/`LC_MESSAGES`/`LANG`) – pro Aufruf überschreibbar, z. B.:

```bash
LANGUAGE=en ~/.local/bin/appimage-install ~/Downloads/EineApp.AppImage
```

Derzeit enthalten: **Englisch** (Quelltexte) und **Deutsch** (`locale/de`).
Für eine weitere Sprache die `.pot` nach
`locale/<sprache>/LC_MESSAGES/appimage-installer.po` kopieren, die
`msgstr`-Einträge übersetzen und kompilieren:

```bash
msgfmt --check -o locale/<sprache>/LC_MESSAGES/appimage-installer.mo \
  locale/<sprache>/LC_MESSAGES/appimage-installer.po
```

## Alternativen

Wenn du Update-Prüfungen und eine zentral verwaltete AppImage-Bibliothek
möchtest, schau dir [Gear Lever](https://github.com/mijorus/gear-lever) oder
[AppImageLauncher](https://github.com/TheAssassin/AppImageLauncher) an.
Dieses Projekt konzentriert sich bewusst auf klein, abhängigkeitsfrei und
Mint/Cinnamon-nativ.

## Lizenz

MIT – siehe [LICENSE](LICENSE).

## Transparenz & Sicherheit

- Keine Telemetrie, kein Netzwerkzugriff, keine Root-Rechte zur Laufzeit –
  Details in [SECURITY.md](SECURITY.md)
- APT-Repository GPG-signiert (Fingerprint oben); veröffentlichte
  `.deb`-Dateien mit SHA256-Prüfsummen in den Release-Notes
- Mit KI-Assistenz (Mistral Vibe) entwickelt – offengelegt in
  [SECURITY.md](SECURITY.md); der gesamte Code ist öffentlich

English: No telemetry, no network access, no root at runtime – details in
[SECURITY.md](SECURITY.md). GPG-signed APT repository, releases with SHA256
checksums. Developed with AI assistance (Mistral Vibe) – disclosed in
[SECURITY.md](SECURITY.md); all code public.
