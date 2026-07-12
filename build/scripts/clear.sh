#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo ">> Removendo chroot $CHROOT..."

# ----------------------------------------------------------------------------
# GUARDA DE SEGURANÇA
# ----------------------------------------------------------------------------
# $CHROOT precisa estar definido, não-vazio e não pode ser "/" ou raiz de algo
# perigoso. Um $CHROOT mal-expandido + rm -rf destruiria o host.
if [ -z "${CHROOT:-}" ] || [ "$CHROOT" = "/" ]; then
    echo ">> ERRO: \$CHROOT inválido ('$CHROOT'). Abortando." >&2
    exit 1
fi

if [ ! -d "$CHROOT" ]; then
    echo ">> Chroot não existe, nada a remover."
    echo ">> Limpeza concluída"
    exit 0
fi

# ----------------------------------------------------------------------------
# Desmonta TUDO e verifica. Se falhar, aborta — nunca fazemos rm -rf com
# bind-mounts (/dev, /proc, /sys, /run) ainda ativos, pois o rm desceria pelo
# bind e destruiria o /dev REAL do host (foi o que corrompeu /dev/null antes).
# ----------------------------------------------------------------------------
bash "$SCRIPTS_DIR/umount.sh" || {
    echo ">> ERRO: umount.sh falhou. NÃO vou fazer rm -rf com montagens ativas." >&2
    exit 1
}

# Checagem final e independente: nenhuma montagem sob $CHROOT pode existir.
if grep -q " ${CHROOT}/" /proc/mounts || grep -q " ${CHROOT} " /proc/mounts; then
    echo ">> ERRO: ainda há montagens ativas sob $CHROOT:" >&2
    grep " ${CHROOT}" /proc/mounts >&2 || true
    echo ">> Abortando para não destruir o /dev do host. Desmonte manualmente:" >&2
    echo ">>   sudo umount -l ${CHROOT}/dev/pts ${CHROOT}/dev ${CHROOT}/proc ${CHROOT}/sys ${CHROOT}/run" >&2
    exit 1
fi

# Só chega aqui com o chroot 100% desmontado.
# --one-file-system: última linha de defesa. Se por algum motivo restar um
# bind-mount, o rm se RECUSA a atravessá-lo, protegendo o /dev real do host.
sudo rm -rf --one-file-system "$CHROOT"
echo ">> Chroot removido"

echo ">> Limpeza concluída"
