#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Gerar ISO do Alinix"
echo "================================================"

ISO_DIR="$BUILD_DIR/iso"
ISO_OUTPUT="$BUILD_DIR/alinix-${VERSION}-${ARCH}.iso"

mkdir -p "$ISO_DIR/live"
mkdir -p "$ISO_DIR/boot/grub"

# Defesa em profundidade: garante que NENHUM bind (/proc /sys /dev /run) está
# montado dentro do chroot antes de empacotar. Se sobrar montado, o mksquashfs
# tenta ler /proc, /sys etc. e produz uma ISO corrompida/gigante. O umount.sh
# sai !=0 se não conseguir desmontar tudo — aqui isso é fatal (set -e), então
# nunca empacotamos um chroot "sujo", mesmo chamado direto (fora do Makefile).
echo ">> Garantindo que o chroot está desmontado..."
sudo bash "$SCRIPTS_DIR/umount.sh"

echo ">> Compactando chroot em squashfs..."
# -xattrs-exclude '^system.posix_acl_.*': as ACLs POSIX vindas do host geram
# dezenas de "Unrecognised xattr prefix system.posix_acl_access" (aviso
# inofensivo, mas polui o log). Excluímos só esse prefixo — os demais xattrs
# (ex.: security.capability, necessário p/ binários com capabilities) ficam.
sudo mksquashfs "$CHROOT" "$ISO_DIR/live/filesystem.squashfs" \
    -comp zstd -noappend \
    -xattrs-exclude '^system.posix_acl_.*'

echo ">> Copiando kernel e initrd..."
# Pega a versão MAIS RECENTE (sort -V) — se o chroot tiver mais de um kernel, o
# glob copiaria um arquivo só por acaso de ordenação, ou (com múltiplos matches)
# o cp falharia. Sem kernel/initrd a ISO é silenciosamente unbootável, então
# aqui é fatal, não `|| true`.
KERNEL_SRC=$(ls -1 "$CHROOT/boot/vmlinuz-"* 2>/dev/null | sort -V | tail -n1)
INITRD_SRC=$(ls -1 "$CHROOT/boot/initrd.img-"* 2>/dev/null | sort -V | tail -n1)
if [ -z "$KERNEL_SRC" ] || [ -z "$INITRD_SRC" ]; then
    echo ">> ERRO: kernel/initrd não encontrados em $CHROOT/boot (rode o stage 10)." >&2
    exit 1
fi
sudo cp "$KERNEL_SRC" "$ISO_DIR/boot/vmlinuz"
sudo cp "$INITRD_SRC" "$ISO_DIR/boot/initrd.img"

echo ">> Configurando GRUB..."
sudo tee "$ISO_DIR/boot/grub/grub.cfg" > /dev/null << 'GRUB'
set timeout=5

insmod all_video
insmod gfxterm
insmod part_gpt
insmod ext2

menuentry "Alinix" {
    linux /boot/vmlinuz boot=live components quiet splash
    initrd /boot/initrd.img
}

menuentry "Alinix (Safe Mode)" {
    linux /boot/vmlinuz boot=live components nomodeset quiet splash
    initrd /boot/initrd.img
}

# Boot direto em console multi-user (SEM GDM/gnome-shell). Sem `quiet`/`splash`,
# então o Plymouth não segura a tela e todas as mensagens do kernel/systemd
# aparecem. `3`/multi-user.target dá um getty utilizável mesmo se o GDM ou o
# gnome-shell estiverem em loop de crash — é aqui que se lê o erro real.
menuentry "Alinix (Debug console - sem GDM)" {
    linux /boot/vmlinuz boot=live components nomodeset systemd.unit=multi-user.target 3 systemd.mask=display-manager.service
    initrd /boot/initrd.img
}
GRUB

echo ">> Gerando ISO..."
# grub-mkrescue monta sozinho uma ISO híbrida (BIOS El Torito + EFI) a partir de
# um dir que contenha boot/grub/grub.cfg — que é exatamente o layout acima. Ele
# depende de `xorriso` e `mtools` (para a partição EFI); se faltarem, ele falha
# com mensagem clara. NÃO redirecionamos o erro para /dev/null: uma ISO que não
# gera precisa gritar o porquê, não sair silenciosa.
#
# (O antigo fallback xorriso apontava para isolinux/*.bin e boot/grub/efi.img,
# arquivos que este build nunca cria — era um caminho morto e enganoso.)
if ! command -v grub-mkrescue >/dev/null 2>&1; then
    echo ">> ERRO: grub-mkrescue ausente. Instale: sudo apt install grub-common grub-pc-bin grub-efi-amd64-bin xorriso mtools" >&2
    exit 1
fi

sudo grub-mkrescue -o "$ISO_OUTPUT" "$ISO_DIR" \
    -- -volid "ALINIX_${VERSION//./_}"

if [ -f "$ISO_OUTPUT" ]; then
    echo ">> ISO gerada: $ISO_OUTPUT"
    ls -lh "$ISO_OUTPUT"
else
    echo ">> ERRO: ISO não foi gerada. Verifique a saída do grub-mkrescue acima." >&2
    exit 1
fi
