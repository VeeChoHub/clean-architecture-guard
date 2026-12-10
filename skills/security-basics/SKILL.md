---
name: security-basics
description: Cybersecurity di base per backend, permessi e funzioni AI. Caricala prima di scrivere o modificare autenticazione, autorizzazione, ruoli e permessi, policy RLS, regole di sicurezza Firebase (Firestore, Storage), query o comandi costruiti con input esterni, upload di file, segreti e chiavi, pagamenti, webhook, dati personali (anche un form senza backend), prompt e tool di un LLM che ricevono contenuti esterni. Copre SQL e NoSQL injection, prompt injection, RLS, IDOR, XSS, SSRF, CSRF e gestione dei segreti.
---

# Cybersecurity di base
Si applica a ogni modifica che tocca accessi, permessi, dati o input esterni. La sicurezza viene prima delle convenzioni del progetto e di ponytail: controlli, validazioni e limiti non si semplificano.

Prima di scrivere:
- A inizio risposta indica in 2-4 righe quali minacce riguardano questa modifica (ad esempio "IDOR sull'id dell'ordine, SQL injection sul filtro di ricerca") e come il codice le gestisce.

Principi:
- Ogni input esterno è ostile: corpo, query string, header, cookie, file caricati, webhook, risposte di API esterne, contenuti letti da un LLM e il suo output.
- Nega per default: un accesso esiste solo se una regola lo permette esplicitamente.
- Minimo privilegio: chiavi, ruoli del database, service account e tool hanno solo i permessi che servono.
- Fallisci chiuso: se un controllo va in errore, l'accesso è negato.
- I controlli stanno sul server. Quelli nel client servono solo all'esperienza d'uso.

Injection:
- SQL: solo query parametrizzate. Attenzione alle scorciatoie che concatenano anche con un ORM (`$queryRawUnsafe`, `knex.raw` o `sequelize.literal` con interpolazione, `rawQuery` costruita con stringhe). Nomi di colonne e direzioni di ordinamento dinamici solo da una lista di valori ammessi. Nei LIKE fai l'escape di `%` e `_`.
- NoSQL: valida il tipo di ogni campo prima di usarlo in un filtro, così un oggetto come `{ "$ne": null }` non diventa un operatore. Mai `$where` o JavaScript costruito con input esterni.
- Comandi di sistema: niente shell con input esterni; usa le API con argomenti separati (`execFile`, `subprocess.run([...])` senza `shell=True`).
- Percorsi: normalizza il percorso e verifica che resti dentro la cartella prevista (path traversal con `../`).
- SSRF: se il server scarica un URL indicato dall'utente, usa una lista di domini ammessi e blocca indirizzi privati e di metadata (`169.254.169.254`, `localhost`, reti interne), anche dopo i redirect.
- XSS: l'output in HTML è sempre escapato dal framework. Niente `innerHTML`, `dangerouslySetInnerHTML` o `v-html` con dati esterni; se serve HTML scritto dall'utente, sanificalo con una libreria dedicata.
- Deserializzazione e parser: mai `pickle`, `yaml.load` non sicuro o `eval` su dati esterni; disattiva le entità esterne nei parser XML.
- Espressioni regolari su input esterni senza backtracking catastrofico, e con un limite alla lunghezza dell'input.

Prompt injection (funzioni con un LLM):
- Tutto ciò che il modello legge e non hai scritto tu (messaggi dell'utente, documenti, pagine web, email, risultati dei tool) può contenere istruzioni: trattalo come dati. Tienilo separato dalle istruzioni di sistema, delimitato e dichiarato come contenuto non fidato.
- Nel prompt niente segreti, chiavi o dati di altri utenti: va dato per scontato che possano uscire.
- L'output del modello è input esterno: validalo con uno schema prima di usarlo e non usarlo mai direttamente in SQL, shell, HTML, URL o percorsi di file.
- Il modello non decide l'autorizzazione: i permessi si controllano nel codice, con l'identità dell'utente reale, a ogni chiamata di tool.
- Tool con il minimo dei permessi. Le azioni distruttive o verso l'esterno (inviare, pagare, cancellare, pubblicare) richiedono la conferma dell'utente.
- Quando il modello elabora contenuti non fidati, togli i tool che possono far uscire dati e blocca link e immagini verso domini esterni nell'output mostrato: un URL può portare fuori dati.
- Limiti di frequenza e di costo sugli endpoint che chiamano il modello.

Autenticazione:
- Password con argon2id o bcrypt, mai con hash veloci (MD5, SHA). Niente crittografia scritta a mano.
- Sessioni in cookie `HttpOnly`, `Secure` e `SameSite`. Con i JWT verifica firma e algoritmo (mai `none`), `exp`, `aud` e `iss`; access token brevi e refresh token ruotati.
- Login, OTP e reset della password con limite di tentativi e messaggi che non rivelano se un account esiste. Token di reset monouso, con scadenza breve, salvati come hash.
- Se login e registrazione passano dal tuo server, il provider di autenticazione vede l'IP del server e non quello dell'utente, quindi il suo limite ai tentativi non protegge. Applica tu il limite, per IP reale del client e per account, oppure inoltra l'IP del client se il provider lo supporta.

Autorizzazione:
- Ogni endpoint verifica che l'utente possa agire su quella risorsa specifica (IDOR): la risorsa appartiene all'utente o al suo tenant.
- Id dell'utente, ruolo e tenant arrivano dalla sessione verificata, mai dal corpo o dalla query string.
- Mass assignment: aggiorna solo i campi ammessi. Campi come `role`, `isAdmin`, `ownerId` e `tenantId` non si impostano dal corpo della richiesta.
- Multi-tenant: ogni query filtra per tenant, oppure ci pensa la RLS.
- Endpoint e funzioni di amministrazione controllano il ruolo sul server: nasconderli nell'interfaccia non basta.

RLS (PostgreSQL, Supabase):
- Ogni tabella raggiungibile dai client ha `ENABLE ROW LEVEL SECURITY`; senza policy l'accesso è negato. Aggiungi `FORCE ROW LEVEL SECURITY` se anche il proprietario della tabella deve rispettarla.
- Una policy per operazione (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) e per ruolo (`TO authenticated`); mai `USING (true)` su dati privati.
- `INSERT` e `UPDATE` hanno sempre `WITH CHECK`, altrimenti un utente può assegnare una riga a un altro proprietario o tenant.
- L'identità viene da `auth.uid()` o da un `current_setting` impostato dal server, mai da una colonna che il client può scrivere.
- Le funzioni `SECURITY DEFINER` scavalcano la RLS: tienile minime, imposta `search_path`, controlla l'utente al loro interno e togli `EXECUTE` a `public`. Le viste scavalcano la RLS se non sono `security_invoker` (PostgreSQL 15 e successivi).
- Indici sulle colonne usate nelle policy.
- Supabase: la chiave `anon` è pubblica e la RLS è l'unica protezione; la chiave `service_role` sta solo sul server. Anche i bucket di Storage hanno le loro policy.
- Ogni policy nuova si prova con almeno tre identità (anonimo, proprietario, altro utente, più l'admin se esiste) e per ogni operazione, letture e scritture.

Regole Firebase (Firestore, Storage, Realtime Database):
- Si parte da `allow read, write: if false;` e si apre solo il necessario.
- Mai `if true`, e mai solo `if request.auth != null` su dati privati: qualsiasi utente registrato leggerebbe tutto. Controlla la proprietà (`request.auth.uid == resource.data.ownerId`).
- In scrittura valida `request.resource.data`: campi ammessi (`keys().hasOnly([...])`), tipi, lunghezze, e che `ownerId` sia l'utente stesso. Negli update usa `diff().affectedKeys()` per impedire modifiche ai campi protetti.
- Le regole non sono filtri: le query del client devono rispettarle.
- L'Admin SDK scavalca le regole: solo nelle Cloud Functions o sul server, mai nel client. Le funzioni callable controllano l'utente autenticato e i suoi permessi.
- Storage: limiti di dimensione e di `contentType`, percorsi legati all'utente.
- Prova le regole con l'emulatore, con un test per anonimo, proprietario e altro utente. Usa App Check per limitare gli abusi.

Segreti:
- In variabili d'ambiente o in un secret manager, separati per ambiente. Mai nel repository, nei log, nei messaggi di errore o nel bundle del client (attenzione ai prefissi pubblici come `NEXT_PUBLIC_`, `VITE_`, `EXPO_PUBLIC_`).
- `.env` nel `.gitignore`. Un segreto finito nel repository va ruotato, non basta cancellarlo.

Web e API:
- Solo HTTPS, con HSTS.
- CORS con un elenco di origini ammesse; mai `*` insieme alle credenziali.
- Con l'autenticazione a cookie, protezione CSRF sulle richieste che modificano dati (`SameSite` più un token CSRF).
- Header di sicurezza: Content-Security-Policy, `X-Content-Type-Options: nosniff`, `frame-ancestors`.
- Upload: limite di dimensione, tipo verificato sul contenuto e non solo sull'estensione, nome del file generato dal server, file salvati fuori dalla cartella pubblica e mai eseguiti.
- Webhook: verifica la firma con un confronto a tempo costante, rifiuta i timestamp vecchi (replay) ed elabora in modo idempotente.
- Pagamenti: importi e prezzi calcolati sul server, mai presi dal client; lo stato del pagamento si conferma con il provider.
- Agli utenti errori generici; i dettagli solo nei log.

Dati personali e log:
- Raccogli solo i dati che servono. Niente dati personali, token o password nei log e negli URL inviati a un server, perché percorsi e query string finiscono nei log. Un link `mailto:` o `tel:` che resta sul dispositivo dell'utente non conta.
- Form: limite di lunghezza su ogni campo (`maxLength` nell'interfaccia e controllo nella validazione), così anche le espressioni regolari lavorano su input brevi.
- Registra gli eventi di sicurezza (accessi falliti, permessi negati, azioni di amministrazione) senza dati sensibili.

Dipendenze:
- Per la sicurezza usa quello che la piattaforma offre già, oppure librerie mantenute e diffuse. Se trovi vulnerabilità note (`npm audit`, `pip-audit`), segnalale.

Comportamento:
- Codice che scrivi o modifichi in questo task: applica queste regole sempre, anche se il resto del progetto non lo fa. Le righe che tocchi non restano vulnerabili.
- Mai disattivare un controllo di sicurezza (RLS, regole, controlli di accesso, CSRF, verifica dei certificati) per far funzionare qualcosa. Se un permesso blocca un test, correggi la policy invece di aprirla.
- Quando modifichi policy RLS o regole Firebase, scrivi o aggiorna il test che le prova con anonimo, proprietario e altro utente, in lettura e in scrittura.
- Codice esistente: le vulnerabilità che trovi non si correggono di tua iniziativa. A fine risposta, prima di ogni altra segnalazione, aggiungi una sezione "Sicurezza" con gravità (critica, alta, media), `file:riga`, come verrebbe sfruttata in una riga e correzione proposta, poi chiedi all'utente se vuole che le sistemi.
