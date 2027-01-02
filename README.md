# Setup Linux Mint 27

Installation und Ersteinrichtung von Linux Mint 27: Oberfläche auf Englisch, Formate für Österreich.

> **Achtung:** Bei dieser Installation wird die ganze Festplatte gelöscht. **Vorher ein Backup machen!**

## 1. Installation

| # | Schritt | Auswahl |
|---|---|---|
| 1 | Sprache / Format | English / Denmark |
| 2 | Zeitzone | Europe/Vienna |
| 3 | Tastatur | German (Austria), Variante "no dead keys" |
| 4 | Benutzer | Name, Computername, Username, Passwort; "Encrypt my home folder" **aus** |
| 5 | Installationsart | Automated Installation (ganze Festplatte) |
| 6 | Löschwarnung | Laufwerk kontrollieren |
| 7 | Advanced options | "Encrypt the system partition" **ein**, starke Passphrase |
| 8 | Zusammenfassung | Install |

## 2. Nach der Installation

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y git vulkan-tools mesa-utils
git clone https://github.com/mkoflerAT/setup-mint27.git
cd setup-mint27
sudo ./setup.sh
```

Danach neu starten.

Nemo-Datumsformat auf ISO mit 24h setzen (macht das Skript nicht), als normaler Benutzer **ohne** `sudo`:

```bash
gsettings set org.nemo.preferences date-format 'iso'
```

## 3. Kontrolle

```bash
locale           # Formate
date +%x         # 26.12.2026
lsblk -f         # crypto_LUKS bei der Systempartition
./check-gpu.sh   # Grafikkarte
```

## 4. Zusätzliche Programme

FreeFileSync zum Synchronisieren von Ordnern:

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

GPU Screen Recorder zum Aufzeichnen von Spielevideos (schlanke Alternative zu OBS Studio):

    flatpak install flathub com.dec05eba.gpu_screen_recorder
    flatpak run com.dec05eba.gpu_screen_recorder

Beim ersten Start einstellen:
  - Auf neue Oberfläche wechseln (einfachere Bedienung)
  - Fenster/Monitor: Spielfenster oder ganzer Monitor
  - Video-Codec: AV1 oder HEVC, sonst H.264
  - Audio: Standard-Ausgabe, bei Bedarf zusätzlich das Mikrofon
  - Hotkeys: Start/Stopp und Replay-Buffer speichern

HandBrake zum Rippen von DVDs:

    sudo apt install libdvd-pkg handbrake
    sudo dpkg-reconfigure libdvd-pkg   # baut libdvdcss2 und installiert es

## 5. NAS und VeraCrypt

NAS-Freigabe mit den VeraCrypt-Volumes manuell mounten (`<NAS-IP>` ersetzen, Zugangsdaten in `/root/.cifs`):

    sudo apt install cifs-utils
    sudo mkdir -p /home/nas-home/
    sudo mount -t cifs //<NAS-IP>/home /home/nas-home/ -o credentials=/root/.cifs

Zu VeraCrypt-Mounts siehe:
  - https://github.com/veracrypt/VeraCrypt/issues/23

## 6. SSH-Schlüssel

Schlüssel erzeugen (ECDSA P-384, mit Passphrase) und auf den Server kopieren (`user@server` anpassen):

```bash
ssh-keygen -t ecdsa -b 384 -a 100 -C "$USER@$(hostname -s)" -f ~/.ssh/id_ecdsa_$(hostname -s)
ssh-copy-id -i ~/.ssh/id_ecdsa_$(hostname -s).pub user@server
```
