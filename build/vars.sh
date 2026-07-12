#!/bin/bash
export BUILD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT_DIR="$(cd "$BUILD_DIR/.." && pwd)"
export CHROOT="$BUILD_DIR/chroot"
export REPO_DIR="$ROOT_DIR/repo"
export SCRIPTS_DIR="$BUILD_DIR/scripts"
export STAGES_DIR="$BUILD_DIR/stages"

export VERSION="1.0.0"
export MAINTAINER="Alinix OS <dev@alinix.io>"

export DEBIAN_SUITE="stable"
export DEBIAN_MIRROR="http://deb.debian.org/debian"
export ARCH="amd64"

export ALINIX_PKGS="alinix-desktop jeffutils alinix-ali alinix-apparence alinix-fildem alinix-jexplorer alinix-notex alinix-zip alinix-jinstaller alinix-jandroid alinix-jwin"

export BASE_PKGS="gnome-shell firefox-esr ptyxis gnome-disk-utility file-roller gnome-calendar gnome-clocks gnome-calculator eog totem flatpak gnome-software gnome-software-plugin-flatpak network-manager network-manager-gnome pipewire pipewire-pulse pipewire-alsa wireplumber sddm dconf-cli dconf-gsettings-backend dbus dbus-user-session plymouth plymouth-themes plymouth-label live-boot live-config live-config-systemd live-tools user-setup sudo"

export DEV_PKGS="build-essential git curl wget python3 python3-pip nodejs cargo rustc openjdk-17-jdk"

export FONT_PKGS="fonts-inter fonts-jetbrains-mono fonts-noto"

# Drivers de vídeo + guest tools para TODOS os hypervisors. Instalados direto
# na imagem (stage 10), não só no primeiro boot — se o driver de vídeo certo
# não estiver presente já no primeiro boot, o Xorg/GDM falha e a tela trava no
# splash (ex.: vmwgfx carregando num hypervisor que não é VMware).
#
# - xserver-xorg-video-*: drivers DDX para cada plataforma (fbdev/vesa são o
#   fallback universal quando nenhum KMS funciona).
# - mesa-*: GL por software (llvmpipe), garante desktop mesmo sem aceleração.
# - guest tools: integração (clipboard, resize, drivers) por hypervisor.
export VM_PKGS="\
xserver-xorg xserver-xorg-core xserver-xorg-legacy \
gnome-session xwayland \
xserver-xorg-video-qxl xserver-xorg-video-vmware \
xserver-xorg-video-fbdev xserver-xorg-video-vesa \
xserver-xorg-video-amdgpu xserver-xorg-video-ati \
xserver-xorg-video-nouveau xserver-xorg-video-intel \
mesa-utils libgl1-mesa-dri mesa-vulkan-drivers \
spice-vdagent qemu-guest-agent \
open-vm-tools open-vm-tools-desktop \
virtualbox-guest-x11 virtualbox-guest-utils \
xserver-xorg-input-all"

# Repositório oficial Alinix
export ALINIX_REPO="https://jefferson-it.github.io/alinix-repo"