# Security Policy / Sicherheitsrichtlinien

## Supported Versions / Unterstützte Versionen

| Version | Supported |
| ------- | --------- |
| 1.0.x (aktuell: 1.0.2) | yes / ja |

## Reporting a Vulnerability / Sicherheitslücken melden

- Preferably via GitHub Security Advisories:
  https://github.com/hschepp/appimage-installer/security/advisories/new
- Non-sensitive bugs may be reported as normal issues.
- Deutsch: Sicherheitslücken bitte bevorzugt über GitHub Security Advisories
  melden (Link oben), nicht-aktive Fehler als normale Issues.

## Security Model / Sicherheitsmodell

**What the app does / Was die App tut:**
- Runs AppImages with `--appimage-extract` in a temporary directory to read
  their metadata (name, version, icons).
- Moves the selected AppImage file to `~/Applications/`.
- Writes menu entries to `~/.local/share/applications/` and icons to
  `~/.local/share/icons/`.
- Watches the folder `~/AppImages/` (systemd **user** units) and writes a log
  to `~/.local/share/appimage-install.log`.

**What the app does NOT do / Was die App nicht tut:**
- **No root rights at runtime.** (Installing the `.deb` package itself needs
  root once – like any system package.)
- **No network access, no telemetry, no data collection, no accounts.**
- No reading of personal files beyond the AppImages you explicitly select.
- No automatic starting of installed AppImages.

**Important limitation / Wichtige Einschränkung:**
- The tool installs and runs **third-party AppImages**. Their trustworthiness
  depends on **their** sources – only install AppImages from sources you
  trust. The installer does not sandbox the installed applications.
- Deutsch: Das Werkzeug installiert und startet **Fremd-AppImages**. Deren
  Vertrauenswürdigkeit hängt von **deren** Quellen ab – installieren Sie nur
  AppImages aus Quellen, denen Sie vertrauen. Der Installer sandboxed die
  installierten Anwendungen nicht.

## Supply Chain / Lieferkette

- All source code is public on GitHub (MIT license):
  https://github.com/hschepp/appimage-installer
- The `.deb` is built from that source by the public `build-deb.sh`;
  the APT repository is updated by the public `update-apt-repo.sh`.
- The APT repository is **GPG-signed**:
  - Fingerprint: `69854F1A A3ADD5E8 E8D64FCB 3E01BE72 D3F99306`
  - Public key: https://hschepp.github.io/appimage-installer/appimage-installer-repo-key.asc
  - The private key never leaves the maintainer's GPG home directory and is
    never published; a revocation certificate exists.
- The SHA256 of each released `.deb` is published in the release notes.

**Verify the repository / Repo verifizieren:**

```bash
curl -fsSL https://hschepp.github.io/appimage-installer/appimage-installer-repo-key.asc | gpg --import
gpg --fingerprint   # muss sein: 69854F1A A3ADD5E8 E8D64FCB 3E01BE72 D3F99306
curl -fsSO https://hschepp.github.io/appimage-installer/Release.gpg
curl -fsSO https://hschepp.github.io/appimage-installer/Release
gpgv Release.gpg Release    # muss „Good signature" melden
```

## AI Assistance Disclosure / KI-Offenlegung

This project was developed **with the assistance of an AI coding agent**
(Mistral Vibe). The complete code is public and reviewable; the maintainer
directed, reviewed and tested it.

Deutsch: Dieses Projekt wurde **mit Unterstützung eines KI-Coding-Agenten**
(Mistral Vibe) entwickelt. Der gesamte Code ist öffentlich einsehbar; der
Maintainer hat ihn gesteuert, geprüft und getestet.
