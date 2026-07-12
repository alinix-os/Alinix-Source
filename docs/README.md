# Documentação da Distribuição Alinix

Bem-vindo à documentação oficial da distribuição **Alinix OS**. Esta documentação detalha a arquitetura, os metapacotes, aplicativos integrados e o conjunto de utilitários que formam esta distribuição Linux baseada em Debian Stable.

O Alinix OS combina o **GNOME Shell** como ambiente desktop básico, temas inspirados no macOS, extensões autogerenciadas e aplicativos próprios para entregar uma experiência modular e pronta para o uso imediato.

---

## 📂 Visão Geral da Arquitetura

O sistema é construído a partir de 14 pacotes modulares que dividem as responsabilidades de temas, instaladores, aplicativos e utilitários de linha de comando:

```
Alinix OS Distro
├── Ambiente Desktop & Temas
│   ├── alinix-desktop (Metapacote principal)
│   ├── alinix-backgrounds (Wallpapers)
│   ├── alinix-grub-theme (Tema do bootloader)
│   └── alinix-plymouth (Animação de boot)
│
├── Aplicativos do Ecossistema
│   ├── alinix-ali (Spotlight / Lançador)
│   ├── alinix-apparence (Configurador visual)
│   ├── alinix-fildem (Global Menu HUD)
│   ├── alinix-jexplorer (Gerenciador de arquivos)
│   ├── alinix-notex (Editor de texto, código & PDF)
│   └── alinix-zip (Compactador universal)
│
├── Subsistemas & Compatibilidade
│   ├── alinix-jandroid (Subsistema Android / Waydroid)
│   └── alinix-jwin (Compatibilidade Windows / Wine)
│
└── Utilitários de Linha de Comando & Shell
    ├── jeffutils (Suite de comandos CLI)
    └── alinix-jinstaller (Instalador do SO)
```

---

## 📦 Lista de Pacotes e Módulos

Abaixo estão os links para as documentações detalhadas de cada componente presente nesta distro:

1. **[alinix-ali](alinix-ali.md)** — Lançador flutuante estilo macOS Spotlight para busca rápida de apps, arquivos, matemática e conversões.
2. **[alinix-apparence](alinix-apparence.md)** — Central de controle e configurações visuais (temas claros/escuros, botões de janelas, comportamento e extensões).
3. **[alinix-backgrounds](alinix-backgrounds.md)** — Coleção oficial de papéis de parede dinâmicos (Light/Dark) e backgrounds do Alinix.
4. **[alinix-desktop](alinix-desktop.md)** — Metapacote principal que consolida a experiência de desktop, fontes, ícones, cursores e ativação automática de extensões.
5. **[alinix-fildem](alinix-fildem.md)** — Menu Global integrado na barra superior do GNOME Shell para maior aproveitamento de tela.
6. **[alinix-grub-theme](alinix-grub-theme.md)** — Tema visual minimalista e polido para o gerenciador de inicialização GRUB.
7. **[alinix-jandroid](alinix-jandroid.md)** — Subsistema de compatibilidade para execução de aplicativos Android integrados via Waydroid.
8. **[alinix-jexplorer](alinix-jexplorer.md)** — Gerenciador de arquivos oficial moderno, projetado para navegação rápida com abas e tags.
9. **[alinix-jinstaller](alinix-jinstaller.md)** — Frontend moderno baseado em GTK4/Libadwaita para o assistente de instalação do sistema Ubiquity.
10. **[alinix-jwin](alinix-jwin.md)** — Subsistema de compatibilidade para aplicativos e jogos Windows baseados em Wine/Proton.
11. **[alinix-notex](alinix-notex.md)** — Editor avançado de texto, código-fonte, Markdown interativo e visualizador/anotador desacoplado de PDFs.
12. **[alinix-plymouth](alinix-plymouth.md)** — Splash screen animado personalizado para o boot do sistema.
13. **[alinix-zip](alinix-zip.md)** — Gerenciador de compactação universal com suporte ao formato nativo `.az` e compressão multithreaded.
14. **[jeffutils](jeffutils.md)** — Suite de utilitários rápidos de linha de comando e o shell padrão **JSH**.

---

## 🛠️ scripts de Compilação da Distro

A raiz do projeto conta com ferramentas automatizadas para construção de pacotes e repositório local:
- **`make-package.sh`**: Utilitário unificado para construir pacotes deb específicos e publicá-los localmente no repositório.
- **`build-all.sh`**: Reconstrói todos os aplicativos, utilitários, temas de extensões, metapacotes e inicializa a publicação local via `reprepro`.
- **`build-desktop-pkg.sh`**: Responsável por estruturar e criar o pacote deb do ambiente gráfico `alinix-desktop`.
- **`build-extensions-pkg.sh`**: Prepara e empacota as extensões customizadas do GNOME Shell.
- **`build-repo.sh`**: Configura o repositório local do APT usando a estrutura reprepro.
