#!/usr/bin/env bash
# Gera o mapa do código (grafo interativo) com o graphify. Sem IA e sem custo.
# Saída: graphify-out/graph.html (abrir no navegador) e GRAPH_REPORT.md.
# Para o Obsidian: acrescente "export obsidian --dir graphify-out/obsidian".
set -e
cd "$(dirname "$0")/.."
GRAPHIFY="${GRAPHIFY:-graphify}"
"$GRAPHIFY" update .
echo "Pronto: abra graphify-out/graph.html"
