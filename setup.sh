#!/usr/bin/env bash
# Ersteinrichtung Linux Mint 27: Sprache Englisch, Formate Österreich.
# Aufruf: sudo ./setup.sh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Bitte mit sudo ausführen: sudo ./setup.sh" >&2
  exit 1
fi

LANGUAGE_LOCALE="en_US.UTF-8"
FORMAT_LOCALE="de_AT.UTF-8"
DATE_LOCALE="de_DE.UTF-8" # de_AT liefert 2026-12-26 statt 26.12.2026

echo "Erzeuge Locales ..."
locale-gen "$LANGUAGE_LOCALE" "$FORMAT_LOCALE" "$DATE_LOCALE"

echo "Setze Sprache und Formate ..."
update-locale \
  LANG="$LANGUAGE_LOCALE" \
  LC_TIME="$DATE_LOCALE" \
  LC_NUMERIC="$FORMAT_LOCALE" \
  LC_MONETARY="$FORMAT_LOCALE" \
  LC_PAPER="$FORMAT_LOCALE" \
  LC_MEASUREMENT="$FORMAT_LOCALE" \
  LC_ADDRESS="$FORMAT_LOCALE" \
  LC_TELEPHONE="$FORMAT_LOCALE" \
  LC_NAME="$FORMAT_LOCALE" \
  LC_IDENTIFICATION="$FORMAT_LOCALE"

echo "Setze Nemo-Datumsformat auf ISO (24h) ..."
# gsettings gilt pro Benutzer: daher nicht als root, sondern in der Sitzung des
# aufrufenden Benutzers ausführen.
DESKTOP_USER="${SUDO_USER:-root}"
USER_BUS="/run/user/$(id -u "$DESKTOP_USER")/bus"
if [[ "$DESKTOP_USER" == "root" || ! -S "$USER_BUS" ]] ||
  ! sudo -H -u "$DESKTOP_USER" env DBUS_SESSION_BUS_ADDRESS="unix:path=$USER_BUS" \
    gsettings set org.nemo.preferences date-format 'iso'; then
  echo "Nemo-Datumsformat nicht gesetzt. Bitte als normaler Benutzer am Desktop ausführen:" >&2
  echo "  gsettings set org.nemo.preferences date-format 'iso'" >&2
fi

echo "Fertig. Bitte ab- und wieder anmelden, dann mit 'locale' prüfen."
