#!/usr/bin/env bash
# Dopo ogni modifica a un file di codice ricorda a Claude di ricontrollarlo.
f=$(jq -r '.tool_input.file_path // .tool_response.filePath // empty')
case "$f" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.py|*.go|*.java|*.kt|*.kts|*.swift|*.dart|*.rb|*.php|*.cs|*.rs|*.scala|*.vue|*.svelte)
    jq -n --arg f "$f" '{hookSpecificOutput:{hookEventName:"PostToolUse",additionalContext:("Clean Architecture: hai appena modificato " + $f + ". Verifica il codice che hai scritto e quello che hai letto per questo task rispetto alle regole della skill clean-architecture. Violazioni nel codice esistente: non correggerle da solo, elencale a fine risposta e chiedi se sistemarle.")}}'
    ;;
esac
