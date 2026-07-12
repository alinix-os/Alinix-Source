#!/usr/bin/env bash
# Instalador do tema Plymouth do Alinix.
# Requer privilégios de root.
set -euo pipefail

THEME_NAME="alinix"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="/usr/share/plymouth/themes/${THEME_NAME}"

if [[ $EUID -ne 0 ]]; then
    echo "Execute como root (sudo)." >&2
    exit 1
fi

echo ">> Instalando arquivos em ${DEST_DIR}"
install -d "${DEST_DIR}"
install -m 0644 "${SRC_DIR}/alinix.plymouth" "${DEST_DIR}/"
install -m 0644 "${SRC_DIR}/alinix.script"   "${DEST_DIR}/"
install -m 0644 "${SRC_DIR}/logo.png"        "${DEST_DIR}/"
install -m 0644 "${SRC_DIR}/progress_box.png" "${DEST_DIR}/"
install -m 0644 "${SRC_DIR}/progress_bar.png" "${DEST_DIR}/"

echo ">> Definindo como tema padrão"
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme -R "${THEME_NAME}"
else
    # Fallback para distros sem o utilitário (ex.: baseadas em Arch)
    if command -v update-alternatives >/dev/null 2>&1; then
        update-alternatives --install \
            /usr/share/plymouth/themes/default.plymouth default.plymouth \
            "${DEST_DIR}/alinix.plymouth" 100
        update-alternatives --set default.plymouth "${DEST_DIR}/alinix.plymouth"
    fi
    # Reconstruir o initramfs
    if command -v update-initramfs >/dev/null 2>&1; then
        update-initramfs -u
    elif command -v mkinitcpio >/dev/null 2>&1; then
        mkinitcpio -P
    elif command -v dracut >/dev/null 2>&1; then
        dracut -f
    fi
fi

echo ">> Concluído. Teste com: plymouthd --debug ; plymouth --show-splash"
