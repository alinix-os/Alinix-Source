# alinix-plymouth

**Alinix Plymouth Theme** é o tema de animação gráfica oficial para o Plymouth no Alinix OS. Ele gerencia as telas de inicialização (boot) e desligamento (shutdown), garantindo uma transição fluida e elegante integrada à identidade de marca do sistema operacional.

## Informações Gerais
- **Nome do Pacote:** `alinix-plymouth`
- **Versão:** `1.0.1`
- **Seção:** `admin`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `plymouth`

## Características e Configuração
- Inclui logotipos do Alinix, scripts de animação (usando a linguagem de script do Plymouth) e imagens em alta definição.
- O script pós-instalação do pacote executa os comandos `plymouth-set-default-theme` para definir o tema do Alinix como padrão e reconstrói o `initramfs` (usando `update-initramfs -u`) para aplicar o splash de boot logo no início do carregamento do sistema.
