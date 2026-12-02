#!/bin/bash
cd "$(dirname "$0")"
if ! command -v node >/dev/null 2>&1; then
  echo ""; echo "  O Node.js não está instalado. Instale a versão LTS em https://nodejs.org e rode de novo."; echo ""
  read -n 1 -s -r -p "  Aperte uma tecla para fechar."; exit 1
fi
node iniciar.mjs
