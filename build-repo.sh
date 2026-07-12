#!/usr/bin/env bash
# ==============================================================================
#  Alinix — Setup Debian Repository with reprepro
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$ROOT_DIR/repo"

mkdir -p "$REPO_DIR/db" "$REPO_DIR/dists/alinix/main/binary-amd64" \
         "$REPO_DIR/dists/alinix/main/source" \
         "$REPO_DIR/pool/main/a"

# ==============================================================================
# Configuração reprepro
# ==============================================================================
cat > "$REPO_DIR/conf/distributions" << 'DIST'
Origin: Alinix
Label: Alinix
Suite: stable
Codename: alinix
Version: 1.0
Architectures: amd64 source
Components: main
Description: Repositório oficial do Alinix OS
DIST

cat > "$REPO_DIR/conf/options" << 'OPT'
basedir /home/jefferson/Desktop/projects/Alinix/repo
OPT

# ==============================================================================
# Função para copiar .deb para pool
# ==============================================================================
log_info() { echo -e "\033[1;34m[INFO]\033[0m $1"; }
log_ok()   { echo -e "\033[1;32m[OK]\033[0m $1"; }

POOL="$REPO_DIR/pool/main/a"

# ==============================================================================
# Limpar DB antigo se houver
# ==============================================================================
rm -rf "$REPO_DIR"/db/

# ==============================================================================
# Incluir todos os .deb no repositório via reprepro
# ==============================================================================
log_info "Incluindo pacotes no repositório com reprepro..."

cd "$REPO_DIR"
# Os .deb podem estar diretamente em pool/main/a/ ou em subpastas por pacote
# (pool/main/a/<pkg>/<pkg>_ver_arch.deb). Um glob simples "$POOL"/*.deb ignora
# os que estão em subpastas — foi por isso que só alinix-desktop ficou indexado.
# Usamos find para incluir TODOS os .deb, recursivamente.
found_any=0
while IFS= read -r -d '' deb; do
    found_any=1
    name=$(basename "$deb")
    log_info "  Incluindo: $name"
    reprepro --ignore=undefinedtarget includedeb alinix "$deb" 2>&1
done < <(find "$REPO_DIR/pool" -type f -name '*.deb' -print0 | sort -z)

if [ "$found_any" -eq 0 ]; then
    echo "[ERRO] Nenhum .deb encontrado em $REPO_DIR/pool" >&2
    exit 1
fi

log_ok "Repositório configurado em: $REPO_DIR"
log_info "Release file: $REPO_DIR/dists/alinix/Release"
