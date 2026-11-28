# Lumen

Distro Linux minimalista baseada em **Alpine Linux** + **Sway** (Wayland), com tema escuro e barra flutuante fina. Feita para ficar bem abaixo de 1 GB de RAM.

## O que tem

- Kernel `lts` + OpenRC + musl (base do Alpine, muito leve)
- Sway (gerenciador de janelas), Waybar, Wofi (lançador), Foot (terminal), Mako (notificações)
- PipeWire para áudio, NetworkManager para rede (`nmtui` no terminal)
- Login automático no usuário `lumen` (sem senha) e o Sway abre sozinho
- Paleta: fundo `#0e0f12`, texto `#c9ccd3`, destaque azul `#8aa4ff`; fontes Inter e JetBrains Mono

## Como gerar a ISO

Rode dentro de um Alpine Linux (VM, live USB ou container), como usuário comum com `sudo`:

```sh
ALPINE_VER=v3.22 ./build.sh
```

A ISO sai em `~/lumen-iso/`. Troque `ALPINE_VER` pela versão estável atual do Alpine.

## Jeito mais fácil: GitHub Actions (sem terminal)

1. Crie um repositório no GitHub e envie o conteúdo desta pasta (o `build.sh` fica na raiz).
2. Abra a aba **Actions**, escolha **Gerar ISO da Lumen** e clique em **Run workflow**.
3. Quando terminar (10 a 20 min), baixe a ISO em **Artifacts** (`lumen-iso`).

## Testar com limite de RAM

```sh
qemu-system-x86_64 -enable-kvm -m 1024 -cpu host \
  -cdrom ~/lumen-iso/alpine-lumen-*-x86_64.iso \
  -device virtio-vga-gl -display gtk,gl=on
```

Dentro do Lumen, abra o terminal (`Super+Enter`) e rode `free -m`. A barra também mostra a RAM em uso.

## Atalhos

| Atalho | Ação |
| --- | --- |
| Super+Enter | Terminal |
| Super+D | Lançador de apps |
| Super+C | Claude (Claude Code no terminal) |
| Super+Q | Fechar janela |
| Super+F | Tela cheia |
| Super+1..4 | Workspaces |
| Print | Captura de área (vai para a área de transferência) |
| Super+Shift+E | Sair |

## Estrutura

```
build.sh              gera a ISO
mkimg.lumen.sh        perfil do mkimage (lista de pacotes)
genapkovl-lumen.sh    embute a configuração na ISO
overlay/              arquivos copiados para o sistema (inittab, ~/.config/...)
```

## Notas

- Teclado padrão: ABNT2 (`xkb_layout br` em `overlay/home/lumen/.config/sway/config`).
- Firmware de Wi-Fi/GPU: se o hardware precisar, adicione pacotes `linux-firmware-*` em `mkimg.lumen.sh`.
- Nomes de pacotes podem mudar entre versões do Alpine; se o build reclamar de algum, ajuste a lista.
- Esta ISO é live (roda na RAM). Para instalar no disco, use `setup-alpine` do próprio Alpine.
