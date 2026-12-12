#!/bin/bash
# ¿Hay versión nueva del juego en GitHub? Si sí: la baja, la pone en su lugar y le avisa al servidor
# (avisa a los jugadores, guarda el mundo y se reinicia solo con la versión nueva).
set -e
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/VadiStark/archipegalo64/main}"
DIR="${DIR:-/opt/archipelago64}"
cd "$DIR"
curl -fsSL -o version.json.nuevo "$REPO_RAW/version.json?$(date +%s)"
NUEVA=$(python3 -c "import json;print(json.load(open('version.json.nuevo'))['version'])")
TAM=$(python3 -c "import json;print(json.load(open('version.json.nuevo')).get('tamano',0))")
SHA=$(python3 -c "import json;print(json.load(open('version.json.nuevo')).get('sha256',''))")
PCK=$(python3 -c "import json;print(json.load(open('version.json.nuevo')).get('pck','juego.pck'))")
ACTUAL=$(cat version.txt 2>/dev/null || echo "")
if [ "$NUEVA" = "$ACTUAL" ] && [ -f juego.pck ]; then
  rm -f version.json.nuevo
  exit 0
fi
echo "Versión nueva: $ACTUAL -> $NUEVA"
curl -fsSL -o juego.pck.nuevo "$REPO_RAW/$PCK?v=$NUEVA"
if [ "$TAM" != "0" ] && [ "$(stat -c %s juego.pck.nuevo)" != "$TAM" ]; then
  echo "La descarga llegó incompleta; se intenta en la siguiente vuelta"
  rm -f juego.pck.nuevo
  exit 1
fi
if [ -n "$SHA" ] && [ "$(sha256sum juego.pck.nuevo | cut -d' ' -f1)" != "$SHA" ]; then
  echo "La descarga llegó dañada; se intenta en la siguiente vuelta"
  rm -f juego.pck.nuevo
  exit 1
fi
# (el servidor que está corriendo sigue usando el archivo viejo hasta que se reinicie)
mv -f juego.pck.nuevo juego.pck
mv -f version.json.nuevo version.json
echo "$NUEVA" > version.txt
chown archipelago64:archipelago64 juego.pck version.json version.txt 2>/dev/null || true
if [ "$1" != "--primera" ]; then
  # avisa al servidor: en 15 s guarda, se cierra y el sistema lo vuelve a abrir con la versión nueva
  touch apagar
  chown archipelago64:archipelago64 apagar 2>/dev/null || true
fi
