
#!/bin/sh -e
# Gera o apkovl da Lumen

HOSTNAME="$1"
[ -n "$HOSTNAME" ] || { echo "usage: $0 hostname"; exit 1; }

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/lumen-overlay"

cleanup() { rm -rf "$tmp"; }

rc_add() {
    mkdir -p "$tmp/etc/runlevels/$2"
    ln -sf "/etc/init.d/$1" "$tmp/etc/runlevels/$2/$1"
}

tmp="$(mktemp -d)"
trap cleanup EXIT

mkdir -p "$tmp/etc/apk"
echo "$HOSTNAME" > "$tmp/etc/hostname"

cat > "$tmp/etc/apk/world" <<EOF
alpine-base
EOF

cp -a "$SRC"/. "$tmp"/

# Ativa scripts de inicialização, se existirem
if [ -d "$tmp/etc/local.d" ]; then
    find "$tmp/etc/local.d" -type f -name '*.start' -exec chmod +x {} \;
fi

if [ -d "$tmp/home/lumen/.local/bin" ]; then
    find "$tmp/home/lumen/.local/bin" -type f -exec chmod +x {} \;
fi

rc_add devfs sysinit
rc_add dmesg sysinit
rc_add udev sysinit
rc_add udev-trigger sysinit
rc_add modloop sysinit

rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add syslog boot

rc_add dbus default
rc_add seatd default
rc_add networkmanager default
rc_add udev-postmount default
rc_add local default

rc_add mount-ro shutdown
rc_add killprocs shutdown
rc_add savecache shutdown

tar -c -C "$tmp" . | gzip -9n > "$HOSTNAME.apkovl.tar.gz"
