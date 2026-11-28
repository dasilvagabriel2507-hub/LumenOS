
#!/bin/sh
# Lumen - gera a ISO
set -eu

ALPINE_VER="${ALPINE_VER:-v3.22}"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${OUT:-$HOME/lumen-iso}"
WORK="${WORK:-$HOME/aports}"

echo ">> Instalando ferramentas"
sudo apk add --no-cache alpine-sdk alpine-conf xorriso squashfs-tools \
  grub grub-efi mtools dosfstools git

if [ ! -f "$HOME/.abuild/abuild.conf" ] && ! ls "$HOME"/.abuild/*.rsa >/dev/null 2>&1; then
  abuild-keygen -i -a -n
fi

sudo addgroup "$(id -un)" abuild 2>/dev/null || true

if [ ! -d "$WORK" ]; then
  git clone --depth=1 https://gitlab.alpinelinux.org/alpine/aports.git "$WORK"
fi

echo ">> Preparando perfil Lumen"

cp "$HERE/mkimg.lumen.sh" "$WORK/scripts/mkimg.lumen.sh"
cp "$HERE/genapkovl-lumen.sh" "$WORK/scripts/genapkovl-lumen.sh"
chmod +x "$WORK/scripts/genapkovl-lumen.sh"

rm -rf "$WORK/scripts/lumen-overlay"
mkdir -p "$WORK/scripts/lumen-overlay"

# Copia os arquivos principais do overlay
cp -a "$HERE/overlay/." "$WORK/scripts/lumen-overlay/"

# Inclui configurações do Sway e Waybar, se existirem
if [ -d "$HERE/sway" ]; then
  mkdir -p "$WORK/scripts/lumen-overlay/home/lumen/.config/sway"
  cp -a "$HERE/sway/." "$WORK/scripts/lumen-overlay/home/lumen/.config/sway/"
fi

if [ -d "$HERE/waybar" ]; then
  mkdir -p "$WORK/scripts/lumen-overlay/home/lumen/.config/waybar"
  cp -a "$HERE/waybar/." "$WORK/scripts/lumen-overlay/home/lumen/.config/waybar/"
fi

mkdir -p "$OUT"
cd "$WORK/scripts"

sh mkimage.sh \
  --tag "$ALPINE_VER" \
  --outdir "$OUT" \
  --arch x86_64 \
  --repository "https://dl-cdn.alpinelinux.org/alpine/$ALPINE_VER/main" \
  --repository "https://dl-cdn.alpinelinux.org/alpine/$ALPINE_VER/community" \
  --profile lumen

echo ">> ISO pronta:"
ls -lh "$OUT"
