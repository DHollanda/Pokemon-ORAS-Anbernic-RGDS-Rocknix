#!/bin/sh
# Passo 3: extrai o SEU dump de Pokémon Omega Ruby (.3ds/.cci descriptografado, tirado do seu próprio cartucho) para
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
# o porte foi feito para Omega Ruby (EUA, Rev 2, ID 000400000011C400): código com este SHA-1
if sha1sum data/oras/code.bin | grep -q "^f0a007360be0e6ea096bb0518cef52c93cf4e165"; then
  echo "Dump reconhecido: Pokémon Omega Ruby (EUA, Rev 2)."
else
  echo "AVISO: esta ROM não é o Omega Ruby USA Rev 2, a única versão suportada. Outras regiões e revisões não"
  echo "são suportadas e podem não funcionar (a proteção"
  echo "RECOMP_LOOP_BREAK do atalho usa endereços desta versão: apague essa linha do atalho se usar outra)."
fi
mkdir -p games/000400000011c400
touch games/000400000011c400/functions.txt

# arquivos de sistema (substitutos de código aberto do Azahar)
if [ ! -d "$WORK/azahar" ]; then
  git clone -q --depth 1 https://github.com/azahar-emu/azahar.git "$WORK/azahar"
  (cd "$WORK/azahar" && git submodule update --init --depth 1 externals/open_source_archives)  # (só esta pasta)
fi
python3 tools/import_system_archives.py "$WORK/azahar" system_archives
