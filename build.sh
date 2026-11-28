#!/bin/sh
# Lumen - gera a ISO. Rode DENTRO de um Alpine Linux (VM, live USB ou container
# privilegiado), como um usuario comum (nao root) que tenha sudo/doas.
#
#   ALPINE_VER=v3.22 ./build.sh
#
# Resultado: ~/lumen-iso/alpine-lumen-*-x86_64.iso
set -eu

ALPINE_VER="${ALPINE_VER:-v3.22}"   # ajuste para a versao estavel atual
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${OUT:-$HOME/lumen-iso}"
WORK="${WORK:-$HOME/aports}"

echo ">> Instalando ferramentas de build"
sudo apk add --no-cache alpine-sdk alpine-conf xorriso squashfs-tools \
  grub grub-efi mtools dosfstools git

if [ ! -f "$HOME/.abuild/abuild.conf" ] && ! ls "$HOME"/.abuild/*.rsa >/dev/null 2>&1; then
  echo ">> Gerando chave de assinatura (abuild)"
  abuild-keygen -i -a -n
fi
sudo addgroup "$(id -un)" abuild 2>/dev/null || true

if [ ! -d "$WORK" ]; then
  echo ">> Baixando aports (so o necessario)"
  git clone --depth=1 https://gitlab.alpinelinux.org/alpine/aports.git "$WORK"
fi

echo ">> Copiando perfil Lumen"
cp "$HERE/mkimg.lumen.sh"      "$WORK/scripts/mkimg.lumen.sh"
cp "$HERE/genapkovl-lumen.sh"  "$WORK/scripts/genapkovl-lumen.sh"
chmod +x "$WORK/scripts/genapkovl-lumen.sh"
rm -rf "$WORK/scripts/lumen-overlay"
cp -a "$HERE/overlay" "$WORK/scripts/lumen-overlay"

mkdir -p "$OUT"
cd "$WORK/scripts"
sh mkimage.sh \
  --tag "$ALPINE_VER" \
  --outdir "$OUT" \
  --arch x86_64 \
  --repository "https://dl-cdn.alpinelinux.org/alpine/$ALPINE_VER/main" \
  --repository "https://dl-cdn.alpinelinux.org/alpine/$ALPINE_VER/community" \
  --profile lumen

echo ">> Pronto: $OUT"
ls -lh "$OUT"
