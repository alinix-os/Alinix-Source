#!/bin/bash
set -euo pipefail
. "$(dirname "$0")/../vars.sh"

echo "================================================"
echo " Stage 30: Aplicar branding e configurações"
echo "================================================"

# Garante que /proc, /dev, /sys estão montados para os comandos chroot abaixo.
bash "$SCRIPTS_DIR/mount.sh"

echo ">> Atualizando cache de schemas GLib..."
sudo chroot "$CHROOT" glib-compile-schemas /usr/share/glib-2.0/schemas/ 2>/dev/null || true

echo ">> Atualizando cache de fontes..."
sudo chroot "$CHROOT" fc-cache -f 2>/dev/null || true

echo ">> Configurando temas e interface padrão (dconf)..."
# Runs antigos gravavam a config no ARQUIVO db/local (errado — é o binário
# compilado). Se ele ficou pra trás como arquivo, mkdir -p db/local.d ainda
# funciona, mas o `dconf update` recompila local a partir de local.d, então
# removemos o local obsoleto para o banco ser regenerado limpo.
sudo rm -f "$CHROOT/etc/dconf/db/local"
sudo mkdir -p "$CHROOT/etc/dconf/db/local.d"
sudo mkdir -p "$CHROOT/etc/dconf/profile"

sudo tee "$CHROOT/etc/dconf/db/local.d/00-alinix" > /dev/null << 'DCONF'
[org/gnome/desktop/interface]
gtk-theme='Alinix-Dark'
icon-theme='Papirus-Dark'
cursor-theme='Bibata-Modern-Ice'
font-name='Inter 11'
document-font-name='Inter 11'
monospace-font-name='JetBrains Mono 11'
show-battery-percentage=true
clock-show-weekday=true

[org/gnome/desktop/wm/preferences]
theme='Alinix-Dark'
titlebar-font='Inter 11'

[org/gnome/shell]
# UUIDs DEVEM casar exatamente com os diretórios em
# /usr/share/gnome-shell/extensions/ — o GNOME ignora silenciosamente qualquer
# extensão listada que não esteja instalada. Esta lista é a das 10 realmente
# entregues pelos pacotes alinix (conferida contra o chroot).
enabled-extensions=['dash-to-dock@alinix', 'desktop-icons@alinix.com', 'menu-global@alinix.osx', 'more-custom-alinix@alinix', 'notification@alinix', 'panel@alinix', 'spotlight@alinix', 'tiling-assistant@alinix', 'windows-effect@alinix', 'window-switcher@alinix']

[org/gnome/desktop/background]
picture-uri='file:///usr/share/backgrounds/alinix/Alinix.png'
picture-uri-dark='file:///usr/share/backgrounds/alinix/Alinix.png'

[org/gnome/desktop/screensaver]
picture-uri='file:///usr/share/backgrounds/alinix/Alinix.png'

[org/gnome/shell/extensions/dash-to-dock]
dock-position='BOTTOM'
dash-max-icon-size=48
intellihide=false

[org/gnome/desktop/peripherals/touchpad]
tap-to-click=true
two-finger-scrolling-enabled=true

[org/gnome/mutter]
center-new-windows=true
edge-tiling=true
dynamic-workspaces=true
workspaces-only-on-primary=true
DCONF

sudo tee "$CHROOT/etc/dconf/profile/user" > /dev/null << 'PROFILE'
user-db:user
system-db:local
PROFILE

# ------------------------------------------------------------
# Perfil dconf dedicado do greeter GDM (LEGADO — mantido inofensivo).
# ------------------------------------------------------------
# Histórico: com GDM, o profile `user` (com system-db:local) carregava as 13
# extensões custom até no gnome-shell do greeter (uid gdm), batendo num
# g_assert/abort em loop -> boot travado. A defesa era este profile `gdm` sem
# o db `local`.
#
# Agora usamos SDDM, cujo greeter é Qt (NÃO roda gnome-shell), então esse loop
# não existe mais. Mantemos o arquivo porque é inofensivo se o gdm3 ainda
# estiver presente como dependência; não é mais a linha de defesa principal.
sudo tee "$CHROOT/etc/dconf/profile/gdm" > /dev/null << 'GDMPROFILE'
user-db:user
system-db:gdm
file-db:/usr/share/gdm/greeter-dconf-defaults
GDMPROFILE

echo ">> Atualizando banco dconf..."
# SEM `2>/dev/null || true`: se o dconf update falhar, o binário
# /etc/dconf/db/local NÃO é gerado e NADA (tema, extensões, wallpaper) é
# herdado pelo usuário — foi exatamente o bug do "desktop sem tema/extensões".
# Preferimos abortar o build a entregar uma imagem "pelada".
if ! sudo chroot "$CHROOT" dconf update; then
    echo "   ERRO: dconf update falhou — o db 'local' não foi compilado." >&2
    exit 1
fi

# Verifica que o binário compilado realmente existe (o update pode "passar" sem
# gerar o db se o profile/keyfile estiver mal formado).
if [ ! -f "$CHROOT/etc/dconf/db/local" ]; then
    echo "   ERRO: /etc/dconf/db/local não foi gerado pelo dconf update." >&2
    echo "   Verifique a sintaxe de /etc/dconf/db/local.d/00-alinix." >&2
    exit 1
fi
echo "   OK: db 'local' compilado ($(sudo stat -c%s "$CHROOT/etc/dconf/db/local") bytes)."

echo ">> Removendo o override gschema de instalação temporária..."
sudo rm -f "$CHROOT/usr/share/glib-2.0/schemas/90_alinix-defaults.gschema.override" 2>/dev/null || true

# ============================================================
# Detecção de Máquinas Virtuais
# ============================================================
echo ">> Criando script de detecção de VM para o primeiro boot..."

sudo mkdir -p "$CHROOT/usr/lib/alinix"
sudo tee "$CHROOT/usr/lib/alinix/detect-vm.sh" > /dev/null << 'DETECT'
#!/bin/bash
# Detecta ambiente virtualizado e configura compatibilidade
set -e

# QEMU/KVM/Boxes
if systemd-detect-virt -q qemu 2>/dev/null; then
    systemctl enable spice-vdagent qemu-guest-agent 2>/dev/null || true
    systemctl start spice-vdagent qemu-guest-agent 2>/dev/null || true
fi

# VMware
if systemd-detect-virt -q vmware 2>/dev/null; then
    systemctl enable open-vm-tools open-vm-tools-desktop 2>/dev/null || true
    systemctl start open-vm-tools open-vm-tools-desktop 2>/dev/null || true
fi

# VirtualBox — detecta por systemd-detect-virt
if systemd-detect-virt -q oracle 2>/dev/null || lsmod 2>/dev/null | grep -q vboxguest; then
    systemctl enable virtualbox-guest-utils 2>/dev/null || true
    systemctl start virtualbox-guest-utils 2>/dev/null || true
fi

# As vars de GL-por-software já vêm GRAVADAS estaticamente na imagem (ver
# stage 30). Aqui só as REMOVEMOS se estivermos em HARDWARE REAL — onde forçar
# software render seria lento e desnecessário. Em VM não fazemos nada: o arquivo
# já está no lugar desde o primeiro boot, sem corrida de timing.
if ! systemd-detect-virt -q 2>/dev/null; then
    rm -f /etc/environment.d/50-alinix-vm-gfx.conf
fi

# Hyper-V
if systemd-detect-virt -q microsoft 2>/dev/null; then
    systemctl enable hv-kvp-daemon 2>/dev/null || true
    systemctl start hv-kvp-daemon 2>/dev/null || true
fi
DETECT
sudo chmod 755 "$CHROOT/usr/lib/alinix/detect-vm.sh"

# Criar systemd service para detect-vm no primeiro boot
sudo mkdir -p "$CHROOT/etc/systemd/system"
sudo tee "$CHROOT/etc/systemd/system/alinix-detect-vm.service" > /dev/null << 'SERVICE'
[Unit]
Description=Alinix VM Detection
ConditionVirtualization=yes
After=network.target

[Service]
Type=oneshot
ExecStart=/usr/lib/alinix/detect-vm.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
SERVICE

sudo chroot "$CHROOT" systemctl enable alinix-detect-vm.service 2>/dev/null || true

# ============================================================
# Compatibilidade gráfica em VMs (evita travar no splash)
# ============================================================
# Sintoma: em hypervisors onde o KMS falha (ex.: "vmwgfx ... unsupported
# hypervisor"), o greeter tenta Wayland, não consegue superfície gráfica e o
# boot trava numa tela preta ANTES do login. Duas defesas:
echo ">> Aplicando compatibilidade gráfica para VMs..."

# 1) SDDM em Xorg (mais tolerante a driver de VM que o Wayland). No Debian o
#    SDDM já usa o greeter Xorg por padrão; fixamos DisplayServer=x11
#    explicitamente para não cair no backend Wayland em nenhum cenário.
#
#    [X11] UserAuthFile: CRÍTICO. Sem isto, observamos apps GUI falharem com
#    "Authorization required, but no authorization protocol specified" /
#    "Failed to open display" e NENHUMA janela abrir — porque a sessão do
#    usuário não recebia o cookie de autorização do X (~/.Xauthority nem
#    existia). Definir UserAuthFile faz o SDDM gravar o Xauthority no HOME do
#    usuário, onde os apps o encontram via $XAUTHORITY/$HOME.
sudo mkdir -p "$CHROOT/etc/sddm.conf.d"
sudo tee "$CHROOT/etc/sddm.conf.d/10-alinix-x11.conf" > /dev/null << 'SDDMX11'
[General]
DisplayServer=x11

[X11]
UserAuthFile=.Xauthority
SDDMX11

# Remove o xorg.conf.d antigo que forçava um MODO/driver fixo — isso sim quebrava
# a auto-detecção do Xorg. NÃO é o mesmo que forçar GL por software (abaixo).
sudo rm -f "$CHROOT/etc/X11/xorg.conf.d/10-alinix-vm-fallback.conf"

# 2) Forçar renderização GL por SOFTWARE (llvmpipe) quando rodando em VM.
#
# Causa do "trava na tela de serviços / greeter não sobe" no VirtualBox: o
# gnome-shell (greeter E sessão) tenta GL acelerado sobre o VMSVGA/VBoxSVGA;
# a aceleração 3D não é utilizável (sem Guest Additions casando) e o Mutter
# aborta em vez de cair pra software → boot pendura. O Mesa já traz o llvmpipe
# (swrast_dri.so está no chroot); só falta MANDAR o shell usá-lo.
#
# LIBGL_ALWAYS_SOFTWARE=1  -> OpenGL via llvmpipe
# __GLX_VENDOR_LIBRARY_NAME=mesa -> evita GLVND escolher um vendor de HW quebrado
# WLR/GBM não se aplicam (Xorg forçado acima). Aplicado via /etc/environment.d
# (herança de todas as sessões, incl. o greeter) e um drop-in no systemd do
# sddm, porque o greeter não lê /etc/environment.d de forma confiável.
#
# Só faz sentido em VM: num hardware real com GPU isso forçaria software render
# (lento). Envolvido numa checagem em runtime, então o override só "liga" em VM.
# IMPORTANTE: gravamos as vars ESTÁTICAS já no build (não vazias). /etc/
# environment.d é lido no INÍCIO da sessão do usuário; se dependêssemos de um
# serviço em runtime para preenchê-lo (como antes), haveria uma corrida — a
# sessão/os apps liam o arquivo VAZIO antes do serviço escrever, e cada app
# GTK travava ao criar superfície GL sobre o VBoxSVGA ("app abre sem janela").
# Como o alvo primário do Alinix é VM e essas vars são inofensivas ali, elas
# nascem ativas; o alinix-detect-vm.sh as REMOVE só se detectar hardware real.
sudo mkdir -p "$CHROOT/etc/environment.d"
sudo tee "$CHROOT/etc/environment.d/50-alinix-vm-gfx.conf" > /dev/null << 'GLENV'
LIBGL_ALWAYS_SOFTWARE=1
__GLX_VENDOR_LIBRARY_NAME=mesa
GALLIUM_DRIVER=llvmpipe
GLENV

# Drop-in do sddm: exporta as vars de software-GL só se systemd-detect-virt achar VM.
sudo mkdir -p "$CHROOT/etc/systemd/system/sddm.service.d"
sudo tee "$CHROOT/etc/systemd/system/sddm.service.d/10-alinix-vm-softgl.conf" > /dev/null << 'SDDMDROP'
[Service]
# Em VM, força o greeter a usar GL por software (llvmpipe).
# Fora de VM a condição não bate e nada é exportado.
ExecStartPre=/usr/lib/alinix/vm-softgl-env.sh
EnvironmentFile=-/run/alinix-vm-gfx.env
SDDMDROP

# Gera /run/alinix-vm-gfx.env com as vars de software-GL, mas SÓ em VM.
sudo tee "$CHROOT/usr/lib/alinix/vm-softgl-env.sh" > /dev/null << 'SOFTGL'
#!/bin/bash
# Escreve as variáveis de GL-por-software num EnvironmentFile lido pelo sddm,
# apenas quando rodando virtualizado. Em hardware real, gera arquivo vazio.
set -eu
OUT=/run/alinix-vm-gfx.env
if systemd-detect-virt -q 2>/dev/null; then
    {
        echo "LIBGL_ALWAYS_SOFTWARE=1"
        echo "__GLX_VENDOR_LIBRARY_NAME=mesa"
        echo "GALLIUM_DRIVER=llvmpipe"
    } > "$OUT"
else
    : > "$OUT"
fi
SOFTGL
sudo chmod 755 "$CHROOT/usr/lib/alinix/vm-softgl-env.sh"

# ============================================================
# Flatpak
# ============================================================
echo ">> Configurando suporte a Flatpak..."
sudo chroot "$CHROOT" flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

# ============================================================
# Plymouth
# ============================================================
echo ">> Configurando Plymouth..."
PLYMOUTH_SRC="$ROOT_DIR/assets/plymouth/alinix"
PLYMOUTH_DEST="$CHROOT/usr/share/plymouth/themes/alinix"
if [ -d "$PLYMOUTH_SRC" ]; then
    sudo install -d "$PLYMOUTH_DEST"
    # Copia o tema (ignora scripts de build/instalação e docs).
    for f in alinix.plymouth alinix.script logo.png progress_box.png progress_bar.png; do
        [ -f "$PLYMOUTH_SRC/$f" ] && sudo install -m 0644 "$PLYMOUTH_SRC/$f" "$PLYMOUTH_DEST/"
    done

    # Define como tema padrão SEM `-R`. O `-R` regenera o initramfs falando com
    # o plymouthd EM RUNTIME; como o chroot tem /run bind-montado do host, esse
    # comando acaba atingindo o plymouthd do HOST e derruba a sessão gráfica
    # (aparenta "reiniciar o PC"). Configuramos o tema de forma declarativa em
    # TRÊS camadas — as duas primeiras são o que o Plymouth realmente lê no boot;
    # sem `2>/dev/null` para que qualquer falha apareça no log (o silêncio antes
    # deixava o tema cair no default do Debian/Ubuntu sem ninguém perceber).

    # 1) O symlink default.plymouth (via update-alternatives) — alguns initramfs
    #    hooks leem daqui.
    sudo chroot "$CHROOT" update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth /usr/share/plymouth/themes/alinix/alinix.plymouth 100 || true
    sudo chroot "$CHROOT" update-alternatives --set default.plymouth /usr/share/plymouth/themes/alinix/alinix.plymouth || true

    # 2) /etc/plymouth/plymouthd.conf — é a fonte de verdade que o plymouthd usa
    #    no boot (Theme=). Sem esta linha, o Plymouth ignora o alternatives e usa
    #    o tema compilado no default do distro. ESTA é a correção do "voltou pro
    #    splash do Debian".
    sudo mkdir -p "$CHROOT/etc/plymouth"
    sudo tee "$CHROOT/etc/plymouth/plymouthd.conf" > /dev/null << 'PLYCONF'
[Daemon]
Theme=alinix
PLYCONF

    # 3) Regenera o initramfs para EMBUTIR o tema alinix (o Plymouth roda a
    #    partir do initramfs, então o tema precisa estar lá dentro). Falha aqui
    #    é fatal: sem isto o splash é o default. Não silenciamos a saída.
    if ! sudo chroot "$CHROOT" update-initramfs -u; then
        echo "   ERRO: update-initramfs falhou — o splash Plymouth NÃO terá o tema alinix." >&2
        exit 1
    fi

    # Verificação: confirma que o tema alinix foi realmente embutido no initramfs.
    LATEST_INITRD=$(sudo chroot "$CHROOT" bash -c 'ls -1 /boot/initrd.img-* 2>/dev/null | sort -V | tail -n1')
    if [ -n "$LATEST_INITRD" ] && sudo chroot "$CHROOT" lsinitramfs "$LATEST_INITRD" 2>/dev/null | grep -q 'plymouth/themes/alinix'; then
        echo "   OK: tema alinix embutido no initramfs ($LATEST_INITRD)."
    else
        echo "   AVISO: tema alinix NÃO encontrado no initramfs — splash pode cair no default." >&2
    fi
else
    echo "   AVISO: tema Plymouth não encontrado em $PLYMOUTH_SRC"
fi

# ============================================================
# Firefox na Dock
# ============================================================
echo ">> Fixando Firefox na Dock..."
sudo mkdir -p "$CHROOT/usr/share/glib-2.0/schemas"
sudo tee "$CHROOT/usr/share/glib-2.0/schemas/alinix-dock.gschema.override" > /dev/null << 'DOCK'
[org.gnome.shell]
favorite-apps=['firefox-esr.desktop', 'org.gnome.Nautilus.desktop', 'org.gnome.Ptyxis.desktop']
DOCK
sudo chroot "$CHROOT" glib-compile-schemas /usr/share/glib-2.0/schemas/ 2>/dev/null || true

# ------------------------------------------------------------
# Garantir BOOT GRÁFICO (sddm ativo, graphical.target por padrão)
# ------------------------------------------------------------
# Sintoma observado antes: no boot o display manager retornava
# "Unit ...service is masked" e o sistema caía no console (tty), sem interface.
# Causas possíveis num live/chroot:
#   - o serviço do DM mascarado (symlink em /etc/systemd/system -> /dev/null)
#   - display-manager.service não apontando para o DM correto
#   - default target = multi-user.target (sem camada gráfica)
# Trocamos o GDM pelo SDDM; aqui garantimos que o SDDM é o DM ativo e que o
# boot vai para graphical.target. Também desabilitamos/mascaramos o gdm3 caso
# uma dependência o tenha puxado, para não brigar pelo display-manager.
echo ">> Garantindo boot gráfico via SDDM..."

# 1) Desmascara sddm e o display-manager genérico (idempotente).
sudo chroot "$CHROOT" systemctl unmask sddm.service display-manager.service 2>/dev/null || true

# 2) Se o gdm3 entrou como dependência, remove-o da disputa pelo
#    display-manager.service (senão os dois brigam e nenhum sobe limpo).
sudo chroot "$CHROOT" systemctl disable gdm.service gdm3.service 2>/dev/null || true

# 3) Habilita o sddm — cria o symlink display-manager.service -> sddm.service.
#    `enable` no chroot escreve só symlinks (não fala com o systemd do host).
if ! sudo chroot "$CHROOT" systemctl enable sddm.service; then
    echo "   ERRO: não foi possível habilitar sddm.service (o pacote sddm foi instalado no stage 10?)." >&2
    exit 1
fi

# 4) Fixa o display-manager.service apontando explicitamente para o sddm — no
#    chroot o `enable` nem sempre cria esse symlink (sem debconf interativo).
sudo ln -sf /lib/systemd/system/sddm.service "$CHROOT/etc/systemd/system/display-manager.service"

# 5) Define graphical.target como default (senão o boot para em multi-user).
sudo chroot "$CHROOT" systemctl set-default graphical.target 2>/dev/null || true

# 6) Corrige o autologin do SDDM no live-config para usar a sessão GNOME por padrão (evita pedir senha no live boot).
if [ -f "$CHROOT/usr/lib/live/config/0085-sddm" ]; then
    if ! grep -q "gnome-session" "$CHROOT/usr/lib/live/config/0085-sddm"; then
        echo "   Corrige o autologin do SDDM no live-config para suportar a sessão GNOME..."
        sudo sed -i 's|/usr/bin/startlxqt)|/usr/bin/gnome-session)\n\t\t\t\tLIVE_SESSION="gnome-xorg.desktop"\n\t\t\t\t;;\n\n\t\t\t/usr/bin/startlxqt)|' "$CHROOT/usr/lib/live/config/0085-sddm"
    fi
fi

# ============================================================
# Personalização de Branding do Sistema (OS Release / Issue)
# ============================================================
echo ">> Aplicando branding do Alinix nos arquivos do sistema (/etc/os-release, etc)..."

# 1) /etc/os-release
sudo tee "$CHROOT/etc/os-release" > /dev/null << 'OSREL'
PRETTY_NAME="Alinix OS 1.0"
NAME="Alinix"
VERSION_ID="1.0"
VERSION="1.0 (Stable)"
VERSION_CODENAME=alinix
ID=alinix
ID_LIKE=debian
HOME_URL="https://alinix.io/"
SUPPORT_URL="https://alinix.io/support"
BUG_REPORT_URL="https://alinix.io/bugs"
OSREL

# 2) /etc/issue e /etc/issue.net
sudo tee "$CHROOT/etc/issue" > /dev/null << 'ISSUE'
Alinix OS 1.0 \n \l

ISSUE

sudo tee "$CHROOT/etc/issue.net" > /dev/null << 'ISSUENET'
Alinix OS 1.0
ISSUENET

# 3) /etc/lsb-release
sudo tee "$CHROOT/etc/lsb-release" > /dev/null << 'LSB'
DISTRIB_ID=Alinix
DISTRIB_RELEASE=1.0
DISTRIB_CODENAME=alinix
DISTRIB_DESCRIPTION="Alinix OS 1.0"
LSB

# 4) /etc/debian_version
echo "alinix/1.0" | sudo tee "$CHROOT/etc/debian_version" > /dev/null

echo ">> Stage 30 concluído"
