#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

# Lista única de pontos de montagem do chroot: "subdir|opções de mount".
# O umount.sh percorre a MESMA lista na ordem inversa, então os dois nunca
# ficam dessincronizados.
CHROOT_MOUNTS=(
    "dev|--bind /dev"
    "dev/pts|--bind /dev/pts"
    "proc|-t proc proc"
    "sys|-t sysfs sysfs"
    "run|-t tmpfs tmpfs"
)

# Verdadeiro se $1 já é um ponto de montagem (checa mountpoint e /proc/mounts,
# pois bind-mounts empilhados nem sempre aparecem no mountpoint -q).
is_mounted() {
    mountpoint -q "$1" 2>/dev/null || grep -q " $1 " /proc/mounts 2>/dev/null
}

# Monta cada item só se estiver desmontado.
do_mount() {
    for entry in "${CHROOT_MOUNTS[@]}"; do
        local target="$CHROOT/${entry%%|*}"
        local opts="${entry#*|}"
        if is_mounted "$target"; then
            continue
        fi
        sudo mkdir -p "$target"
        # shellcheck disable=SC2086
        sudo mount $opts "$target"
    done

    # DNS resolution inside chroot
    sudo cp /etc/resolv.conf "$CHROOT/etc/resolv.conf"
}

# Quando carregado via `source` com NO_MOUNT=1 (ex.: pelo umount.sh) apenas
# exporta a lista e as funções acima, sem montar nada.
if [ "${NO_MOUNT:-0}" != "1" ]; then
    do_mount
fi
