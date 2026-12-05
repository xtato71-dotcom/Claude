#!/bin/bash
# Installa i plugin Superpowers e Karpathy skills nelle sessioni cloud,
# che non scaricano da sole i plugin dichiarati in .claude/settings.json.
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

installed="$HOME/.claude/plugins/installed_plugins.json"

# marketplace  sorgente GitHub  plugin
plugins=(
  "superpowers-marketplace obra/superpowers-marketplace superpowers"
  "karpathy-skills forrestchang/andrej-karpathy-skills andrej-karpathy-skills"
)

for entry in "${plugins[@]}"; do
  read -r marketplace repo plugin <<< "$entry"
  id="$plugin@$marketplace"

  # Salta se il plugin risulta già installato
  if [ -f "$installed" ] && grep -q "\"$id\"" "$installed"; then
    continue
  fi

  if ! claude plugin marketplace list 2>/dev/null | grep -q "> $marketplace\$"; then
    claude plugin marketplace add "$repo" >&2
  fi
  claude plugin install "$id" --scope user -y >&2
done
