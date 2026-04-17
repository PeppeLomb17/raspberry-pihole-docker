# Decisioni architetturali

## 1. Uso di Docker invece di installazione bare-metal

Pi-hole verrà eseguito in un container Docker invece che installato direttamente sull'host.

Motivazioni:
- isolamento del servizio
- configurazione più ripetibile
- lifecycle più controllabile
- maggiore coerenza con un progetto versionato

## 2. Uso di Docker Compose come configurazione dichiarativa

La configurazione del servizio verrà descritta in `compose.yaml`.

Motivazioni:
- leggibilità
- ripetibilità del deploy
- facilità di revisione tramite Git
- minore dipendenza da comandi manuali sparsi

## 3. Separazione tra documentazione, script, configurazione e dati runtime

La repository separa chiaramente:
- documentazione in `docs/`
- script operativi in `scripts/`
- configurazione in `compose.yaml`
- dati persistenti locali in `data/`

Motivazioni:
- riduzione del disordine
- maggiore manutenibilità
- più facile troubleshooting
- responsabilità meglio isolate

## 4. Esclusione dei segreti e dei dati runtime dal repository

I file sensibili e i dati locali persistenti non devono essere versionati.

Motivazioni:
- riduzione del rischio di esposizione accidentale
- repository più pulita
- separazione tra template di configurazione e configurazione reale

## 5. Approccio prudente al deploy

Il servizio non verrà propagato subito a tutta la rete.

Motivazioni:
- prima validazione locale
- riduzione del rischio di interruzione del DNS domestico
- possibilità di correggere errori prima della messa in produzione domestica
