# Raspberry Pi-hole Docker

Progetto per distribuire Pi-hole su Raspberry tramite Docker Compose, con approccio prudente, versionato con Git e documentato passo passo.

## Obiettivo

Realizzare un DNS sinkhole locale per bloccare pubblicità e tracking su tutta la rete, mantenendo:

- configurazione dichiarativa

- persistenza dei dati essenziali

- controlli pre-deploy

- documentazione tecnica chiara

- possibilità di backup e ripristino

## Architettura ad alto livello

Client di rete -> Router/DHCP -> Raspberry -> Docker Engine -> Container Pi-hole -> DNS upstream

Pi-hole riceve le query DNS dai client della rete, decide se bloccare o consentire i domini richiesti e, se necessario, inoltra la richiesta a un resolver upstream.

## Struttura del progetto

- `compose.yaml`: definizione dello stack Docker

- `.env.example`: modello delle variabili ambiente richieste

- `docs/architecture.md`: architettura tecnica del sistema

- `docs/deployment.md`: procedura di deploy

- `docs/troubleshooting.md`: errori comuni, diagnosi e fix

- `docs/decisions.md`: decisioni architetturali e motivazioni

- `scripts/preflight-check.sh`: controlli prima del deploy

- `scripts/backup-pihole.sh`: backup della configurazione persistente

- `scripts/restore-pihole.sh`: ripristino della configurazione persistente

- `data/etc-pihole/`: dati persistenti locali di Pi-hole sull'host

## Principi del progetto

- niente configurazioni fatte "a memoria"

- prima verifica, poi deploy

- separazione tra codice, documentazione, script operativi e dati runtime

- niente segreti nel repository

- ogni scelta deve essere spiegabile e ripetibile

## Stato attuale

Bootstrap iniziale della repository in corso
