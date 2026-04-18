#!/usr/bin/env bash

set -u

BACKUP_ROOT="backups"
SOURCE_DIR="data/etc-pihole"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="$BACKUP_ROOT/pihole_backup_$TIMESTAMP.tar.gz"

echo "== Pi-hole backup =="

if [ ! -d "$SOURCE_DIR" ]; then
  echo "[ERR] Directory sorgente non trovata: $SOURCE_DIR"
  exit 1
fi

mkdir -p "$BACKUP_ROOT"

echo "[INFO] Sorgente: $SOURCE_DIR"
echo "[INFO] Destinazione: $BACKUP_FILE"

sudo tar -czf "$BACKUP_FILE" -C "$SOURCE_DIR" .
STATUS=$?

if [ "$STATUS" -eq 0 ]; then
  sudo chown "$(id -u)":"$(id -g)" "$BACKUP_FILE"
  echo "[OK] Backup creato con successo: $BACKUP_FILE"
  exit 0
else
  echo "[ERR] Creazione backup fallita"
  exit 1
fi
