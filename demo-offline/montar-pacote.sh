#!/bin/bash
# Monta o zip da demonstração offline (rodar na raiz do repositório):
#   bash demo-offline/montar-pacote.sh
# Sai em demo-offline/dist/delicia-doces-demo-offline.zip (fora do Git).
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
SAIDA="$RAIZ/demo-offline/dist"
PCT="$SAIDA/delicia-doces-demo"
rm -rf "$PCT" && mkdir -p "$PCT/backend/prisma" "$PCT/dados"
cp -r "$RAIZ/backend/src" "$PCT/backend/"
cp "$RAIZ/backend/prisma/schema.prisma" "$PCT/backend/prisma/"
cp "$RAIZ/demo-offline/demo.sql" "$PCT/dados/"
cp "$RAIZ/demo-offline/iniciar.mjs" "$RAIZ/demo-offline/LEIA-ME.txt" "$RAIZ"/demo-offline/Iniciar* "$PCT/"
cp "$RAIZ/demo-offline/iniciar-linux.sh" "$PCT/" 2>/dev/null || true
chmod +x "$PCT"/*.command
cp "$RAIZ/demo-offline/pacote.package.json" "$PCT/package.json"
(cd "$RAIZ/frontend" && npx vite build --outDir "$PCT/web" --emptyOutDir)
(cd "$PCT" && npm install --omit=dev --legacy-peer-deps --no-audit --no-fund)
(cd "$RAIZ/backend" && npx prisma generate --schema "$PCT/backend/prisma/schema.prisma")
(cd "$SAIDA" && rm -f delicia-doces-demo-offline.zip && zip -qr -X delicia-doces-demo-offline.zip delicia-doces-demo)
echo "Pronto: $SAIDA/delicia-doces-demo-offline.zip"
