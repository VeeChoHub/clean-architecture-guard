#!/usr/bin/env bash
# Carica in ogni sessione le skill sempre attive. Le altre (security-basics) le carica Claude quando servono.
dir="$(dirname "$0")/../skills"
for name in clean-architecture backend-design; do
  awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{f=0;next} !f' "$dir/$name/SKILL.md"
done | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
