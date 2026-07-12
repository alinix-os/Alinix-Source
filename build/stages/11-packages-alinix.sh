#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 11: Instalar pacotes oficiais Alinix"
echo "================================================"

bash "$SCRIPTS_DIR/mount.sh"

# Garante índice APT atualizado e validado, mesmo quando o build é iniciado
# diretamente neste stage (ex.: ./setup.sh 11) sem passar pelo stage 00.
bash "$SCRIPTS_DIR/apt-update-alinix.sh"

echo ">> Instalando alinix-desktop (temas, extensões, wallpapers)..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y alinix-desktop --no-install-recommends

echo ">> Instalando aplicativos oficiais..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    $ALINIX_PKGS \
    --no-install-recommends

echo ">> Instalando JeffUtils..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y jeffutils --no-install-recommends

echo ">> Configurando prioridade JeffUtils no PATH..."
sudo tee "$CHROOT/etc/profile.d/jeffutils.sh" > /dev/null << 'EOF'
# JeffUtils tem prioridade no PATH. O pacote instala os binários (incl. jsh)
# em /opt/jeffutils — NÃO em /usr/local/jutils nem /opt/jutils/bin.
export PATH="/opt/jeffutils:$PATH"
EOF

sudo chmod 644 "$CHROOT/etc/profile.d/jeffutils.sh"

echo ">> Stage 11 concluído"
