# Deployment guide

## Scopo

Questa guida descrive il deployment di Pi-hole su Raspberry tramite Docker Compose, con approccio prudente e verifiche progressive.

## Prerequisiti

Prima del deploy verificare:

- sistema Linux operativo sul Raspberry
- Docker installato e funzionante
- Docker Compose disponibile
- utente nel gruppo `docker`
- porte 53 e 80 libere sull'host
- directory del progetto presente
- file `.env` creato localmente con `PIHOLE_PASSWORD`

## 1. Verifica ambiente

Controlli consigliati:

```bash
uname -a
cat /etc/os-release
arch
docker --version
docker compose version
id
ss -lntup | grep -E ':(53|80)\s' || true
docker ps -a
```

## 2. Verifica persistenza

Controllare che la directory host persistente sia stata popolata:

```bash
ls -la data/etc-pihole
```

Atteso:

- presenza di file come gravity.db, pihole-FTL.db, pihole.toml, dnsmasq.conf

## 3. Verifica pannello web

Recuperare l'IP LAN del Raspberry:

```bash
hostname -I
```

Usare l'IP LAN principale per aprire il pannello web:

```
http://IP_DEL_RASPBERRY/admin/
```

Verificare:

- apertura della pagina
- redirect corretto verso login
- accesso riuscito con la password configurata

Controlli via CLI:

```bash
curl -I http://127.0.0.1/admin
curl -I http://IP_DEL_RASPBERRY/admin/
docker exec -it pihole pihole -v
```

## 4. Verifica DNS

Eseguire query di test dal container:

```bash
docker exec -it pihole dig @127.0.0.1 google.com
docker exec -it pihole dig @127.0.0.1 doubleclick.net
```

Atteso:

- dominio lecito come google.com risolto con IP reale
- dominio di advertising/tracking come doubleclick.net bloccato con risposta sinkhole tipo 0.0.0.0

## 5. Principio di rollout prudente

Non impostare subito il Raspberry come DNS di tutta la rete.

Procedura consigliata:

- prima validazione locale
- poi test da browser
- poi test DNS mirati
- poi eventualmente configurazione manuale DNS su un solo client
- solo dopo configurazione del router/DHCP per tutta la LAN

## 6. Note operative

- il file .env resta locale e non va committato
- la directory data/etc-pihole contiene stato runtime e non va committata
- i log di bootstrap possono contenere warning non bloccanti
- warning su capability come CAP_SYS_TIME o CAP_SYS_NICE non impediscono il funzionamento base del servizio
