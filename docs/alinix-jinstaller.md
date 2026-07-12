# alinix-jinstaller

**Alinix OS Installer (JInstaller)** é o assistente gráfico de instalação oficial do sistema Alinix OS. Ele guia o usuário em todo o processo de particionamento, seleção de idioma, fuso horário, configuração de usuários e instalação do sistema no disco rígido.

## Informações Gerais
- **Nome do Pacote:** `alinix-jinstaller`
- **Versão:** `1.0.1`
- **Seção:** `misc`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `gir1.2-gtk-4.0`, `gir1.2-adw-1`, `gir1.2-gtk-3.0`, `ubiquity`

## Características
- **Interface Base:** Construída utilizando GTK 4 e Libadwaita para fornecer um assistente de instalação minimalista e polido.
- **Integração com o Instalador do Sistema:** Serve como o frontend/wrapper moderno para a engine de instalação `ubiquity` (usada no ecossistema Debian/Ubuntu).
- **Recursos Principais:**
  - Configuração intuitiva de fuso horário, layout do teclado e idioma.
  - Suporte a particionamento de disco guiado ou manual.
  - Criação rápida de contas de usuário e configuração do host do sistema.
  - Suporta a escolha de perfis de instalação pré-configurados (Básico, Desenvolvedor, Gamer, etc.) que instalam pacotes customizados recomendados.
- **Agradecimentos:** Inspirado e integrado ao instalador Ubiquity da Canonical/Ubuntu.
- **Autor/Desenvolvedor Original:** Jefferson (Mantenedor do Alinix OS).
