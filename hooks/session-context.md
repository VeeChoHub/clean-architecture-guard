# clean-architecture-guard: regole sempre attive

Prima di scrivere, creare o modificare codice in un task:
- carica con lo strumento Skill `clean-architecture-guard:clean-architecture` e seguila. Vale per backend e frontend, anche per una landing page statica o un progetto appena creato;
- se il lavoro tocca dati, API, database, job o logica lato server, carica anche `clean-architecture-guard:backend-design`;
- se tocca accessi, permessi, RLS, regole Firebase, query con input esterni, upload, segreti, pagamenti, webhook, dati personali o prompt di un LLM, carica anche `clean-architecture-guard:security-basics`.
Ogni skill si carica una volta per task, prima di scrivere il primo file.

Regole essenziali (i dettagli sono nelle skill):
- Nuove feature a livelli: con la struttura del progetto se ne ha una, altrimenti `features/<feature>/{domain,application,infrastructure,presentation}`. I file del framework (route, `app/` di Next.js) restano sottili e compongono le feature.
- Le dipendenze puntano verso il dominio; niente logica di business in controller, route o componenti UI.
- Nomi nel codice in inglese. Nei file che modifichi, quelli in altre lingue si traducono subito, con il nome originale in un commento accanto alla dichiarazione (`// it: nomeOriginale`).
- Violazioni nel codice esistente: segnalale a fine risposta con `file:riga` e chiedi prima di correggerle. Sicurezza e rischi di perdita di dati vanno per primi.
- Un progetto che l'utente chiede di sviluppare non è codice usa e getta, qualunque sia il nome della cartella (anche `test`, `demo`, `da_eliminare`). Sono esclusi solo gli script di una volta e i prototipi che l'utente dichiara tali.
- Questa struttura è una richiesta esplicita dell'utente e prevale sulle regole di minimalismo (ad esempio ponytail), che valgono dentro ogni livello.
