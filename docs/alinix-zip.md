# alinix-zip

**Alinix Zip** é o gerenciador de compactação universal oficial do Alinix OS. Ele oferece uma CLI de alta performance escrita em Rust combinada com uma GUI moderna em Python/GTK4. Ele suporta a compactação e extração de diversos formatos, incluindo o seu formato nativo `.az`.

## Informações Gerais
- **Nome do Pacote:** `alinix-zip`
- **Versão:** `1.0.1`
- **Seção:** `utils`
- **Prioridade:** `optional`
- **Arquitetura:** `all`
- **Mantenedor:** `Alinix OS <dev@alinix.io>`
- **Dependências:** `python3`, `python3-gi`, `gir1.2-gtk-4.0`, `gir1.2-adw-1`, `libc6`

## Formatos Suportados
O Alinix Zip opera com suporte nativo (através da `libaz` em Rust) ou integrando ferramentas como o `7zip`:

| Formato | Leitura | Escrita | Motor / Engine |
| --- | :---: | :---: | --- |
| `.az` (Nativo) | ✅ | ✅ | libaz (bytes brutos) |
| `.zip` | ✅ | ✅ | libaz + 7zip |
| `.tar` | ✅ | ✅ | libaz |
| `.tar.gz` | ✅ | ✅ | libaz |
| `.tar.xz` | ✅ | ✅ | libaz + 7zip |
| `.tar.zst` | ✅ | ✅ | libaz |
| `.tar.bz2` | ✅ | ✅ | libaz + 7zip |
| `.7z` | ✅ | ✅ | 7zip |

## Recursos Principais
- **Compressão Byte-a-Byte:** A compressão para ISOs (wim/squashfs) foi simplificada e agora compacta o arquivo exatamente como ele é (bytes brutos).
- **Interface Consistente:** UI polida integrada com GTK 4 e Libadwaita para extração simples com duplo-clique e criação fácil de arquivos compactados.
- **CLI Robusta:** Oferece comandos como `az doctor` para diagnosticar motores externos de compressão.
