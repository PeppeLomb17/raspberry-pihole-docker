#!/usr/bin/env bash

set -u

echo "== Preflight check: Raspberry Pi-hole Docker =="

FAIL=0

check_cmd() {
  local cmd="$1"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "[OK] Comando disponibile: $cmd"
  else
    echo "[ERR] Comando mancante: $cmd"
    FAIL=1
  fi
}

check_file() {
  local path="$1"
  if [ -f "$path" ]; then
    echo "[OK] File presente: $path"
  else
    echo "[ERR] File mancante: $path"
    FAIL=1
  fi
}

echo
echo "-- Verifica comandi base --"
check_cmd docker

if docker compose version >/dev/null 2>&1; then
  echo "[OK] Docker Compose disponibile"
else
  echo "[ERR] Docker Compose non disponibile"
  FAIL=1
fi

echo
echo "-- Verifica directory progetto --"
if [ -f "compose.yaml" ]; then
  echo "[OK] Sei nella directory del progetto"
else
  echo "[ERR] Non trovo compose.yaml nella directory corrente"
  FAIL=1
fi

echo
echo "-- Verifica file essenziali --"
check_file "compose.yaml"
check_file ".env.example"

if [ -f ".env" ]; then
  echo "[OK] File locale presente: .env"
else
  echo "[ERR] File locale mancante: .env"
  FAIL=1
fi

echo
echo "-- Verifica porte critiche --"
PORT_HITS="$(ss -lntup 2>/dev/null | grep -E ':(53|80)\s' || true)"
if [ -z "$PORT_HITS" ]; then
  echo "[OK] Nessun servizio in ascolto su 53 o 80"
else
  echo "[WARN] Trovati listener su porte 53/80:"
  echo "$PORT_HITS"
fi

echo
echo "-- Verifica container pihole esistente --"
if docker ps -a --format '{{.Names}}' | grep -qx 'pihole'; then
  echo "[WARN] Esiste già un container chiamato: pihole"
else
  echo "[OK] Nessun container esistente chiamato pihole"
fi

echo
echo "-- Verifica directory persistente --"
if [ -d "data/etc-pihole" ]; then
  echo "[OK] Directory persistente presente: data/etc-pihole"
else
  echo "[ERR] Directory persistente mancante: data/etc-pihole"
  FAIL=1
fi

echo
echo "-- Verifica sintassi compose --"
if docker compose config >/dev/null 2>&1; then
  echo "[OK] Configurazione Compose valida"
else
  echo "[ERR] Configurazione Compose non valida"
  FAIL=1
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "== Esito finale: PASS =="
  exit 0
else
  echo "== Esito finale: FAIL =="
  exit 1
fi
