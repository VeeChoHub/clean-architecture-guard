#!/usr/bin/env bash
# Carica le regole di tutte le skill in ogni sessione, così sono sempre attive.
for skill in "$(dirname "$0")"/../skills/*/SKILL.md; do
  awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{f=0;next} !f' "$skill"
done | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
