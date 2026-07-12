# alinix-desktop

**alinix-desktop** é o metapacote principal que consolida a experiência do ambiente gráfico do Alinix OS. Em vez de modificar o GNOME Shell de forma intrusiva, ele encapsula temas, extensões, configurações via GLib/GSettings e dependências para oferecer uma experiência macOS-like elegante imediatamente após a instalação.

## Informações Gerais
- **Nome do Pacote:** `alinix-desktop`
- **Versão:** `1.0.2`
- **Seção:** `gnome`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `jeffutils (>= 1.0.0)`, `alinix-backgrounds (>= 1.0.0)`, `dconf-gsettings-backend`, `gtk2-engines-pixbuf`, `libgtk-3-0t64 | libgtk-3-0`, `libgtk-4-1 | libgtk-4-0`
- **Recomendações:** `alinix-ali (>= 1.0.0)`, `alinix-apparence (>= 1.0.0)`, `alinix-jexplorer (>= 1.0.0)`, `alinix-notex (>= 1.0.0)`, `alinix-fildem (>= 1.0.0)`, `papirus-icon-theme`, `fonts-inter`, `fonts-jetbrains-mono`

## Recursos Integrados
O metapacote é responsável por agrupar e configurar automaticamente:
- **Temas GTK3/GTK4 e Shell:** Tema *Alinix Dark* padrão (localizado em `./assets/themes/`).
- **Wallpapers Oficiais:** Integração com o pacote `alinix-backgrounds`.
- **Tema de Ícones:** Baseado em *Papirus Icon Theme*.
- **Cursores:** *Bibata-Modern-Ice* por Abdulkaiz.
- **Fontes da Interface:** *Inter* para a interface gráfica e *JetBrains Mono* para o terminal e editores de código.
- **Extensões do GNOME Shell:** Compactação, instalação, ativação e configuração automática das extensões sem intervenção manual do usuário.
- **Esquemas de GSettings (GConf):** Configurações pré-definidas do sistema aplicadas via GLib Schemas.
- **Instalação dos Aplicativos Oficiais:** Puxa os pacotes recomendados (`alinix-ali`, `alinix-apparence`, `alinix-fildem`, `alinix-jexplorer`, `alinix-notex`, `alinix-zip`).
