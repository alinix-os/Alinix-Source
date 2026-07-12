#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 00: Preparar chroot Debian base"
echo "================================================"

if [ ! -d "$CHROOT" ]; then
    echo ">> Criando chroot mínimo com debootstrap..."
    sudo debootstrap \
        --variant=minbase \
        --arch="$ARCH" \
        "$DEBIAN_SUITE" \
        "$CHROOT" \
        "$DEBIAN_MIRROR"
    echo ">> Base Debian $DEBIAN_SUITE instalada em $CHROOT"
else
    echo ">> Chroot já existe em $CHROOT, pulando debootstrap"
fi

echo ">> Configurando repositório local Alinix..."
sudo mkdir -p "$CHROOT/etc/apt/sources.list.d"
sudo mkdir -p "$CHROOT/etc/apt/trusted.gpg.d"

bash "$SCRIPTS_DIR/mount.sh"

# ----------------------------------------------------------------------------
# APT 100% NÃO-INTERATIVO dentro do chroot
# ----------------------------------------------------------------------------
# Sem isto, pacotes como keyboard-configuration/console-setup/tzdata disparam
# um prompt debconf ("Please select the layout matching the keyboard...") que
# TRAVA o build esperando input no terminal. Fixamos o frontend do debconf como
# noninteractive de forma PERSISTENTE (todo apt-get no chroot herda) e
# pré-respondemos as perguntas de teclado/locale para valores sãos.
echo ">> Configurando APT não-interativo no chroot..."
sudo mkdir -p "$CHROOT/etc/apt/apt.conf.d"
sudo tee "$CHROOT/etc/apt/apt.conf.d/90alinix-noninteractive" > /dev/null << 'APTCONF'
APT::Get::Assume-Yes "true";
Dpkg::Options { "--force-confdef"; "--force-confold"; };
APTCONF

# DEBIAN_FRONTEND para todo processo do chroot (apt chama dpkg -> debconf).
sudo tee "$CHROOT/etc/environment" > /dev/null << 'ENVEOF'
DEBIAN_FRONTEND=noninteractive
DEBCONF_NONINTERACTIVE_SEEN=true
ENVEOF

# Pré-semeia as respostas do teclado (ABNT2/br) e do console-setup, para o
# pacote não perguntar nada ao ser instalado/configurado.
sudo chroot "$CHROOT" bash -c '
    debconf-set-selections << "SEL" 2>/dev/null || true
keyboard-configuration keyboard-configuration/layoutcode string br
keyboard-configuration keyboard-configuration/xkb-keymap select br
keyboard-configuration keyboard-configuration/modelcode string abnt2
console-setup console-setup/charmap47 select UTF-8
tzdata tzdata/Areas select America
tzdata tzdata/Zones/America select Sao_Paulo
SEL
' || true

# O chroot minbase NÃO tem CAs raiz instaladas. Sem elas, qualquer repo HTTPS
# (como o GitHub Pages, que serve o repo Alinix) falha o handshake TLS com
# "certificate verify failed". Instalamos ca-certificates a partir do mirror
# Debian (que é HTTP e funciona sem CAs) ANTES de adicionar o repo Alinix.
echo ">> Instalando ca-certificates e curl no chroot (necessário para HTTPS)..."
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get update
# curl é necessário logo abaixo para baixar a chave GPG do repo Waydroid.
sudo chroot "$CHROOT" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl
sudo chroot "$CHROOT" update-ca-certificates

# Repositório oficial Alinix
sudo tee "$CHROOT/etc/apt/sources.list.d/alinix.list" > /dev/null << EOF
deb [trusted=yes] $ALINIX_REPO alinix main
EOF

# ----------------------------------------------------------------------------
# Repositório Waydroid
# ----------------------------------------------------------------------------
# waydroid NÃO existe nos repositórios do Debian; alinix-jandroid depende dele.
# Adicionamos o repo oficial do Waydroid (https://repo.waydro.id) com a suíte
# correspondente ao Debian do chroot (trixie = Debian 13). Baixamos a chave
# GPG e a instalamos em keyrings/, referenciando-a via signed-by (sem usar
# trusted=yes, que desabilitaria a verificação de assinatura).
echo ">> Configurando repositório Waydroid..."
WAYDROID_SUITE="trixie"
sudo mkdir -p "$CHROOT/usr/share/keyrings"
# ca-certificates já foi instalado acima, então o HTTPS do repo.waydro.id funciona.
sudo chroot "$CHROOT" bash -c "
    set -e
    curl -fsSL https://repo.waydro.id/waydroid.gpg -o /usr/share/keyrings/waydroid.gpg
"
sudo tee "$CHROOT/etc/apt/sources.list.d/waydroid.list" > /dev/null << EOF
deb [signed-by=/usr/share/keyrings/waydroid.gpg] https://repo.waydro.id/ $WAYDROID_SUITE main
EOF

# Atualizar e validar índice APT do repo Alinix (com retry + verificação).
bash "$SCRIPTS_DIR/apt-update-alinix.sh"

echo ">> Stage 00 concluído"
