#!/bin/sh
# Passo 7 (opcional, recomendado): mais FPS. Enquanto você joga, o porte grava em save/vs_aot_dump.cpp os programas
# de vértices novos que o jogo usa. Este script busca esse arquivo, traduz tudo para código nativo, recompila e
# reinstala o executável. Repita depois de visitar lugares novos (rotas, cidades, batalhas, golpes).
# Uso: sh 07_atualizar_aot.sh <IP do RG DS>
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
REPO=$(cd "$(dirname "$0")/.." && pwd)
IP=$1
[ -n "$IP" ] || { echo "uso: sh 07_atualizar_aot.sh <IP do RG DS>"; exit 1; }
K="-o BatchMode=yes -o StrictHostKeyChecking=accept-new"
G=/storage/roms/ports/omega-ruby-rgds
mkdir -p "$WORK/aot"
scp -q $K root@$IP:$G/save/vs_aot_dump.cpp "$WORK/aot/dump_rgds.cpp" || { echo "Ainda não há programas gravados: jogue um pouco antes."; exit 1; }
cd "$WORK/3dsrecomp"
python3 "$REPO/tools/make_aot.py" runtime/gpu/vs_aot_gen.cpp "$WORK/aot/dump_rgds.cpp"
ninja -C build-rgds
gzip -1 -c build-rgds/oras | ssh $K root@$IP "gunzip -c > $G/oras.new && chmod +x $G/oras.new && mv $G/oras.new $G/oras"
echo "Executável atualizado. Feche e abra o jogo no RG DS."
