#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 20: Configurar skeleton do usuário"
echo "================================================"

echo ">> Criando estrutura de diretórios padrão..."
sudo mkdir -p "$CHROOT/etc/skel/Desktop"
sudo mkdir -p "$CHROOT/etc/skel/Documents"
sudo mkdir -p "$CHROOT/etc/skel/Downloads"
sudo mkdir -p "$CHROOT/etc/skel/Music"
sudo mkdir -p "$CHROOT/etc/skel/Pictures"
sudo mkdir -p "$CHROOT/etc/skel/Videos"
sudo mkdir -p "$CHROOT/etc/skel/Templates"
sudo mkdir -p "$CHROOT/etc/skel/Public"

echo ">> Aplicando permissões padrão..."
# `nullglob`-safe: sem os `-d`/loop, um glob que não casa passaria o literal
# "$CHROOT/etc/skel/*/" pro chmod e, com set -e, derrubaria o stage.
for d in "$CHROOT/etc/skel"/*/; do
    [ -d "$d" ] && sudo chmod 755 "$d"
done

echo ">> Criando arquivos de configuração padrão..."
sudo mkdir -p "$CHROOT/etc/skel/.config/dconf"
sudo tee "$CHROOT/etc/skel/.config/dconf/user" < /dev/null > /dev/null 2>&1 || true

echo ">> Configurando sessão GNOME como padrão..."
# Com SDDM, a sessão default é definida em /etc/sddm.conf.d. Aponta para a
# sessão GNOME sobre Xorg (gnome-xorg.desktop) — mais tolerante em VM que a
# Wayland. O greeter lembra a última sessão por usuário; isto é só o default.
sudo mkdir -p "$CHROOT/etc/sddm.conf.d"
sudo tee "$CHROOT/etc/sddm.conf.d/20-alinix-session.conf" > /dev/null << 'SDDMSESS'
[Autologin]
Session=gnome-xorg.desktop
SDDMSESS

echo ">> Stage 20 concluído"
