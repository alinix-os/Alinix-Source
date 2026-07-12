# alinix-jandroid

**JAndroid** é a solução de integração para o subsistema Android nativo no Alinix OS, baseado no Waydroid. Ele permite que o usuário execute aplicativos Android com desempenho quase nativo e janelas integradas ao GNOME.

## Informações Gerais
- **Nome do Pacote:** `alinix-jandroid`
- **Versão:** `1.0.1`
- **Seção:** `misc`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `gir1.2-gtk-4.0`, `gir1.2-adw-1`, `gir1.2-notify-0.7`, `waydroid`, `lxc`, `iptables`

## Funcionalidades
- Facilita a inicialização, parada e gerenciamento do container de execução do Waydroid (`lxc`).
- Oferece uma interface gráfica (construída com GTK 4 e Libadwaita) para gerenciar o subsistema Android.
- Integra notificações do subsistema Android com o gerenciador de notificações do GNOME Shell.
- Facilita o mapeamento e redirecionamento de rede (`iptables`) necessário para a conectividade da máquina Android.
- **Autor/Desenvolvedor Original:** Jefferson (Mantenedor do Alinix OS).
