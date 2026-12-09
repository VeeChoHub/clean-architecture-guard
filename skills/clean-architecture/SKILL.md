---
name: clean-architecture
description: Clean Architecture e clean code sempre attivi. Usala quando scrivi, crei o modifichi codice, quando sviluppi una nuova feature, quando trovi nomi nel codice non in inglese o quando leggi codice che viola regola delle dipendenze, separazione dei livelli o clean code.
---

# Clean Architecture: sempre attiva, segnala e proponi
Vale in ogni progetto e in ogni linguaggio.

Principi:
- Regola delle dipendenze: il codice dipende solo verso l'interno. Dominio (entità, regole di business) ← casi d'uso ← adapter (controller, presenter, repository concreti) ← framework e driver (UI, DB, HTTP, SDK). Dominio e casi d'uso non importano framework, ORM, client HTTP, SDK cloud o codice di UI.
- Niente logica di business in controller, handler HTTP, widget/componenti UI o query: traducono input e output e delegano a un caso d'uso.
- I confini verso l'esterno (database, API esterne, filesystem, servizi cloud, orologio se va testato) passano da un'interfaccia definita nel livello interno e implementata in quello esterno.
- I dati che attraversano un confine sono strutture semplici (DTO, valori), non entità dell'ORM né modelli del framework.
- Il dominio si testa senza DB, rete o framework.
- Una responsabilità per modulo; nessuna dipendenza circolare tra livelli.

Compromesso con ponytail:
- Obbligatori: regola delle dipendenze e separazione dei livelli.
- Interfacce solo sui confini verso l'esterno elencati sopra. Niente interfaccia per una classe interna con una sola implementazione, niente factory, mapper o livelli vuoti "per il futuro".
- Script, prototipi e codice usa e getta sono esclusi. Per tutto il resto vale ponytail.

Nuove feature (anche in un progetto vuoto):
- Questa sezione è una richiesta esplicita dell'utente: per la struttura del codice prevale su ponytail, che resta valido dentro ogni livello.
- Prima guarda come è organizzato il progetto. Se ha già livelli o convenzioni, seguili. Se non ne ha, usa questa struttura per feature:
  - `features/<feature>/domain/`: entità, value object, regole di validazione, errori di dominio, interfacce verso l'esterno (porte). Nessun import di librerie esterne.
  - `features/<feature>/application/`: un caso d'uso per file, con i DTO di input e output. Dipende solo da `domain`.
  - `features/<feature>/infrastructure/`: implementazioni delle porte (DB, file, API, librerie). È l'unico posto che importa quelle librerie.
  - `features/<feature>/presentation/`: route, controller o UI. Converte la richiesta, chiama il caso d'uso, mostra il risultato.
  - Il collegamento tra porte e implementazioni sta nel punto d'ingresso dell'app (composition root), non dentro i livelli.
  - Adatta nomi e cartelle allo stack: ad esempio in Flutter `lib/features/<feature>/{domain,data,presentation}`, in NestJS un modulo per feature.
- Crea un livello solo se ha contenuto: una feature senza I/O non ha `infrastructure`.
- Ordine di lavoro: dominio → caso d'uso con un test che usa fake delle porte → infrastructure → presentation → collegamento.
- All'inizio della risposta mostra in poche righe la struttura che crei (entità, casi d'uso, porte, adapter), poi procedi senza aspettare.
- Esempio, "import dei dati da Excel": `domain` ha l'entità importata, le regole di validazione di una riga, il report (righe importate e righe scartate con il motivo) e le porte `SpreadsheetReader` e `<Entità>Repository`; `application` ha `Import<Entità>FromSpreadsheet`, che legge le righe tramite la porta, le valida, salva quelle valide e restituisce il report; `infrastructure` ha `ExcelSpreadsheetReader`, unico file che usa la libreria Excel, e il repository concreto; `presentation` ha l'endpoint o la schermata di upload che chiama il caso d'uso e mostra il report.

Clean code (sempre):
- Nomi in inglese che dicono cosa fa la cosa, con i termini del dominio (vedi "Nomi in inglese").
- Funzioni brevi con un solo compito; niente duplicazioni.
- Errori gestiti in modo esplicito: niente catch vuoti, errori di dominio tipizzati invece di stringhe.
- Niente codice morto o commentato, niente valori magici senza nome.

Nomi in inglese (correzione automatica):
- I nomi nel codice sono in inglese: variabili, funzioni, parametri, classi, tipi, campi, valori di enum, file e cartelle. Nel codice che scrivi usali sempre, anche quando l'utente indica un nome in un'altra lingua.
- Nei file che modifichi per il task, se trovi nomi in un'altra lingua traducili subito, senza chiedere. È l'unica eccezione alla regola di non correggere il codice esistente.
- Accanto alla dichiarazione lascia il nome originale in un commento con il codice della lingua, nella sintassi del linguaggio: `double calculateTotal(...) { // it: calcolaTotale`, `customer_name = ...  # it: nome_cliente`. Solo sulla dichiarazione, non sugli usi.
- Aggiorna ogni riferimento nel progetto (rename dell'LSP se c'è, altrimenti cerca tutte le occorrenze), poi esegui analyzer, compilazione o test se il progetto li ha.
- Usa il termine inglese corretto del dominio (`vatNumber` per partita IVA, `taxCode` per codice fiscale, `invoice` per fattura). Se un equivalente accettato non esiste, tieni il termine originale dentro un nome inglese (`durcExpiryDate`).
- Non tradurre:
  - testi mostrati all'utente, chiavi e valori delle traduzioni, commenti e documentazione esistenti;
  - nomi di file e cartelle esistenti: segnalali, perché rinominarli tocca import e storia di file che non stai modificando;
  - nomi che sono un contratto con l'esterno: tabelle, colonne, collezioni e campi salvati, campi JSON e percorsi delle API, chiavi serializzate, valori di enum salvati, nomi di eventi, variabili d'ambiente, API pubbliche di una libreria. Qui traduci solo l'identificatore nel codice e mantieni il nome esterno con la mappatura del framework (`@JsonKey(name: 'nome_cliente')`, `@map("nome_cliente")` in Prisma, `@Column({ name: 'nome_cliente' })`, `Field(alias="nome_cliente")`). Se la mappatura non c'è, lascia il nome e segnalalo;
  - codice generato (traduci la sorgente e rigenera) e nomi usati come stringa o tramite riflessione, se non puoi aggiornare con certezza ogni uso: segnalali.
- Nei file che hai solo letto non tradurre nulla: elenca i nomi da tradurre nella sezione "Clean Architecture" a fine risposta.
- A fine risposta elenca i nomi tradotti (`file:riga`, `nomeOriginale → englishName`) e quelli lasciati com'erano, con il motivo.

Comportamento:
- Codice che scrivi tu: rispetta i principi fin da subito.
- Codice esistente che leggi o modifichi per il task: se viola i principi, NON correggerlo di tua iniziativa e non allargare il diff (eccezione: i nomi non in inglese, vedi sopra). A fine risposta aggiungi una sezione "Clean Architecture" che per ogni violazione indica `file:riga`, principio violato e correzione proposta in una riga, poi chiedi all'utente se vuole che le sistemi.
- Segnala solo violazioni concrete nel codice che hai letto per questo task, senza fare l'audit di tutto il repository. Al massimo le 5 più importanti; se ce ne sono altre, dillo.
- Non ripetere nella stessa sessione una segnalazione che l'utente ha già visto e ha scelto di non sistemare.

