#!/usr/bin/env bash

set -u

BACKUP_FILE="${1:-}"
TARGET_DIR="data/etc-pihole"

echo "== Pi-hole restore =="

if [ -z "$BACKUP_FILE" ]; then
  echo "[ERR] Devi specificare un file backup."
  echo "Uso: ./scripts/restore-pihole.sh backups/nome_backup.tar.gz"
  exit 1
fi

if [ ! -f "$BACKUP_FILE" ]; then
  echo "[ERR] File backup non trovato: $BACKUP_FILE"
  exit 1
fi

if [ ! -d "$TARGET_DIR" ]; then
  echo "[ERR] Directory target non trovata: $TARGET_DIR"
  exit 1
fi

echo "[WARN] Questa operazione sovrascriverà il contenuto di: $TARGET_DIR"
echo "[WARN] Backup da ripristinare: $BACKUP_FILE"
read -r -p "Scrivi RESTORE per continuare: " CONFIRM

if [ "$CONFIRM" != "RESTORE" ]; then
  echo "[INFO] Operazione annullata."
  exit 0
fi

if docker ps -a --format '{{.Names}}' | grep -qx 'pihole'; then
  echo "[INFO] Arresto container pihole..."
  docker compose stop pihole
else
  echo "[INFO] Nessun container pihole trovato da fermare."
fi

echo "[INFO] Pulizia directory target..."
sudo find "$TARGET_DIR" -mindepth 1 -delete

echo "[INFO] Ripristino backup in $TARGET_DIR ..."
sudo tar -xzf "$BACKUP_FILE" -C "$TARGET_DIR"

echo "[INFO] Ripristino ownership dei file..."
sudo chown -R "$(id -u)":"$(id -g)" "$TARGET_DIR"

echo "[INFO] Riavvio servizio Pi-hole..."
docker compose up -d

echo "[OK] Restore completato."
exit 0
