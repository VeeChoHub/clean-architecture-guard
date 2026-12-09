#!/usr/bin/env bash
# Carica le regole della skill in ogni sessione, così sono sempre attive.
skill="$(dirname "$0")/../skills/clean-architecture/SKILL.md"
awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{f=0;next} !f' "$skill" |
  jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
