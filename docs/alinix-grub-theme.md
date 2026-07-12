# alinix-grub-theme

**Alinix GRUB Theme** é um tema minimalista e moderno projetado para o menu do carregador de inicialização GRUB, alinhado com a identidade visual elegante e limpa do Alinix OS.

## Informações Gerais
- **Nome do Pacote:** `alinix-grub-theme`
- **Versão:** `1.0.1`
- **Seção:** `admin`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `grub-common`

## Características e Instalação
- Contém arquivos de imagem, fontes e arquivos de configuração de estilo para o menu do GRUB.
- O tema é configurado e habilitado automaticamente durante a pós-instalação do pacote deb, adicionando ou modificando a linha `GRUB_THEME` no arquivo `/etc/default/grub` e rodando o comando `update-grub`.
