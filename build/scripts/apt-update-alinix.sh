#!/bin/bash
# ==============================================================================
#  Alinix — Atualiza e valida o índice APT do repositório Alinix no chroot
# ==============================================================================
# Faz apt-get update com retry (GitHub Pages pode demorar a propagar) e garante
# que todos os pacotes em $ALINIX_PKGS estão indexados. Se algum faltar, aborta
# com mensagem clara em vez de deixar o build seguir com cache velho.
#
# Reutilizável: é chamado tanto pelo stage 00 quanto pelo stage 11, para que o
# build funcione automaticamente mesmo quando iniciado a partir do stage 11.
# ==============================================================================
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo ">> Atualizando índices APT (repo Alinix: $ALINIX_REPO)..."
update_ok=0
for attempt in 1 2 3 4 5; do
    if sudo chroot "$CHROOT" apt-get update; then
        update_ok=1
        break
    fi
    echo ">> apt-get update falhou (tentativa $attempt/5), aguardando 10s..."
    sleep 10
done

if [ "$update_ok" -ne 1 ]; then
    echo ">> ERRO: apt-get update falhou após 5 tentativas." >&2
    echo ">> Se o erro for 'certificate verify failed', o chroot está sem" >&2
    echo ">> ca-certificates. Rode o stage 00 (./setup.sh 00) para instalá-lo." >&2
    exit 1
fi

# Confirma que o repo Alinix realmente ficou indexado. Se o índice do
# GitHub Pages estiver desatualizado (pacotes ainda não publicados/propagados),
# o build para AQUI em vez de seguir com cache velho e quebrar na instalação.
echo ">> Verificando indexação do repo Alinix..."
missing=""
for pkg in $ALINIX_PKGS; do
    if ! sudo chroot "$CHROOT" apt-cache show "$pkg" >/dev/null 2>&1; then
        missing="$missing $pkg"
    fi
done

if [ -n "$missing" ]; then
    echo ">> ERRO: pacotes Alinix ausentes no índice APT:$missing" >&2
    echo ">> O repositório $ALINIX_REPO provavelmente não foi publicado/propagado." >&2
    echo ">> Publique o repo (dists/ + pool/) no GitHub Pages e rode novamente." >&2
    exit 1
fi

echo ">> Repo Alinix indexado com sucesso (todos os pacotes disponíveis)."
