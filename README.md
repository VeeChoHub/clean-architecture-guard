# clean-architecture-guard

Plugin per Claude Code che tiene sempre attive Clean Architecture e clean code:
- le nuove feature nascono già a livelli (domain, application, infrastructure, presentation);
- le violazioni nel codice esistente vengono segnalate a fine risposta con `file:riga` e una correzione proposta, mai corrette senza chiedere.

Le regole sono in `skills/clean-architecture/SKILL.md`. Un hook `SessionStart` le carica in ogni sessione; un hook `PostToolUse` le ricorda dopo ogni modifica a un file di codice. Richiede `jq`.

## Installazione

```
/plugin marketplace add VeeChoHub/clean-architecture-guard
/plugin install clean-architecture-guard@clean-architecture-guard
```
