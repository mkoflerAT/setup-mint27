# Setup Linux Mint 27

Installation und Ersteinrichtung von Linux Mint 27: Oberfläche auf Englisch, Formate für Österreich.

> **Achtung:** Bei dieser Installation wird die ganze Festplatte gelöscht. Vorher ein Backup machen und prüfen, dass es lesbar ist.

## 1. Installation

Die Schritte in dieser Reihenfolge durchgehen. Je nach Version des Installers können die Bezeichnungen leicht abweichen.

1. **Sprache:** English
2. **Format:** Denmark

   Englisch mit österreichischem Format gibt es im Installer nicht. Dänemark kommt am nächsten (Dezimalkomma, A4, metrisch) und wird später durch `setup.sh` ersetzt.
3. **Zeitzone:** Europe/Vienna
4. **Tastatur:** German (Austria), Variante **German (Austria, no dead keys)**

   Im Testfeld `y`, `z`, `ß`, `@` und `^` ausprobieren. Das Layout muss stimmen, bevor Passwörter vergeben werden.
5. **Festplatte:** die ganze Festplatte verwenden (Erase disk)

   Bei mehreren Laufwerken genau prüfen, dass das richtige ausgewählt ist.
6. **Festplattenverschlüsselung: einschalten**

   Eine lange Passphrase wählen und im Passwortmanager auf einem anderen Gerät speichern. Sie wird bei jedem Start abgefragt. Ohne Passphrase sind die Daten verloren.
7. **Benutzer:** Name, Computername, Username und Passwort festlegen

   **"Encrypt my home folder" nicht auswählen.** Begründung siehe unten.
8. Zusammenfassung kontrollieren, installieren und neu starten.

### Warum nicht das Home-Verzeichnis verschlüsseln?

- Die Festplattenverschlüsselung schützt das Home-Verzeichnis bereits. Beides zusammen verschlüsselt doppelt und kostet Leistung.
- Die Home-Verschlüsselung allein schützt nur `/home/<user>`. System, Logs und temporäre Dateien außerhalb davon bleiben lesbar.
- Sie begrenzt die Länge von Dateinamen auf rund 143 Zeichen.
- Sie macht Backups, Wiederherstellung und SSH-Logins mit Schlüssel komplizierter, weil das Verzeichnis erst nach der Anmeldung entschlüsselt ist.

## 2. Nach der Installation

```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/mkoflerAT/setup-mint27.git
cd setup-mint27
sudo ./setup.sh
```

Danach ab- und wieder anmelden.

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
