#!/bin/bash
# Instala el servidor de Archipelago 64 en Ubuntu (AWS EC2) y lo deja actualizándose solo.
# Uso (en la consola del servidor):
#   curl -fsSL https://raw.githubusercontent.com/VadiStark/archipegalo64/main/servidor/instalar.sh | sudo bash -s -- Vadi
# (el último dato es el nombre del dueño del mundo: el que puede editar todo)
set -e
REPO_RAW="${REPO_RAW:-https://raw.githubusercontent.com/VadiStark/archipegalo64/main}"
GODOT_VER="4.7.2"
DUENO="${1:-Vadi}"
DIR=/opt/archipelago64

case "$(uname -m)" in
  aarch64|arm64) GARCH=arm64 ;;
  *) GARCH=x86_64 ;;
esac

echo "== Instalando lo necesario"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y -q
apt-get install -y -q curl unzip python3 ca-certificates

echo "== Usuario y carpeta del servidor"
id -u archipelago64 >/dev/null 2>&1 || useradd -r -m -d "$DIR" -s /usr/sbin/nologin archipelago64
mkdir -p "$DIR"
cd "$DIR"

echo "== Motor del juego (Godot $GODOT_VER, $GARCH)"
curl -fsSL -o godot.zip "https://github.com/godotengine/godot/releases/download/${GODOT_VER}-stable/Godot_v${GODOT_VER}-stable_linux.${GARCH}.zip"
unzip -o -q godot.zip
mv -f "Godot_v${GODOT_VER}-stable_linux.${GARCH}" godot
chmod +x godot
rm -f godot.zip

echo "== El juego (la versión más nueva)"
curl -fsSL -o actualizar.sh "$REPO_RAW/servidor/actualizar.sh"
chmod +x actualizar.sh
REPO_RAW="$REPO_RAW" ./actualizar.sh --primera

echo "== Servicio (se prende solo al encender y si se cierra)"
cat > /etc/systemd/system/archipelago64.service <<UNIT
[Unit]
Description=Servidor de Archipelago 64
After=network-online.target
Wants=network-online.target

[Service]
User=archipelago64
WorkingDirectory=$DIR
ExecStart=$DIR/godot --headless --main-pack $DIR/juego.pck -- --servidor --apagar=$DIR/apagar --dueno=$DUENO
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT

cat > /etc/systemd/system/archipelago64-actualizar.service <<UNIT
[Unit]
Description=Revisa si hay una versión nueva de Archipelago 64

[Service]
Type=oneshot
Environment=REPO_RAW=$REPO_RAW
ExecStart=$DIR/actualizar.sh
UNIT

cat > /etc/systemd/system/archipelago64-actualizar.timer <<UNIT
[Unit]
Description=Cada 2 minutos: ¿hay versión nueva de Archipelago 64?

[Timer]
OnBootSec=1min
OnUnitActiveSec=2min

[Install]
WantedBy=timers.target
UNIT

chown -R archipelago64:archipelago64 "$DIR"
systemctl daemon-reload
systemctl enable --now archipelago64.service archipelago64-actualizar.timer

IP=$(curl -fsS --max-time 5 https://checkip.amazonaws.com 2>/dev/null || echo "la IP elástica de tu servidor")
echo ""
echo "=================================================="
echo " LISTO: el servidor de Archipelago 64 está prendido."
echo " Versión: $(cat $DIR/version.txt)"
echo " Dirección para jugar: $IP  (puerto UDP 24680)"
echo " Dueño del mundo: $DUENO"
echo " Se actualiza solo cada vez que hay versión nueva."
echo " Ver lo que pasa:  sudo journalctl -u archipelago64 -f"
echo "=================================================="
