---
name: production-readiness
description: Requisiti per applicazioni pronte per la produzione. Caricala quando crei un'applicazione o un progetto nuovo, quando sviluppi una feature destinata alla produzione, prima di dire che un'app o una feature è pronta e prima di un rilascio. Copre le decisioni da chiedere prima del codice, test, configurazione, CI e deploy, monitoraggio, frontend (stati, accessibilità, SEO, prestazioni), privacy e GDPR, documentazione.
---

# Pronto per la produzione
L'obiettivo è un'applicazione che può andare in produzione, non una demo. Queste regole sono una richiesta esplicita dell'utente e prevalgono sulle regole di minimalismo (ad esempio ponytail): test, controlli, monitoraggio e documentazione non si tagliano. Il minimalismo resta valido nel codice: niente astrazioni o dipendenze che non servono.

Decisioni prima del codice:
- Prima di scrivere codice elenca le decisioni costose da cambiare che la richiesta e il progetto non chiariscono, e chiedile all'utente con una raccomandazione per ciascuna:
  - stack e hosting;
  - database e modello dei dati principale (entità, chiavi, relazioni);
  - autenticazione: provider, metodi di accesso, ruoli;
  - integrazioni esterne: pagamenti, email, invio dei form, storage dei file;
  - contratti pubblici: API esposte, formato degli URL;
  - aspetti legali: dati personali trattati, paesi, lingue.
- Le scelte facili da cambiare (librerie interne, struttura dei componenti, stile) prendile tu e dichiarale.
- Non chiedere di nuovo ciò che l'utente ha già detto o che il progetto ha già fissato.
- Contenuti incoerenti o mancanti (nome del brand, testi, prezzi, contatti): chiedi invece di inventare. Se servono segnaposto, rendili evidenti ed elencali alla fine.

Test:
- Dominio e casi d'uso: test unitari per ogni regola e ogni ramo, con fake delle porte.
- Infrastruttura: test di integrazione contro il database vero (in un container o nell'emulatore locale), comprese le policy RLS o le regole di sicurezza provate per ogni identità (anonimo, proprietario, altro utente, admin) e per ogni operazione, letture e scritture.
- Limiti e vincoli che devono reggere a richieste simultanee (quote per utente, posti, unicità): un test che invia richieste in parallelo.
- Endpoint e server action: test della richiesta completa per successo, input non valido, utente non autenticato e non autorizzato.
- Flussi principali (registrazione, accesso, l'azione per cui esiste l'app): almeno un test end-to-end ciascuno.
- Tutti i test partono con un solo comando e girano in CI. Un test scritto ma non eseguito si dichiara come tale.

Configurazione:
- Tutta la configurazione arriva da variabili d'ambiente, validate con uno schema all'avvio: se manca qualcosa l'app non parte e dice cosa manca.
- `.env.example` con ogni variabile e una riga di spiegazione, senza valori reali.
- Ambienti separati (sviluppo, staging, produzione) con chiavi e database separati.

CI e rilascio:
- Pipeline CI (ad esempio GitHub Actions) su ogni push e pull request: installazione dal lockfile, lint, controllo dei tipi, test, build.
- Migrazioni del database applicate dal processo di rilascio, mai a mano, e compatibili con la versione in esecuzione (vedi backend-design).
- Dipendenze fissate dal lockfile; niente pacchetti abbandonati.
- I confini importanti si fanno rispettare con una regola di lint che fa fallire la CI (`no-restricted-imports` o simili), non solo con un ADR: import tra livelli e tra feature, client con privilegi come la chiave service role.
- Il server si spegne in modo ordinato: finisce le richieste in corso e chiude le connessioni.

Osservabilità e affidabilità:
- Monitoraggio degli errori (ad esempio Sentry) su server e client, senza dati personali.
- Log strutturati; ogni log, e in particolare ogni evento di sicurezza (accesso negato, tentativo su una risorsa altrui, login fallito), contiene l'id della richiesta. Health check e, se c'è un orchestratore, readiness check.
- Timeout e limiti su tutte le chiamate esterne; i job in background si possono ripetere senza effetti doppi.
- Backup del database e procedura di ripristino descritti nel README.

Frontend:
- Ogni dato caricato ha stati di caricamento, vuoto ed errore; ogni azione ha un esito visibile.
- Error boundary e pagine di errore (404, 500) curate.
- Accessibilità WCAG AA: HTML semantico, etichette nei form, contrasto, navigazione da tastiera, focus visibile, testi alternativi.
- SEO e condivisione: titolo e descrizione per pagina, Open Graph, sitemap e robots dove servono.
- Prestazioni: immagini ottimizzate e dimensionate, font caricati dal framework, niente librerie pesanti per poco.
- Testi pronti per la traduzione se l'app avrà più lingue.

Privacy e aspetti legali (UE):
- Informativa privacy e, se servono, termini di servizio, collegati dal footer.
- Form con dati personali: informativa breve vicino al pulsante di invio e consenso esplicito quando la base giuridica lo richiede.
- Cookie e analytics non tecnici solo dopo il consenso, con un banner che permette di rifiutare.
- Il modello dei dati permette di cancellare ed esportare i dati di un utente.

Documentazione:
- README con: cosa fa l'app, requisiti, installazione, variabili d'ambiente, comandi (sviluppo, test, build, migrazioni), rilascio, decisioni principali.
- Le decisioni importanti in note brevi (ADR) in `docs/decisions/`.

Prima di dire che è pronta:
- Ripassa queste regole e fai il controllo finale della skill clean-architecture.
- A fine risposta aggiungi una sezione "Produzione" con: cosa è pronto, cosa manca o è un segnaposto e perché, i comandi eseguiti con il loro esito, i test scritti ma non eseguiti.
