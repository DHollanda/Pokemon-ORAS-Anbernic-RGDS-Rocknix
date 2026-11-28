#!/bin/sh
# Passo 5: traduz o código ARM do jogo para C (3dsrecomp) e compila o executável do RG DS (ARM64).
# Uso: sh 05_compilar.sh           (a tradução leva ~4 min; a compilação, 10-15 min num PC de 8 núcleos)
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
cd "$WORK/3dsrecomp"
[ -f data/oras/code.bin ] || { echo "falta data/oras: rode o passo 3"; exit 1; }
if [ ! -f generated/oras/.pronto ]; then
  EXTRA=""
  [ -s games/000400000011c400/functions.txt ] && EXTRA="--extra games/000400000011c400/functions.txt"
  python3 -m tools.recomp.gen data/oras generated/oras $EXTRA
  touch generated/oras/.pronto
fi
[ -f build-rgds/build.ninja ] || cmake -S . -B build-rgds -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_TOOLCHAIN_FILE="$WORK/sysroot-rgds/toolchain.cmake" -DGAME=oras
ninja -C build-rgds
ls -la build-rgds/oras
