#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 10: Instalar pacotes base Debian"
echo "================================================"

# Montar filesystems pro chroot
bash "$SCRIPTS_DIR/mount.sh"

echo ">> Atualizando índices e corrigindo pacotes quebrados..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get update
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get -f install -y

echo ">> Instalando ambiente GNOME e drivers..."

sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    $BASE_PKGS \
    $FONT_PKGS \
    --no-install-recommends

echo ">> Instalando firmware e codecs..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    firmware-linux firmware-linux-nonfree \
    libavcodec-extra \
    --no-install-recommends || echo ">> (avisos não críticos)"

echo ">> Instalando kernel padrão..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y \
    linux-image-amd64 linux-headers-amd64 \
    --no-install-recommends

echo ">> Instalando drivers de vídeo e guest tools (todos os hypervisors)..."
# Instala pacote a pacote: alguns drivers/guest-tools não existem em todo
# mirror (ex.: virtualbox-guest-x11). Um pacote ausente NÃO deve abortar o
# build — só logamos e seguimos, garantindo que os que existem entrem na imagem.
for pkg in $VM_PKGS; do
    if sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$pkg"; then
        echo "   + $pkg"
    else
        echo "   - $pkg indisponível neste mirror, ignorando"
        sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get -f install -y || true
    fi
done

echo ">> Stage 10 concluído"
