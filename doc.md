# Alinix

> **Alinix** é uma distribuição Linux baseada em **Debian Stable**, desenvolvida para oferecer uma experiência moderna, elegante e intuitiva, inspirada no macOS, sem abrir mão da liberdade, estabilidade e compatibilidade do ecossistema Linux.

O sistema utiliza o **GNOME Shell** como base, profundamente personalizado por temas, extensões e aplicativos próprios para entregar uma experiência consistente desde o primeiro boot.

---

# Objetivos

O Alinix busca oferecer:

* Interface moderna e minimalista;
* Excelente experiência para novos usuários;
* Alto desempenho;
* Integração entre todos os aplicativos do sistema;
* Desenvolvimento aberto;
* Arquitetura modular;
* Experiência completa imediatamente após a instalação.

---

# Base

* Debian Stable
* Repositórios oficiais do Alinix
* APT como gerenciador principal de pacotes
* Suporte nativo ao Flatpak
* Kernel Linux padrão

---

# Desktop

O Alinix utiliza o **GNOME Shell** como ambiente gráfico padrão.

Ao invés de modificar o GNOME diretamente, o sistema utiliza extensões oficiais, temas e aplicativos próprios para construir toda a experiência do usuário.

## Recursos

* Top Bar personalizada
* Dock
* Spotlight (Ali)
* Menu Global (Fildem)
* Central de Controle (Apparence)
* Notificações compactas
* Painel Rápido
* Accent Colors
* Blur
* Glassmorphism
* Cantos arredondados
* Animações suaves
* Sistema de temas

Todas as personalizações são distribuídas pelo próprio Alinix.

---

# Aplicativos Oficiais

Todos os aplicativos existentes em:

```text
./apps
```

são compilados e instalados automaticamente.

Aplicativos oficiais:

* Ali
* Apparence
* JExplorer
* Notex
* Fildem

Cada aplicativo possui seu próprio pacote `.deb`.

---

# Aplicativos Inclusos

O sistema instala também:

* Firefox (fixado na Dock)
* Ptyxis
* GNOME Disks
* File Roller
* GNOME Calendar
* GNOME Clocks
* GNOME Calculator
* Visualizador de imagens
* Reprodutor de vídeos

Aplicativos padrão:

| Tipo        | Aplicativo       |
| ----------- | ---------------- |
| Navegador   | Firefox          |
| Arquivos    | JExplorer        |
| Compactados | File Roller      |
| Terminal    | Ptyxis           |
| Calendário  | GNOME Calendar   |
| Relógio     | GNOME Clocks     |
| Calculadora | GNOME Calculator |

---

# JeffUtils

O Alinix utiliza o **JeffUtils** como conjunto principal de utilitários.

Repositório:

https://github.com/jefferson-it/jeffutils

Os comandos do JeffUtils possuem prioridade no PATH.

Exemplo:

```bash
which ls
/usr/local/jutils/bin/ls
```

Caso determinado comando ainda não exista, o correspondente do GNU Coreutils será utilizado automaticamente.

---

# JSH

A shell padrão do sistema é o **JSH**.

Recursos:

* Auto Complete
* Syntax Highlight
* Autosuggestions
* Prompt moderno
* Integração com Git
* Alias inteligentes
* Compatibilidade POSIX quando possível

Prompt padrão:

```bash
PROMPT_ICON=
```

---

# Branding

## Tema GTK

Local:

```text
./assets/themes
```

Tema padrão:

```
Alinix Dark
```

Compatível com:

* GTK3
* GTK4

Modo padrão:

```
Dark
```

---

## Ícones

Local:

```text
./assets/icons
```

Tema padrão:

```
Papirus
```

---

## Cursor

Tema padrão:

```
Bibata
```

---

## Fontes

Fonte da interface:

```
Inter
```

Fonte Mono:

```
JetBrains Mono
```

As fontes já acompanham a distribuição.

---

# Extensões

Todas as extensões presentes em:

```text
./gnome-extensions
```

serão automaticamente:

* compactadas;
* instaladas;
* habilitadas;
* configuradas.

O usuário não precisará ativar nenhuma extensão manualmente.

As configurações necessárias via GLib/GSettings também serão aplicadas automaticamente.

---

# Pacote alinix-desktop

Durante a compilação da distribuição será criado o pacote:

```text
alinix-desktop.deb
```

Este pacote contém:

* temas GTK
* tema Shell
* ícones
* cursores
* wallpapers
* fontes
* extensões GNOME
* schemas
* configurações GLib
* configurações padrão do sistema

Além disso instala automaticamente:

* JExplorer
* Apparence
* Fildem
* Notex

As extensões serão habilitadas automaticamente após a instalação.

---

# Wallpapers

Todos os wallpapers presentes em:

```text
./assets/backgrounds
```

serão instalados automaticamente.

---

# Configuração Automática de Máquinas Virtuais

Durante a instalação ou no primeiro boot, o sistema detecta automaticamente ambientes virtualizados.

Suportados:

* QEMU/KVM
* GNOME Boxes
* VMware
* VirtualBox
* Hyper-V
* UTM

Caso uma máquina virtual seja detectada, o Alinix instala automaticamente os drivers e ferramentas de integração adequados.

Nenhuma configuração manual será necessária.

---

# Boot

O Plymouth segue toda a identidade visual do Alinix.

Consulte:

```text
./splash.md
```

---

# Estrutura

```text
Alinix
├── apps/
├── assets/
│   ├── backgrounds/
│   ├── icons/
│   ├── themes/
│   └── fonts/
├── gnome-extensions/
├── installer/
├── JeffUtils/
│   ├── JSH
│   └── utilitários
├── Plymouth/
└── repositories/
```

---

# Diferenciais

* Base Debian Stable
* GNOME altamente personalizado
* Shell própria (JSH)
* JeffUtils
* Ecossistema integrado
* Visual inspirado no macOS
* Leve
* Modular
* Atualizações independentes
* APIs públicas
* Accent Colors
* Sistema de temas
* Internacionalização desde o início

---

# Alinix Welcome

Assistente executado no primeiro boot.

Funções:

* Configuração inicial
* Idioma
* Drivers
* Codecs
* Contas Online
* Importação de configurações
* Temas
* Backup

---

# JCenter

Central de aplicativos.

Funções:

* Instalar aplicativos
* Atualizações
* Temas
* Wallpapers
* Plugins
* Extensões

---

# JCloud

Serviço de sincronização.

Sincroniza:

* Configurações
* Preferências
* Temas
* Favoritos
* Histórico

---

# Perfis de Instalação

Durante a instalação será possível escolher perfis pré-configurados.

Perfis disponíveis:

* Básico
* Estudante
* Desenvolvedor
* Gamer
* Criador de Conteúdo
* Empresa

Cada perfil instala automaticamente os aplicativos recomendados.

---

## Perfil Desenvolvedor

Instala:

* Git
* Docker
* Node.js
* Rust
* Python
* Java
* VS Code ou VSCodium

---

## Perfil Gamer

Instala:

* Steam
* Heroic Games Launcher
* Lutris
* Wine
* Proton
* MangoHud
* GameMode

---

# SDK

O Alinix disponibilizará um SDK oficial para desenvolvimento de aplicativos nativos.

O SDK fornecerá:

* Componentes GTK reutilizáveis
* APIs do sistema
* Diálogos
* Configurações
* Notificações
* Integração com Spotlight
* Integração com as extensões oficiais
* Bibliotecas para Rust

---

# Filosofia

O Alinix deve funcionar imediatamente após a instalação.

O usuário não deve perder tempo configurando o ambiente.

Todos os componentes oficiais são integrados e configurados automaticamente para fornecer uma experiência consistente desde o primeiro boot.

---

# Princípios

* Simplicidade acima de tudo
* Interface consistente
* Integração entre aplicativos
* Alto desempenho
* Código aberto
* Modularidade
* Facilidade para desenvolvedores
* Configuração mínima
* Experiência pronta para uso
* Compatibilidade com o ecossistema Debian
