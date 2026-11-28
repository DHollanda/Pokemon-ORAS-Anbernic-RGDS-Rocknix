# Incluído pelos passos 3, 5, 6 e 7: qual jogo está em data/oras (Omega Ruby ou Alpha Sapphire, de qualquer região).
# Define TID (ID do título), JOGO (nome), PASTA (no RG DS) e ATALHO (nome do atalho em Ports).
INFO="$WORK/3dsrecomp/data/oras/info.json"
TID=$(grep -o '"program_id": "[0-9a-f]*"' "$INFO" 2>/dev/null | grep -o '[0-9a-f]\{16\}' || true)
case "$TID" in
  000400000011c400) JOGO="Omega Ruby"; PASTA=/storage/roms/ports/omega-ruby-rgds ;;
  000400000011c500) JOGO="Alpha Sapphire"; PASTA=/storage/roms/ports/alpha-sapphire-rgds ;;
  "") echo "falta data/oras: rode o passo 3"; exit 1 ;;
  *) echo "Esta ROM ($TID) não é Pokémon Omega Ruby nem Alpha Sapphire."; exit 1 ;;
esac
ATALHO="$JOGO RGDS Port.sh"
