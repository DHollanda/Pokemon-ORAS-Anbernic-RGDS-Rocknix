#!/bin/sh
# Passo 3: extrai o SEU dump de Pokémon Omega Ruby ou Alpha Sapphire (.3ds descriptografado, tirado do seu próprio
# cartucho, de qualquer região) para
# data/oras, e importa os substitutos de código aberto dos arquivos de sistema do 3DS (fonte, Mii...) do Azahar.
# Uso: sh 03_extrair_jogo.sh "/caminho/para/Pokemon Omega Ruby.3ds"
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
DUMP=$1
[ -f "$DUMP" ] || { echo "uso: sh 03_extrair_jogo.sh <arquivo .3ds do seu cartucho>"; exit 1; }
case "$DUMP" in
  *.3ds|*.3DS) ;;
  *) echo "A ROM precisa ser um arquivo .3ds descriptografado (não .cia, .cxi, .zip ou .7z)."; exit 1 ;;
esac
cd "$WORK/3dsrecomp"
python3 tools/extract.py "$DUMP" data/oras --no-unpack
ls -la data/oras
# qual jogo e qual região (ID do título e bits de região do ícone SMDH)
. "$(cd "$(dirname "$0")" && pwd)/jogo.sh"
REG=$(od -An -tu4 -j $((0x2018)) -N4 data/oras/exefs/icon.bin 2>/dev/null | tr -d ' ')
REGIAO=""
[ $((REG & 1)) -ne 0 ] && REGIAO="$REGIAO Japão"
[ $((REG & 2)) -ne 0 ] && REGIAO="$REGIAO EUA"
[ $((REG & 4)) -ne 0 ] && REGIAO="$REGIAO Europa"
[ $((REG & 8)) -ne 0 ] && REGIAO="$REGIAO Austrália"
[ $((REG & 32)) -ne 0 ] && REGIAO="$REGIAO Coreia"
echo "Dump reconhecido: Pokémon $JOGO (ID $TID, região:${REGIAO:- livre})."
if sha1sum data/oras/code.bin | grep -q "^f0a007360be0e6ea096bb0518cef52c93cf4e165"; then
  echo "Versão testada: Omega Ruby EUA Rev 2."
else
  echo "AVISO: o porte foi testado com o Omega Ruby EUA Rev 2. Esta versão deve funcionar, mas não foi testada"
  echo "(a proteção RECOMP_LOOP_BREAK, feita para a versão testada, fica desligada nela)."
fi
echo "O idioma do jogo e do menu do porte segue a região: Japão em japonês, Coreia em coreano; as outras em inglês"
echo "(para outro idioma, ponha RECOMP_LANGUAGE no atalho: 2 francês, 3 alemão, 4 italiano, 5 espanhol)."
mkdir -p "games/$TID"
touch "games/$TID/functions.txt"

# arquivos de sistema (substitutos de código aberto do Azahar)
if [ ! -d "$WORK/azahar" ]; then
  git clone -q --depth 1 https://github.com/azahar-emu/azahar.git "$WORK/azahar"
  (cd "$WORK/azahar" && git submodule update --init --depth 1 externals/open_source_archives)  # (só esta pasta)
fi
python3 tools/import_system_archives.py "$WORK/azahar" system_archives
