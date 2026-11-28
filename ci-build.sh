
#!/bin/sh
# Compilacao da Lumen dentro do container Alpine
set -eu

apk add --no-cache sudo shadow bash

adduser -D builder
mkdir -p /etc/sudoers.d
echo "builder ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/builder
chmod 440 /etc/sudoers.d/builder

mkdir -p /out /home/builder/iso
cp -r /lumen /home/builder/lumen
chown -R builder /home/builder/lumen /home/builder/iso

su builder -c "cd ~/lumen && ALPINE_VER=${ALPINE_VER:-v3.22} OUT=/home/builder/iso ./build.sh"

set -- /home/builder/iso/*.iso
if [ ! -f "$1" ]; then
    echo "ERRO: nenhuma ISO foi gerada!"
    exit 1
fi

cp /home/builder/iso/*.iso /out/

echo ">> ISO copiada para /out"
ls -lh /out
