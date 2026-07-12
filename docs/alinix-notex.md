# alinix-notex

**Notex** é o editor de texto, código, Markdown e visualizador de PDF oficial do ecossistema Alinix OS. Projetado para ser rápido, modular e seguro, ele atua como uma solução unificada para anotações, escrita de código e gerenciamento de documentos.

## Informações Gerais
- **Nome do Pacote:** `alinix-notex`
- **Versão:** `1.0.1`
- **Seção:** `editors`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `python3-pip`, `gir1.2-gtk-4.0`, `gir1.2-adw-1`, `gir1.2-poppler-0.18`, `gir1.2-gtksource-5`, `gir1.2-webkit-6.0`

## Funcionalidades Principais

### 1. Editor de Texto e Código
Suporte abrangente para arquivos de texto plano (ex: `.txt`, `.log`, `.conf`, `.json`, `.yaml`, `.xml`) e realce de sintaxe (Syntax Highlighting) para mais de 15 linguagens, incluindo Python, Rust, C/C++, Java, JavaScript, TypeScript, HTML/CSS, Go e Shell Script.

### 2. Markdown Integrado
Oferece visualização em tempo real do código Markdown renderizado em três modos de exibição:
- **Editor:** Apenas o código fonte.
- **Preview:** O documento renderizado final.
- **Split View:** Tela dividida mostrando o editor e o preview lado a lado.
- Suporta tabelas, blocos de código com realce, checklist, imagens e links.

### 3. Visualizador e Anotador de PDF
- Abertura rápida de arquivos PDF com suporte a zoom, rotação, miniaturas de página e busca textual interna.
- **Sistema de Anotações baseadas em Referência:** Em vez de alterar o PDF original, as anotações (marca-texto, rabiscos, caixas de texto e comentários) são salvas de forma desacoplada em arquivos separados (ou cópias de referência), mantendo a integridade dos documentos originais.

### 4. Notas Protegidas e Criptografadas
Permite criar notas de segurança criptografadas (ex: para diários ou dados confidenciais):
- Utiliza criptografia simétrica forte (como AES-256-GCM / ChaCha20) baseada em chaves derivadas com PBKDF2 e salts únicos.
- O conteúdo é descriptografado apenas em memória RAM ao abrir a aba mediante inserção de senha e é descartado imediatamente ao fechar a nota.
- O formato do arquivo inclui tags de autenticação de integridade, prevenindo a abertura de arquivos adulterados ou corrompidos.

### 5. Modo Notebook (Caderno)
Simula um caderno físico para anotações rápidas e croquis:
- Mapeamento de folhas, pautas e margens personalizadas.
- Modos de folha pautada (com linhas), quadriculada (grade) ou em branco.
- Suporte a desenhos vetoriais e anotações feitas à mão livre (ou com canetas stylus) em uma camada sobreposta ao texto.
- Uso do separador `-p-` para quebras de página visuais.

### 6. Sistema de Plugins e Temas
- Suporte a plugins escritos em Python ou JavaScript embutidos em sandbox (usando motores leves como QuickJS) para estender linguagens, formatadores, exportadores e ferramentas.
- Importação direta de temas de cores e customizações visuais compatíveis com outros editores de código modernos.
- **Autor/Desenvolvedor Original:** Jefferson (Mantenedor do Alinix OS).
