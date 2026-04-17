# Architettura del sistema

## Scopo

Questo progetto usa Pi-hole in un container Docker su Raspberry per fornire filtraggio DNS alla rete locale.

L'obiettivo non è solo eseguire Pi-hole, ma farlo in modo:

- ripetibile
- controllabile
- documentato
- persistente
- ragionevolmente sicuro per un contesto domestico/lab

## Componenti principali

### 1. Client di rete

Sono i dispositivi che useranno il servizio DNS:

- smartphone
- PC
- tablet
- smart TV
- altri dispositivi della LAN

Questi client inviano query DNS quando devono risolvere nomi di dominio come `youtube.com` o `googleads.g.doubleclick.net`.

### 2. Router / DHCP

Il router ha un ruolo centrale nella rete locale.

Può:

- distribuire indirizzi IP ai client tramite DHCP
- dire ai client quale server DNS usare

Nel nostro scenario ideale, il router fornisce ai client l'indirizzo IP del Raspberry come DNS principale.

### 3. Host Raspberry

Il Raspberry è la macchina fisica che ospita il servizio.

Responsabilità principali:

- eseguire Debian
- eseguire Docker Engine
- pubblicare le porte necessarie verso la LAN
- conservare i dati persistenti di Pi-hole sull'host

Il Raspberry è l'host. Il container Pi-hole gira sopra il Raspberry, non al posto del Raspberry.

### 4. Docker Engine

Docker è il runtime che esegue il container.

Responsabilità principali:

- scaricare l'immagine Pi-hole
- creare ed eseguire il container
- mappare porte host -> container
- montare directory persistenti dell'host nel container
- gestire il ciclo di vita del servizio

### 5. Container Pi-hole

È il servizio applicativo vero e proprio.

Responsabilità principali:

- ricevere query DNS sulla porta 53
- applicare policy di blocco su domini pubblicitari o di tracking
- inoltrare le query consentite a resolver upstream
- esporre il pannello web di amministrazione
- salvare configurazione e stato in directory persistenti

### 6. DNS upstream

Sono i resolver a cui Pi-hole inoltra le richieste non bloccate.

Pi-hole non sostituisce il DNS nel senso assoluto: filtra e poi, se necessario, delega la risoluzione a monte.

## Flusso logico delle richieste

Il flusso base è il seguente:

1. Un client della rete chiede la risoluzione di un dominio.
2. Il client invia la query DNS all'indirizzo IP del Raspberry.
3. Il Raspberry riceve il traffico sulla porta pubblicata verso il container Pi-hole.
4. Pi-hole confronta il dominio con le proprie liste e policy.
5. Se il dominio è bloccato, Pi-hole restituisce una risposta di blocco.
6. Se il dominio è consentito, Pi-hole inoltra la query a un DNS upstream.
7. La risposta torna a Pi-hole.
8. Pi-hole restituisce la risposta finale al client.

## Flusso di amministrazione

Oltre al traffico DNS esiste anche il traffico amministrativo.

1. Un utente apre il browser.
2. Raggiunge il Raspberry sulla porta web pubblicata.
3. Docker inoltra il traffico HTTP al container.
4. Pi-hole espone il pannello di amministrazione.
5. L'utente consulta log, statistiche e configurazione.

## Porte rilevanti

### Porta 53 TCP/UDP

È la porta del servizio DNS.

Motivo:
- i client della rete devono poter interrogare Pi-hole come server DNS

Rischio:
- se la porta 53 è già occupata sull'host, il container non potrà esporla correttamente

### Porta 80 TCP

È la porta del pannello web.

Motivo:
- permette di raggiungere l'interfaccia di amministrazione via browser

Rischio:
- se la porta 80 è già occupata sull'host, il pannello non potrà essere pubblicato su quella porta

## Persistenza dei dati

I container sono per natura sostituibili. Per questo i dati importanti non devono vivere solo nel filesystem interno del container.

Usiamo quindi una directory persistente sull'host:

- `./data/etc-pihole`

Questa directory viene montata dentro il container per conservare configurazione e stato rilevanti anche in caso di riavvio, recreate o aggiornamento del container.

## Separazione delle responsabilità

Abbiamo separato il progetto in più aree:

- `compose.yaml` per la definizione infrastrutturale
- `docs/` per la conoscenza tecnica e operativa
- `scripts/` per i controlli e le operazioni ripetibili
- `data/` per la persistenza locale
- `.env` locale per i valori sensibili non versionati

Questa separazione riduce il disordine e rende il progetto più leggibile e manutenibile.

## Rischi principali

I rischi principali previsti sono:

- conflitto sulle porte 53 o 80
- errore nella configurazione DNS del router
- mancata persistenza dei dati
- modifica manuale non documentata
- esposizione accidentale di segreti nel repository

## Principio operativo

La regola del progetto è:

prima capire l'architettura, poi validare i prerequisiti, poi deployare, poi testare, poi propagare il servizio a tutta la rete.
