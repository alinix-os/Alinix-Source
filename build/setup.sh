#!/bin/bash
# ==============================================================================
#  Alinix — Build System Orchestrator
# ==============================================================================
# Executa todos os stages em ordem para construir o sistema base.
# Uso: ./setup.sh [stage_number]
#      ./setup.sh all          (executa todos)
#      ./setup.sh 10           (executa do stage 10 em diante)
#      ./setup.sh --chroot     (entra no chroot interativamente)
#      ./setup.sh --clean      (remove chroot)
# ==============================================================================
set -euo pipefail

. "$(dirname "$0")/vars.sh"

RED='\033[1;31m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'
BLUE='\033[1;34m'; NC='\033[0m'

log_info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
log_ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
log_err()   { echo -e "${RED}[ERR]${NC} $1"; }

STAGES=(
    "00-prepare"
    "10-packages"
    "11-packages-alinix"
    "12-clear-caches"
    "20-user-skell"
    "21-user-shell"
    "30-branding"
)

run_stage() {
    local stage="$1"
    local script="$STAGES_DIR/${stage}.sh"

    if [ ! -f "$script" ]; then
        log_err "Stage $stage não encontrado: $script"
        return 1
    fi

    log_info ">>> Executando stage: $stage"
    # Keep sudo alive during the stage (refresh timestamp in background)
    keep_sudo_alive
    # Run the stage keeping stdout/stderr on the real terminal so sudo can
    # allocate a pty. Prefix each line via process substitution instead of a
    # pipe (a pipe detaches the script from the controlling tty and breaks sudo).
    bash "$script" > >(sed 's/^/  /') 2>&1
    log_ok ">>> Stage $stage concluído"
    echo ""
}

# ==============================================================================
# Parse args
# ==============================================================================
# ------------------------------------------------------------------------------
# Sudo handling
# ------------------------------------------------------------------------------
# Salva o estado do terminal ANTES de qualquer coisa, para restaurá-lo na saída.
# Comandos interativos (sudo chroot .../bin/bash, prompts de senha) podem deixar
# o pty em raw mode; sem isso o terminal fica "bagunçado" ao sair.
TTY_SAVED=""
if [ -t 0 ]; then
    TTY_SAVED="$(stty -g 2>/dev/null || true)"
fi

# Restaura o terminal para um estado são. Chamado no cleanup (toda saída).
restore_tty() {
    [ -t 0 ] || return 0
    if [ -n "$TTY_SAVED" ]; then
        stty "$TTY_SAVED" 2>/dev/null || stty sane 2>/dev/null || true
    else
        stty sane 2>/dev/null || true
    fi
}

# Pede a senha uma vez, no terminal real, antes de qualquer pipe/redirect
# quebrar a alocação de pty. Só é necessário nos modos que realmente usam sudo
# de imediato (build/chroot). Modos como --clean e --make-iso pedem sudo por
# conta própria quando precisam, então não forçamos prompt aqui.
require_sudo() {
    if ! sudo -v; then
        log_err "Não foi possível obter credenciais sudo. Rode: sudo -v && ./setup.sh"
        restore_tty
        exit 1
    fi
}

# Keep the sudo timestamp fresh so long stages never re-prompt.
SUDO_KEEPALIVE_PID=""
keep_sudo_alive() {
    [ -n "$SUDO_KEEPALIVE_PID" ] && return 0
    ( while true; do sudo -n -v 2>/dev/null || exit; sleep 50; done ) &
    SUDO_KEEPALIVE_PID=$!
}
cleanup() {
    [ -n "$SUDO_KEEPALIVE_PID" ] && kill "$SUDO_KEEPALIVE_PID" 2>/dev/null || true
    # Desmonta o chroot ao sair (sucesso, erro ou Ctrl-C) para não deixar
    # montagens presas. Não desmonta no modo --chroot interativo.
    if [ "${SKIP_UMOUNT:-0}" != "1" ] && [ -f "$SCRIPTS_DIR/umount.sh" ]; then
        bash "$SCRIPTS_DIR/umount.sh" 2>/dev/null || true
    fi
    # Sempre restaura o terminal por último, mesmo que o umount acima falhe.
    restore_tty
}
trap cleanup EXIT

case "${1:-all}" in
    --chroot|-c)
        log_info "Entrando no chroot..."
        require_sudo
        keep_sudo_alive
        bash "$SCRIPTS_DIR/mount.sh"
        # O shell interativo dentro do chroot deixa o pty em raw mode ao sair;
        # restauramos imediatamente antes de seguir com o umount/logs.
        sudo chroot "$CHROOT" /bin/bash || true
        restore_tty
        # Desmonta ao sair do shell interativo.
        bash "$SCRIPTS_DIR/umount.sh"
        SKIP_UMOUNT=1
        exit 0
        ;;
    --clean)
        require_sudo
        log_info "Limpando chroot..."
        bash "$SCRIPTS_DIR/clear.sh"
        exit 0
        ;;
    --make-iso)
        require_sudo
        log_info "Gerando ISO..."
        bash "$SCRIPTS_DIR/make-iso.sh"
        exit 0
        ;;
    all)
        require_sudo
        log_info "Executando todos os stages..."
        for stage in "${STAGES[@]}"; do
            run_stage "$stage"
        done
        log_ok "Build completo!"
        ;;
    [0-9]*)
        require_sudo
        # Executar a partir de um stage específico
        start_stage="${1%.sh}"
        started=0
        for stage in "${STAGES[@]}"; do
            if [[ "$stage" == "$start_stage"* ]] || [ "$started" -eq 1 ]; then
                started=1
                run_stage "$stage"
            fi
        done
        ;;
    *)
        log_err "Uso: $0 [all|N|--chroot|--clean|--make-iso]"
        exit 1
        ;;
esac
