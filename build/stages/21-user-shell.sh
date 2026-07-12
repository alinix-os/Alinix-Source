#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 21: Configurar JSH como shell padrão"
echo "================================================"

# O pacote jeffutils instala o binário em /opt/jeffutils/jsh (NÃO em /usr/bin,
# nem /opt/jutils/bin). Como esse dir não está no PATH padrão do sistema,
# criamos um symlink em /usr/bin/jsh: assim `command -v jsh` funciona em
# qualquer sessão e /etc/passwd pode apontar para um caminho estável.
JSH_REAL="/opt/jeffutils/jsh"
JSH_LINK="/usr/bin/jsh"
if [ -x "$CHROOT$JSH_REAL" ]; then
    echo ">> Criando symlink $JSH_LINK -> $JSH_REAL..."
    sudo ln -sf "$JSH_REAL" "$CHROOT$JSH_LINK"

    echo ">> Registrando JSH como shell válido..."
    if ! grep -q "^${JSH_LINK}$" "$CHROOT/etc/shells" 2>/dev/null; then
        echo "$JSH_LINK" | sudo tee -a "$CHROOT/etc/shells" > /dev/null
    fi

    echo ">> Definindo JSH como shell padrão para novos usuários..."
    # useradd (novos usuários criados manualmente) e adduser (Debian) leem SHELL
    # de arquivos diferentes; setamos os dois para o JSH ser o login shell real.
    sudo sed -i 's|^SHELL=.*|SHELL=/usr/bin/jsh|' "$CHROOT/etc/default/useradd" 2>/dev/null || true
    if [ -f "$CHROOT/etc/adduser.conf" ]; then
        sudo sed -i 's|^DSHELL=.*|DSHELL=/usr/bin/jsh|' "$CHROOT/etc/adduser.conf" 2>/dev/null || true
    fi

    echo ">> Definindo JSH como login shell de TODOS os usuários existentes..."
    # Muda o campo shell (7º) no /etc/passwd para todo usuário que hoje usa um
    # shell "real" (bash/sh) — inclui root. Não mexemos em contas de sistema com
    # nologin/false (daemons), que devem continuar sem shell interativo.
    # `chsh` dentro do chroot altera o passwd do TARGET, não o do host.
    while IFS=: read -r username _ _ _ _ _ usershell; do
        case "$usershell" in
            */bash|*/sh)
                sudo chroot "$CHROOT" chsh -s /usr/bin/jsh "$username" 2>/dev/null || true
                ;;
        esac
    done < "$CHROOT/etc/passwd"

    echo ">> Garantindo JSH como shell do usuário criado pelo live-boot..."
    # No live/instalação, user-setup cria a conta em RUNTIME e ignora o
    # useradd defaults acima. Um drop-in de user-setup força o shell do usuário
    # live para o JSH assim que a conta é criada no primeiro boot.
    sudo mkdir -p "$CHROOT/etc/live/config.conf.d"
    sudo tee "$CHROOT/etc/live/config.conf.d/user-jsh.conf" > /dev/null << 'LIVE'
# Alinix: shell padrão do usuário criado pelo live-config
LIVE_USER_DEFAULT_GROUPS=""
LIVE_USER_SHELL="/usr/bin/jsh"
LIVE

    echo ">> Criando .bashrc skel com fallback para JSH..."
    sudo tee "$CHROOT/etc/skel/.bashrc" > /dev/null << 'EOF'
# Só troca para o JSH em shells INTERATIVOS. Sem esta checagem, sessões não
# interativas (scp, rsync, `ssh host comando`, hooks de scripts) dispariam o
# `exec jsh` e quebrariam — além do risco de loop de login no GDM.
case $- in
    *i*) ;;
    *) return ;;
esac

# Se JSH estiver disponível, use-o (evita re-exec recursivo com JSH_LOADED).
if [ -z "$JSH_LOADED" ] && command -v jsh >/dev/null 2>&1; then
    export JSH_LOADED=1
    exec jsh
fi
EOF

    echo ">> Cobrindo shells de LOGIN (que leem .profile, não .bashrc)..."
    # Login shells (console tty, `su -`, SSH login) leem ~/.profile, não
    # ~/.bashrc. Sem isto, um login no tty1 ficaria no bash mesmo com o skel
    # acima. Mesma guarda anti-recursão e só em shells interativos.
    sudo tee "$CHROOT/etc/skel/.profile" > /dev/null << 'EOF'
# ~/.profile — carregado por shells de LOGIN.
case $- in
    *i*) ;;
    *) return 2>/dev/null || exit 0 ;;
esac

if [ -z "$JSH_LOADED" ] && command -v jsh >/dev/null 2>&1; then
    export JSH_LOADED=1
    exec jsh
fi
EOF

    echo ">> Criando shell de EMERGÊNCIA para o root (recuperação)..."
    # O root agora tem /usr/bin/jsh como login shell. Se o jsh crashar/sumir, o
    # sistema fica sem shell de recuperação. `init=/bin/bash` no GRUB e o
    # `sushell` do rescue.target usam /bin/sh diretamente (não o login shell do
    # passwd), então o bash continua acessível para recuperação — mas garantimos
    # que /bin/bash existe e é executável como rede de segurança explícita.
    if [ ! -x "$CHROOT/bin/bash" ]; then
        echo "   AVISO: /bin/bash ausente no chroot — recuperação via init=/bin/bash indisponível!"
    fi

    echo ">> Configurando prompt padrão do JSH..."
    sudo tee "$CHROOT/etc/skel/.jshrc" > /dev/null << 'EOF'
# JSH - Configuração padrão Alinix
PROMPT_ICON=""
PROMPT_STYLE="modern"
AUTO_COMPLETE=1
SYNTAX_HIGHLIGHT=1
AUTOSUGGESTIONS=1
GIT_INTEGRATION=1
SMART_ALIASES=1
EOF

    echo ">> JSH configurado como shell padrão"
else
    echo ">> JSH não encontrado em $CHROOT$JSH_REAL, pulando (jeffutils foi instalado no stage 11?)"
fi

echo ">> Stage 21 concluído"
