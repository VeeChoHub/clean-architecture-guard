# clean-architecture-guard

Plugin per Claude Code che tiene sempre attive Clean Architecture, clean code e backend design:
- le nuove feature nascono già a livelli (domain, application, infrastructure, presentation);
- lato server, prima di scrivere codice Claude mostra schema dati (campi, chiavi, vincoli, relazioni), endpoint (metodo, percorso, input, output, status code), regole e transazioni;
- i nomi nel codice sono in inglese: nei file che Claude modifica, quelli in un'altra lingua vengono tradotti in automatico, con il nome originale in un commento accanto alla dichiarazione (`// it: calcolaTotale`). Restano invariati testi per l'utente, commenti, nomi di file e cartelle e nomi salvati o esposti all'esterno (colonne, campi JSON, API), per cui si usa la mappatura del framework;
- le altre violazioni nel codice esistente vengono segnalate a fine risposta con `file:riga` e una correzione proposta, mai corrette senza chiedere. Problemi di sicurezza e rischi di perdita di dati vengono segnalati per primi.

Le regole sono in due skill:
- `skills/clean-architecture/SKILL.md`: livelli, regola delle dipendenze, clean code;
- `skills/backend-design/SKILL.md`: modello dati e migrazioni, endpoint, logica e transazioni, sicurezza, log.

Un hook `SessionStart` carica tutte le skill in ogni sessione; un hook `PostToolUse` le ricorda dopo ogni modifica a un file di codice, a uno schema (`.prisma`, `.graphql`) o a una migrazione (`.sql`). Richiede `jq`.

## Installazione

```
/plugin marketplace add VeeChoHub/clean-architecture-guard
/plugin install clean-architecture-guard@clean-architecture-guard
```
