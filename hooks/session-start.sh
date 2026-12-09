#!/usr/bin/env bash
# Carica in ogni sessione un nucleo breve di regole. Deve restare sotto il limite di Claude Code per il testo
# degli hook (oltre, il modello ne vede solo un'anteprima): le regole complete sono nelle skill, caricate con lo strumento Skill.
jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}' "$(dirname "$0")/session-context.md"
