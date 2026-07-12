#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 12: Limpar caches e reduzir tamanho"
echo "================================================"

bash "$SCRIPTS_DIR/mount.sh"

echo ">> Limpando cache APT..."
sudo chroot "$CHROOT" apt-get clean
sudo chroot "$CHROOT" apt-get autoclean
sudo chroot "$CHROOT" apt-get autoremove --purge -y

echo ">> Removendo documentação desnecessária..."
sudo rm -rf "$CHROOT/usr/share/doc" 2>/dev/null || true
sudo rm -rf "$CHROOT/usr/share/man" 2>/dev/null || true
sudo rm -rf "$CHROOT/usr/share/help" 2>/dev/null || true
sudo rm -rf "$CHROOT/usr/share/info" 2>/dev/null || true
sudo rm -rf "$CHROOT/var/cache/apt" 2>/dev/null || true

# NÃO removemos /usr/share/locale inteiro (apagaria pt_BR e quebraria a
# localização). Mantemos apenas en, pt e pt_BR.
if [ -d "$CHROOT/usr/share/locale" ]; then
    sudo find "$CHROOT/usr/share/locale" -mindepth 1 -maxdepth 1 -type d \
        ! -name 'en*' ! -name 'pt*' ! -name 'C*' -exec rm -rf {} + 2>/dev/null || true
fi

# Esvazia o conteúdo de /var/log MAS preserva o diretório e sua estrutura;
# apagar o dir inteiro faz rsyslog/journald/apt falharem ao escrever no boot.
sudo find "$CHROOT/var/log" -mindepth 1 -delete 2>/dev/null || true

# Aspas erradas fariam o glob não expandir dentro do chroot; limpamos o /tmp
# sem depender de expansão de shell do host.
sudo find "$CHROOT/tmp" -mindepth 1 -delete 2>/dev/null || true

echo ">> Stage 12 concluído"
