#!/bin/sh
# Passo 6: instala o porte no RG DS pelo SSH: /storage/roms/ports/omega-ruby-rgds/ ou alpha-sapphire-rgds/ (executável,
# bibliotecas, dados do jogo, arquivos de sistema) e o atalho "Omega Ruby RGDS Port" ou "Alpha Sapphire RGDS Port".
# Uso: sh 06_instalar.sh <IP do RG DS>      (a 1ª vez copia ~1,8 GB de dados: pelo Wi-Fi pode levar um tempo)
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
REPO=$(cd "$(dirname "$0")/.." && pwd)
IP=$1
[ -n "$IP" ] || { echo "uso: sh 06_instalar.sh <IP do RG DS>"; exit 1; }
K="-o BatchMode=yes -o StrictHostKeyChecking=accept-new"
. "$REPO/scripts/jogo.sh"
G=$PASTA
B=$WORK/3dsrecomp/build-rgds/oras
[ -f "$B" ] || { echo "falta $B: rode o passo 5"; exit 1; }

ssh $K root@$IP "mkdir -p $G/lib $G/data/oras $G/system_archives $G/save"
# executável (comprimido no caminho)
gzip -1 -c "$B" | ssh $K root@$IP "gunzip -c > $G/oras.new && chmod +x $G/oras.new && mv $G/oras.new $G/oras"
# bibliotecas, arquivos de sistema e scripts auxiliares
scp -q $K "$WORK/porte/lib/libshaderc.so.1" root@$IP:$G/lib/
scp -q $K "$WORK"/3dsrecomp/system_archives/*.romfs root@$IP:$G/system_archives/
scp -q $K "$REPO/port/guarda_memoria.sh" root@$IP:$G/
sed -e "s#/storage/roms/ports/omega-ruby-rgds#$G#g" -e "s#Pokémon Omega Ruby#Pokémon $JOGO#" "$REPO/port/ORAS RGDS Port.sh" |   ssh $K root@$IP "cat > '/storage/roms/ports/$ATALHO' && chmod +x '/storage/roms/ports/$ATALHO'"
# dados do jogo (só o que mudou; retoma se a cópia for interrompida)
if ssh $K root@$IP "which rsync" >/dev/null 2>&1; then
  rsync -a --partial --info=progress2 -e "ssh $K" "$WORK/3dsrecomp/data/oras/" root@$IP:$G/data/oras/
else
  scp -r $K "$WORK"/3dsrecomp/data/oras/* root@$IP:$G/data/oras/
fi
echo "Instalado. No RG DS: atualize a lista de jogos (ou reinicie) e abra Ports -> ${ATALHO%.sh}."
