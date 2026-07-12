# alinix-fildem

**Alinix Fildem** é o utilitário responsável por fornecer um Menu Global unificado (Global Menu HUD) na barra superior do GNOME Shell, similar ao macOS. Ele integra as barras de menu dos aplicativos em execução diretamente no painel do sistema para economizar espaço em tela e oferecer uma interface limpa.

## Informações Gerais
- **Nome do Pacote:** `alinix-fildem`
- **Versão:** `1.0.1`
- **Seção:** `gnome`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `gir1.2-gtk-3.0`, `gir1.2-keybinder-3.0`, `gir1.2-bamf-3`, `rofi`, `python3-dbus`

## Funcionamento e Créditos
- O Fildem atua capturando os menus de aplicativos via D-Bus (`com.canonical.AppMenu.Registrar`) e os renderiza no painel superior do GNOME Shell.
- **Autor Original:** gonzaarcr (https://github.com/gonzaarcr/Fildem)
- **Mantenedor do Fork:** Jefferson / jefferson-it (https://github.com/jefferson-it/Fildem)
