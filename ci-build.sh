#!/bin/sh
# Roda DENTRO do container alpine (usado pelo GitHub Actions)
set -eu
apk add --no-cache sudo shadow bash
adduser -D builder
echo "builder ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/builder
cp -r /lumen /home/builder/lumen
chown -R builder /home/builder/lumen
su builder -c "cd ~/lumen && ALPINE_VER=${ALPINE_VER:-v3.22} OUT=/home/builder/iso ./build.sh"
cp /home/builder/iso/*.iso /out/
