# Tema Plymouth do Alinix

Tema de boot minimalista que segue a identidade visual do Alinix.

## Layout

- Logo do Alinix centralizado (SVG totalmente branco → `logo.png`).
- Fundo limpo e minimalista, todo preto (`#000000`).
- Barra de progresso abaixo do logotipo.
- Animação suave (pulsar sutil do logo).
- Sem excesso de informações durante o boot.

## Barra de progresso inteligente

A barra **não** usa tempo estimado fixo. Ela acompanha a inicialização
através do **systemd**: o `plymouthd` calcula a fração de progresso com base
na quantidade de unidades (services, targets, sockets, mounts, etc.) já
carregadas em relação ao total previsto para o boot. O script apenas suaviza
essa fração para evitar saltos.

Para que a estimativa por unidades funcione, o boot deve usar systemd com o
Plymouth integrado (padrão nas distros modernas). Sem systemd, o Plymouth
recai sobre a estimativa por tempo — o tema continua funcionando.

## Arquivos

| Arquivo             | Descrição                                        |
|---------------------|--------------------------------------------------|
| `alinix.plymouth`   | Configuração do tema (aponta para o script).     |
| `alinix.script`     | Lógica de exibição (logo, barra, prompts).       |
| `logo.png`          | Logo branco 300×300, gerado do `assets/logo.svg`.|
| `progress_box.png`  | Trilho da barra de progresso.                    |
| `progress_bar.png`  | Preenchimento da barra (esticado pelo script).   |
| `logo-white.svg`    | Fonte vetorial do logo (branco).                 |
| `install.sh`        | Instalador para `/usr/share/plymouth/themes`.    |

## Instalação

```bash
sudo ./install.sh
```

## Teste sem reiniciar

```bash
sudo plymouthd --debug --debug-file=/tmp/plymouth.log
sudo plymouth --show-splash
# simular progresso:
for i in $(seq 0 5 100); do sudo plymouth --update="progress $i"; sleep 0.2; done
sudo plymouth --quit
```

## Regenerar os PNGs a partir do SVG

Os assets rasterizados foram gerados de `logo-white.svg` com pycairo/rsvg.
Basta reexecutar o script de geração incluído no diretório `assets/`.
