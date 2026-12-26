# Setup Linux Mint 27

Installation und Ersteinrichtung von Linux Mint 27: Oberfläche auf Englisch, Formate für Österreich.

> **Achtung:** Bei dieser Installation wird die ganze Festplatte gelöscht. Vorher ein Backup machen und prüfen, dass es lesbar ist.

## 1. Installation

Die Schritte in dieser Reihenfolge durchgehen (Live Installer von Mint 27). Geschrieben wird erst nach dem Klick auf "Install" auf der letzten Seite.

1. **Sprache:** English, **Format:** Denmark

   Englisch mit österreichischem Format gibt es im Installer nicht. Dänemark kommt am nächsten (Dezimalkomma, A4, metrisch) und wird später durch `setup.sh` ersetzt.
2. **Zeitzone:** Europe/Vienna
3. **Tastatur:** German (Austria), Variante **German (Austria, no dead keys)**

   Im Testfeld `y`, `z`, `ß`, `@` und `^` ausprobieren. Das Layout muss stimmen, bevor Passwörter vergeben werden.
4. **Benutzer:** Name, Computername, Username und Passwort festlegen

   **"Encrypt my home folder" nicht auswählen** (ist standardmäßig aus). Begründung siehe unten.
5. **Installationsart:** Automated Installation, also die ganze Festplatte verwenden

   Bei mehreren Laufwerken genau prüfen, dass das richtige ausgewählt ist. Bei "Manual Partitioning" fehlt der Schalter für die Festplattenverschlüsselung.
6. **Warnung bestätigen:** Der Installer nennt das Laufwerk, das gelöscht wird. Noch einmal kontrollieren.
7. **Advanced options: "Encrypt the system partition" einschalten** (ist standardmäßig aus)

   Eine lange Passphrase wählen und im Passwortmanager auf einem anderen Gerät speichern. Sie wird bei jedem Start abgefragt. Ohne Passphrase sind die Daten verloren.
8. **Zusammenfassung** kontrollieren, installieren und neu starten.

### Warum nicht das Home-Verzeichnis verschlüsseln?

- Die Festplattenverschlüsselung schützt das Home-Verzeichnis bereits. Beides zusammen verschlüsselt doppelt und kostet Leistung.
- Die Home-Verschlüsselung allein schützt nur `/home/<user>`. System, Logs und temporäre Dateien außerhalb davon bleiben lesbar.
- Sie begrenzt die Länge von Dateinamen auf rund 143 Zeichen.
- Sie macht Backups, Wiederherstellung und SSH-Logins mit Schlüssel komplizierter, weil das Verzeichnis erst nach der Anmeldung entschlüsselt ist.

## 2. Nach der Installation

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y git vulkan-tools mesa-utils
git clone https://github.com/mkoflerAT/setup-mint27.git
cd setup-mint27
sudo ./setup.sh
```

Danach neu starten, damit Formate und ein eventuell neuer Kernel aktiv sind.

`setup.sh` stellt die Formate ein und kann beliebig oft ausgeführt werden:

| Einstellung | Locale | Ergebnis |
|---|---|---|
| Sprache | `en_US` | Englisch |
| Datum und Zeit | `de_DE` | 26.12.2026, Monats- und Wochentagsnamen auf Deutsch |
| Zahlen, Währung, Papier, Maße | `de_AT` | 1.234,56, EUR, A4, metrisch |

Das Datum verwendet `de_DE`, weil `de_AT` unter Linux das Format 2026-12-26 liefert.

## 3. Kontrolle

```bash
locale          # Formate
date +%x        # Datum, z. B. 26.12.2026
lsblk -f        # crypto_LUKS muss bei der Systempartition erscheinen
```

## 4. Grafikkarte (AMD RX 9060 XT)

Kein eigener Treiber nötig: Kernel 7.0, Firmware und Mesa aus den normalen Paketquellen unterstützen die Karte. Nach dem Neustart prüfen:

```bash
./check-gpu.sh
```

Das Skript ändert nichts am System. Für die Kernel-Meldungen fragt es nach dem sudo-Passwort.

Nicht aus dem Mint-22-Setup übernehmen:

- **`linux-oem-24.04`:** verweist auf Mint 27 nur noch auf den normalen Kernel.
- **Firmware aus dem Git-Repository nach `/lib/firmware` kopieren:** Der Kernel bevorzugt diese unkomprimierten Dateien gegenüber den `.zst`-Dateien aus dem Paket. Spätere Firmware-Updates bleiben dann wirkungslos.

## 5. Zusätzliche Programme

GPU Screen Recorder zum Aufzeichnen von Spielevideos (schlanke Alternative zu OBS Studio):

    flatpak install flathub com.dec05eba.gpu_screen_recorder
    flatpak run com.dec05eba.gpu_screen_recorder

Beim ersten Start einstellen:
  - Fenster/Monitor: Spielfenster oder ganzer Monitor
  - Video-Codec: AV1 oder HEVC, sonst H.264
  - Audio: Standard-Ausgabe, bei Bedarf zusätzlich das Mikrofon
  - Hotkeys: Start/Stopp und Replay-Buffer speichern

FreeFileSync zum Synchronisieren von Ordnern (aktuelle Version siehe https://freefilesync.org/download.php):

    cd ~/Downloads
    wget https://freefilesync.org/download/FreeFileSync_14.14_Linux_x86_64.tar.gz
    tar xvzf FreeFileSync_14.14_Linux_x86_64.tar.gz
    chmod 700 FreeFileSync_14.14_Install.run
    ./FreeFileSync_14.14_Install.run

JDownloader zum Herunterladen von YouTube-Videos:

    flatpak install flathub org.jdownloader.JDownloader
    flatpak run org.jdownloader.JDownloader

QDirStat zum Anzeigen der Speicherbelegung:

    sudo apt install qdirstat

HandBrake zum Rippen von DVDs:

    sudo apt install libdvd-pkg handbrake
    sudo dpkg-reconfigure libdvd-pkg   # baut libdvdcss2 und installiert es

## 6. NAS und VeraCrypt

NAS-Freigabe mit den VeraCrypt-Volumes manuell mounten (`<NAS-IP>` ersetzen, Zugangsdaten stehen in `/root/.cifs`):

    sudo apt install cifs-utils
    sudo mkdir -p /home/nas-home/
    sudo mount -t cifs //<NAS-IP>/home /home/nas-home/ -o credentials=/root/.cifs

Zu VeraCrypt-Mounts siehe:
  - https://github.com/veracrypt/VeraCrypt/issues/23
