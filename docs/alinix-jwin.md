# alinix-jwin

**JWin** é o subsistema de compatibilidade para execução de aplicativos e jogos desenvolvidos para Windows (.exe / .msi) no Alinix OS, baseado nas camadas de compatibilidade Wine e Proton.

## Informações Gerais
- **Nome do Pacote:** `alinix-jwin`
- **Versão:** `1.0.1`
- **Seção:** `misc`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `gir1.2-gtk-4.0`, `gir1.2-adw-1`, `wine`, `wine32:i386`

## Recursos
- Interface gráfica baseada em GTK 4 / Libadwaita para gerenciar prefixos e configurações do Wine de maneira simplificada.
- Cria atalhos de desktop e menus no sistema automaticamente para os programas Windows instalados.
- Otimizações padrões para DirectX to Vulkan (via DXVK) e traduções de APIs de som e input para melhorar a performance de jogos e utilitários.
- **Autor/Desenvolvedor Original:** Jefferson (Mantenedor do Alinix OS).
