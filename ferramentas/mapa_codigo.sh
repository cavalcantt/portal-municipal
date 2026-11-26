#!/usr/bin/env bash
# Gera o mapa do código com o graphify. Sem IA e sem custo.
#   bash ferramentas/mapa_codigo.sh            -> graphify-out/graph.html (navegador)
#   bash ferramentas/mapa_codigo.sh obsidian   -> também graphify-out/obsidian/ (abrir no Obsidian)
set -e
cd "$(dirname "$0")/.."
GRAPHIFY="${GRAPHIFY:-graphify}"
command -v "$GRAPHIFY" >/dev/null 2>&1 || GRAPHIFY="$APPDATA/Python/Python313/Scripts/graphify"
"$GRAPHIFY" update .
if [ "$1" = "obsidian" ]; then
  "$GRAPHIFY" export obsidian --graph graphify-out/graph.json --dir graphify-out/obsidian
  echo "Obsidian: abra a pasta graphify-out/obsidian como vault (ou a raiz do projeto)."
fi
echo "Pronto: abra graphify-out/graph.html no navegador."
