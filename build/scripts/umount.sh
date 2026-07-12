#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

# Reaproveita a lista CHROOT_MOUNTS e a função is_mounted definidas no mount.sh,
# para os dois scripts nunca ficarem dessincronizados. O NO_MOUNT evita que
# o source dispare as montagens ao apenas carregar as definições.
NO_MOUNT=1 . "$SCRIPTS_DIR/mount.sh" || true

# Desmonta $1 à força. Tenta, em ordem de agressividade crescente:
#   1. umount -R      (recursivo: derruba binds empilhados sob o ponto)
#   2. umount -R -f   (force: mata montagens de rede/travadas)
#   3. umount -R -l   (lazy: destaca já e limpa quando o último uso soltar)
# Antes das tentativas, mata processos com CWD/arquivos abertos dentro do alvo
# (via fuser -k) — é o que trava o umount "device is busy". Repete até soltar.
umount_if_mounted() {
    local target="$1"
    local tries=0
    while is_mounted "$target"; do
        # Derruba quem estiver segurando o ponto de montagem (best-effort).
        sudo fuser -k -M -m "$target" 2>/dev/null || true
        sudo umount -R "$target" 2>/dev/null \
            || sudo umount -R -f "$target" 2>/dev/null \
            || sudo umount -R -l "$target" 2>/dev/null \
            || sudo umount -l "$target" 2>/dev/null \
            || break
        tries=$((tries + 1))
        [ "$tries" -ge 10 ] && break
    done
    return 0
}

# Percorre a lista fixa na ordem inversa da montagem.
for (( i=${#CHROOT_MOUNTS[@]}-1; i>=0; i-- )); do
    entry="${CHROOT_MOUNTS[$i]}"
    umount_if_mounted "$CHROOT/${entry%%|*}"
done

# Além da lista fixa, desmonta QUALQUER montagem sob $CHROOT que tenha
# aparecido fora dela (ex.: dev/shm, binds empilhados, montagens que o apt/
# systemd criou dentro do chroot). Sem isto, uma montagem "extra" trava o
# clear.sh e o `make clean` falha repetidamente. Ordena do path mais profundo
# para o mais raso para nunca desmontar um pai antes do filho.
# Casa o chroot EXATO ou qualquer path abaixo dele ("$CHROOT" ou "$CHROOT/..."),
# nunca um irmão como "${CHROOT}-old" ou "${CHROOT}2". O campo 2 de /proc/mounts
# é o mountpoint; comparamos contra ele diretamente em vez de um grep frouxo.
under_chroot() {
    awk -v c="$CHROOT" '
        $2 == c || index($2, c "/") == 1 { print $2 }
    ' /proc/mounts
}

for _pass in 1 2 3; do
    # Ordena do path mais profundo para o mais raso (filho antes do pai).
    extra=$(under_chroot | awk '{ print length, $0 }' | sort -rn | cut -d' ' -f2-)
    [ -z "$extra" ] && break
    while IFS= read -r m; do
        [ -z "$m" ] && continue
        sudo umount "$m" || sudo umount -l "$m" || true
    done <<< "$extra"
done

# Verificação final e independente da lista: NENHUMA montagem pode restar sob
# $CHROOT. Se sobrou, retorna erro para que clear.sh NÃO faça rm -rf sobre um
# bind ativo (o que destruiria o /dev real do host).
remaining=$(under_chroot)
if [ -n "$remaining" ]; then
    echo ">> ERRO: não foi possível desmontar:" >&2
    echo "$remaining" | sed 's/^/   /' >&2
    exit 1
fi

exit 0
