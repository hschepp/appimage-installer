# appimage-installer

**Project page:** https://github.com/hschepp/appimage-installer ·
**Deutsche Version:** [README.de.md](README.de.md)

Lightweight AppImage integration for **Linux Mint / Cinnamon** – and any
gtk-based, systemd-equipped Linux desktop.

Install AppImages like native apps: application-menu entry, icons, central
folder. No root rights, no compiled binaries, no dependencies beyond
Python 3 + GTK 3.

## Features

- **GUI app** („AppImage Installer“): drag & drop AppImages onto a window or
  pick them with a file dialog, watch the installation log live
- **Nemo context menu**: right-click any `.AppImage` → „Install as app“
- **Watch folder**: drop AppImages into `~/AppImages` – a systemd *user* path
  unit installs them automatically within seconds
- Reads name, version, comment, categories and icons from the AppImage's
  embedded desktop file
- Moves the file to `~/Applications/<Name>-<Version>-<arch>.AppImage`
  (installing the same app again updates the existing installation)
- Creates `~/.local/share/applications/<app>.desktop` and installs the
  bundled hicolor icons (all sizes)
- Failed installations are moved to `~/AppImages/Failed`,
  everything is logged to `~/.local/share/appimage-install.log`
- **Translatable UI** (gettext): English and German ship with the app;
  the language follows the system locale automatically
- **Version display**: the GUI always shows the version of the running
  installation („Current version: …"), the CLI via `--version`

## Requirements

- Linux with systemd user sessions (Linux Mint, Ubuntu, Debian, …)
- Python 3 with PyGObject + GTK 3 (`python3-gi`, `gir1.2-gtk-3.0`)
  – preinstalled on Linux Mint
- [Nemo](https://github.com/linuxmint/nemo) file manager – only for the
  context-menu integration; GUI and watch folder work without it

## Installation

```bash
git clone https://github.com/hschepp/appimage-installer.git
cd appimage-installer
./install.sh
```

No `sudo` needed – everything is installed for the current user into
`~/.local` and `~/.config`.

## Installation via .deb package

Build the Debian package (no root rights, no extra build tools needed):

```bash
./build-deb.sh            # produces ../appimage-installer_<VERSION>_all.deb
sudo apt install ../appimage-installer_<VERSION>_all.deb
```

The package installs the scripts to `/usr/bin`, the systemd user units to
`/usr/lib/systemd/user`, the Nemo action to `/usr/share/nemo/actions`, the
desktop entry to `/usr/share/applications` and the German catalog to
`/usr/share/locale`. After installation, enable the inbox watcher once
per user:

```bash
systemctl --user enable --now appimage-inbox.path
```

To run your own APT repository, serve the `.deb` plus a `Packages` index
(`dpkg-scanpackages`) over HTTPS and add it under "System sources" in the
Software Manager.

Prebuilt packages are attached to the
[GitHub Releases](https://github.com/hschepp/appimage-installer/releases) –
download the `.deb` there and install it with
`sudo apt install ./appimage-installer_<VERSION>_all.deb`.

## Installation via APT repository (GitHub Pages)

The repository is **GPG-signed**. Add it once – via Software Manager →
„System sources" or in the terminal:

```bash
sudo install -dm755 /etc/apt/keyrings
curl -fsSL https://hschepp.github.io/appimage-installer/appimage-installer-repo-key.asc \
  | sudo gpg --dearmor -o /etc/apt/keyrings/appimage-installer.gpg
echo "deb [signed-by=/etc/apt/keyrings/appimage-installer.gpg] https://hschepp.github.io/appimage-installer ./" \
  | sudo tee /etc/apt/sources.list.d/appimage-installer.list
sudo apt update
sudo apt install appimage-installer
```

Key fingerprint (cross-check with [SECURITY.md](SECURITY.md)):
`69854F1A A3ADD5E8 E8D64FCB 3E01BE72 D3F99306`

After installation, enable the inbox watcher once per user:
`systemctl --user enable --now appimage-inbox.path`.
Updates then arrive via the regular update manager.

To publish a new version, bump `VERSION` and run `./update-apt-repo.sh`
(builds, signs and pushes automatically).

## Usage

Three ways to install an AppImage:

1. **GUI**: open „AppImage Installer“ from the application menu, drop an
   AppImage onto the window (or use „Select file …“) and click „Install“.
2. **Context menu**: right-click an `.AppImage` in Nemo → „Install as app“.
3. **Watch folder**: move/copy an `.AppImage` into `~/AppImages` – it is
   picked up and installed automatically.

All three call the same CLI, which you can also use directly:

```bash
~/.local/bin/appimage-install ~/Downloads/SomeApp.AppImage
```

## Uninstall

```bash
./uninstall.sh
```

This removes the integration (scripts, menu entries, watcher). Your
installed AppImages in `~/Applications` are **kept**.

## How it works

`appimage-install` runs the AppImage with `--appimage-extract` in a temporary
directory, parses the embedded `*.desktop` file (name, `X-AppImage-Version`,
comment, categories, `StartupWMClass`), then:

1. moves the image to `~/Applications/<Name>-<Version>-<arch>.AppImage`,
2. writes a menu entry to `~/.local/share/applications/<app>.desktop`,
3. copies the icons to `~/.local/share/icons/hicolor/<size>/apps/`,
4. refreshes the desktop and icon caches.

The GUI (`appimage-installer-gui`) is a small GTK 3 front-end that runs the
same CLI in a background thread and streams its output into a log view.

## Translations

The UI texts of the CLI and the GUI are extracted with `xgettext` into
`locale/appimage-installer.pot`. Translations live in
`locale/<lang>/LC_MESSAGES/appimage-installer.po`, compiled to `.mo` with
`msgfmt`; `install.sh` installs them to `~/.local/share/locale`.
The language is chosen automatically from the system locale
(`LANGUAGE`/`LC_MESSAGES`/`LANG`) – override it per call, e.g.:

```bash
LANGUAGE=en ~/.local/bin/appimage-install ~/Downloads/SomeApp.AppImage
```

Currently shipped: **English** (source strings) and **German**
(`locale/de`). To add a language, copy the `.pot` to
`locale/<lang>/LC_MESSAGES/appimage-installer.po`, translate the `msgstr`
entries and compile:

```bash
msgfmt --check -o locale/<lang>/LC_MESSAGES/appimage-installer.mo \
  locale/<lang>/LC_MESSAGES/appimage-installer.po
```

## Alternatives

If you want update checks and a centralized AppImage library, take a look at
[Gear Lever](https://github.com/mijorus/gear-lever) or
[AppImageLauncher](https://github.com/TheAssassin/AppImageLauncher).
This project deliberately focuses on being small, dependency-free and
Mint/Cinnamon-native.

## License

MIT – see [LICENSE](LICENSE).

## Transparency & Security / Transparenz & Sicherheit

- No telemetry, no network access, no root at runtime – full details in
  [SECURITY.md](SECURITY.md)
- APT repository GPG-signed (fingerprint above); released `.deb` files carry
  published SHA256 checksums
- Developed with AI assistance (Mistral Vibe) – disclosed in
  [SECURITY.md](SECURITY.md); the entire code is public

Deutsch: Keine Telemetrie, kein Netzwerkzugriff, keine Root-Rechte zur
Laufzeit – Details in [SECURITY.md](SECURITY.md). APT-Repository
GPG-signiert, Releases mit SHA256-Prüfsummen. Mit KI-Assistenz (Mistral Vibe)
entwickelt – offengelegt in [SECURITY.md](SECURITY.md); gesamter Code
öffentlich.
