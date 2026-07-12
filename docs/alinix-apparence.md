# alinix-apparence

**Alinix Appearance** é o utilitário centralizado de configuração visual do Alinix Desktop, inspirado no Zorin Appearance. Ele fornece uma interface amigável e elegante para ajustar temas, comportamento de janelas, layout da área de trabalho e efeitos visuais sem a necessidade de ferramentas complexas adicionais.

## Informações Gerais
- **Nome do Pacote:** `alinix-apparence`
- **Versão:** `1.0.1`
- **Seção:** `gnome`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `python3-cairo`, `gir1.2-gtk-3.0`, `gir1.2-json-1.0`

## Páginas de Configuração
A interface utiliza uma barra lateral organizada nas seguintes seções:

### 1. Tema
Gerencia a aparência global dos elementos visuais do sistema:
- **Modo Claro/Escuro:** Alternância de esquema de cores rápida.
- **Tema GTK:** Seleção de temas de janela instalados (ex: *Alinix*, *Adwaita*, *Orchis*).
- **Ícones:** Seleção de pacotes de ícones (ex: *Papirus*, *Tela*, *WhiteSur*).
- **Cursor:** Seleção do cursor do mouse (ex: *Bibata*, *Adwaita*).
- **Shell Theme:** Altera o tema do GNOME Shell (requer extensão User Themes habilitada).

### 2. Janelas
Controla a ergonomia e animação das janelas:
- **Botões da Barra de Título:** Layout e posicionamento dos botões de controle (esquerda/macOS ou direita/Windows).
- **Barra de Título:** Mostrar ou ocultar em aplicativos suportados.
- **Animações:** Ativar/desativar animações padrões do GNOME.

### 3. Área de Trabalho (Desktop)
Personaliza o layout e a dock:
- **Dock:** Posição (Esquerda, Inferior, Direita), ocultação inteligente e tamanho dos ícones.
- **Painel:** Ajuste de transparência, altura e comportamento do painel superior.
- **Bateria:** Escolha do estilo do indicador de bateria (Apenas ícone, Apenas porcentagem, Porcentagem ao lado/dentro do ícone).
- **Spotlight no Painel:** Mostrar ou ocultar lupa de busca na barra superior.
- **Layout do Painel:** Organização dos elementos do painel nas posições esquerda, centro e direita.

### 4. Efeitos
Gerencia as extensões de efeitos gráficos:
- **Modo Gelatina (Wobbly Windows):** Efeito de janelas elásticas.
- **Efeito Lâmpada (Genie Lamp):** Animação de minimização curvada (efeito lâmpada mágica).
- **Blur e Transparências:** Ativação de desfoque nos painéis e menus do sistema.

## Extensões do GNOME Shell Gerenciadas
O Alinix Appearance manipula diretamente os esquemas de GSettings das seguintes extensões pré-instaladas no sistema:
1. **Genie Lamp** (`genio-lamp@alinix.com`) - `org.gnome.shell.extensions.genio-lamp`
2. **Wobbly Windows** (`wobbly-windows@alinix`) - `org.gnome.shell.extensions.wobbly-windows`
3. **Dash to Dock** (`dash-to-dock@alinix`) - `org.gnome.shell.extensions.dash-to-dock`
4. **Desktop Icons** (`desktop-icons@alinix`) - `org.gnome.shell.extensions.desktop-icons-alinix`
5. **Global Menu** (`menu-global@alinix.osx`) - `org.gnome.shell.extensions.menu-global`
6. **Global Menu GTK4** (`menu-global-gtk4@alinix.osx`) - Extensão complementar para ponte GTK4.
7. **Notification** (`notification@alinix`) - `org.gnome.shell.extensions.notification`
8. **Alinix System Panel** (`panel@alinix`) - `org.gnome.shell.extensions.alinix-system`
9. **Spotlight** (`spotlight@alinix`) - `org.gnome.shell.extensions.spotlight`
10. **Tiling Assistant** (`tiling-assistant@alinix`) - `org.gnome.shell.extensions.tiling-assistant`
11. **Window Switcher** (`window-switcher@alinix`) - `org.gnome.shell.extensions.window-switcher`
12. **Window Top Theme** (`window-top-theme@alinix.com`) - `org.gnome.shell.extensions.window-top-theme`
13. **GTK Theme Force** (`gtk-theme-force@alinix.com`) - Forçador de temas GTK consistentes.
