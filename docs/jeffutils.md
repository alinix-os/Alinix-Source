# jeffutils

**JeffUtils** é o conjunto principal de utilitários de linha de comando e comandos de sistema desenvolvido para o Alinix OS. Ele inclui o interpretador de comandos padrão **JSH** (JShell), ferramentas essenciais de gerenciamento e versões otimizadas de utilitários comuns do Linux.

## Informações Gerais
- **Nome do Pacote:** `jeffutils`
- **Versão:** `1.0.1`
- **Seção:** `utils`
- **Prioridade:** `optional`
- **Arquitetura:** `amd64`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `libc6`

## O Shell JSH
O JSH é o interpretador de comandos interativo padrão para os usuários do Alinix OS, focado em usabilidade e design moderno.
- **Recursos Principais:**
  - Autocompletar inteligente e sugestões dinâmicas de comandos.
  - Realce de sintaxe na digitação de comandos.
  - Prompt altamente customizável com suporte a Git integrado.
  - Compatibilidade com padrões POSIX quando possível.
  - Fonte padrão recomendada: *JSH Mono*.

## Suite de Utilitários
Os utilitários do JeffUtils são instalados com prioridade no `PATH` do sistema (geralmente localizados em `/usr/local/jutils/bin/`). Se um utilitário do JeffUtils não estiver disponível ou implementado, o sistema executa o correspondente padrão do GNU Coreutils automaticamente.

Os utilitários incluídos cobrem diversas categorias:

### 1. Sistema e Processos
- `jtop` — Monitor de recursos do sistema e processos.
- `sysinfo` — Exibição resumida de hardware e informações de sistema.
- `uptime` — Tempo de atividade do sistema.
- `ps` — Listagem de processos ativos.
- `kill` — Envio de sinais para encerrar processos.
- `nice` — Ajuste de prioridade de processos.
- `jobs` — Visualização de tarefas em segundo plano.
- `memory` e `mem-test` — Análise e testes de consumo de memória RAM.
- `zram` e `zram-test` — Gerenciamento e testes do módulo de ZRAM.

### 2. Manipulação de Arquivos e Pastas
- `ls` — Listagem de diretórios otimizada.
- `cp` — Copiar arquivos e diretórios.
- `mv` — Mover/renomear arquivos.
- `remove` — Remoção segura de arquivos/pastas.
- `rename` — Renomear arquivos em massa.
- `create` — Criação rápida de novos arquivos ou estruturas.
- `link` — Criação de links físicos ou simbólicos.
- `stat` — Exibição detalhada de metadados do arquivo.
- `find` e `search` — Busca rápida de arquivos locais.
- `tree` — Visualização de árvores de diretórios.
- `hash` — Cálculo de checksum de integridade de arquivos.

### 3. Redes e Conectividade
- `net` — Configuração e monitor de interfaces de rede.
- `dns` — Diagnóstico e resolução de nomes de DNS.
- `ping` — Teste de latência de rede.

### 4. Administração e Permissões
- `passwd` — Alteração de senhas de usuários.
- `groups` — Gerenciamento e listagem de grupos do sistema.
- `perms` — Ajuste simplificado de permissões de arquivo.
- `mount` e `umount` — Montar e desmontar sistemas de arquivos.
- `fscheck` — Verificação de integridade dos discos.
- `uuid` — Geração rápida de UUIDs únicos.

### 5. Controle do Sistema
- `poweroff` — Desligamento seguro do computador.
- `reboot` — Reinicialização do computador.
- `sleep` — Atrasar execução por um tempo determinado.
- `time` — Medição de tempo de execução de comandos.
- `clock` — Visualização e acerto do relógio do sistema.

### 6. Auxiliares
- `clear` e `clear-cache` — Limpar tela do terminal e caches de sistema.
- `help` — Central de documentação interativa de utilitários.
- `version` — Exibe a versão instalada do suite JeffUtils.
- `which` — Localizador de caminhos de arquivos executáveis no `PATH`.
- `whoami` — Exibe o usuário ativo no terminal.
- `texit` — Utilitário de escape de console.
