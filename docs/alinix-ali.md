# alinix-ali

**Alí** é o lançador flutuante oficial do Alinix, fortemente inspirado no Spotlight do macOS e no uLauncher. Ele oferece uma busca integrada de aplicativos, arquivos, cálculos matemáticos e muito mais, servindo como a central de busca rápida do sistema.

## Informações Gerais
- **Nome do Pacote:** `alinix-ali`
- **Versão:** `1.0.1`
- **Seção:** `utils`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `python3-gi-cairo`, `gir1.2-gtk-4.0`, `gir1.2-adw-1`, `gir1.2-gtklayershell-0.1`

## Tecnologias e Arquitetura
- **Linguagem:** Python 3 + PyGObject (GTK 3/4)
- **Janela:** Flutuante, renderizada via `GTKLayerShell` para integração suave com o Wayland e GNOME Shell.
- **Ciclo de Vida:** Funciona como um daemon em segundo plano (processo persistente). O botão de fechar, a tecla Esc ou a função `Toggle()` apenas ocultam a janela visual, mantendo o processo ativo para responder instantaneamente a chamadas D-Bus.

## Sintaxe e Prefixos de Busca
O Alí aceita tanto detecção automática quanto prefixos explícitos na caixa de busca:

### Prefixos Implementados
- `s:` · `search:` · `pesquisar:` — Realiza buscas na Web utilizando o provedor padrão (ex: `s: linux`).
- `e:` · `emoji:` · `emote:` — Pesquisa emojis por palavras-chave e os copia para a área de transferência (ex: `e: smile`).
- `action:` · `sys:` · `system:` — Executa ações do sistema como `lock`, `suspend`, `reboot`, `shutdown`, `logout`.

### Detecção Automática (Sem Prefixo)
Caso não seja fornecido um prefixo, o sistema tenta resolver a busca na seguinte ordem:
1. **Expressão Matemática:** Calculadora integrada (ex: `15 * 20`).
2. **Conversão de Unidades:** Conversor integrado (ex: `5 km em milhas`).
3. **Caminhos de Arquivo:** Caminhos absolutos ou relativos à home (ex: `/var/log` ou `~/Downloads`).
4. **Texto Livre:** Aplicativos instalados (`.desktop`), arquivos locais indexados e provedores externos de busca via D-Bus.

## Configuração
O arquivo de configuração está localizado em `~/.config/ali` (formato JSON):
- `search-engine-url` (string): URL padrão para pesquisa na Web.
- `window-width` (int): Largura da janela (Padrão: `580`px).
- `max-results` (int): Quantidade máxima de resultados exibidos (Padrão: `8`).
- `search-dirs` (array): Diretórios adicionais para indexação de arquivos.
- `enable-file-index` (bool): Habilita/desabilita indexação de arquivos (Padrão: `true`).
- `file-index-depth` (int): Profundidade máxima de varredura (Padrão: `3`).
- `enable-file-content-search` (bool): Habilita busca pelo conteúdo interno dos arquivos (Padrão: `false`).

## Atalhos do Teclado
- `Alt + Enter` — Abre o resultado selecionado.
- `Ctrl + F` — Foca a barra de pesquisa.
- `Ctrl + E` — Limpa o campo de busca.
- `Esc` — Oculta a janela de busca.
- `Super + L` — Atalho global do sistema para abrir/alternar o Alí.
