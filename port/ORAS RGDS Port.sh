#!/bin/bash
# Pokémon Omega Ruby: porte nativo (3dsrecomp) para o Anbernic RG DS com ROCKNIX (o passo 6 troca o nome e a pasta
# para o Alpha Sapphire).
# Arquivos em /storage/roms/ports/omega-ruby-rgds/. No jogo, o botão de trocar telas (ou Select + Start) abre o menu do porte.
GAMEDIR=/storage/roms/ports/omega-ruby-rgds
cd "$GAMEDIR" || exit 1
exec > "$GAMEDIR/log.txt" 2>&1

export LD_LIBRARY_PATH="$GAMEDIR/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/0-runtime-dir}
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1}
export SWAYSOCK=${SWAYSOCK:-$XDG_RUNTIME_DIR/sway-ipc.0.sock}
export SDL_VIDEO_DRIVER=wayland

# Configurações leves para a Mali-G52 e as telas de 640x480 (um settings.ini vazio, de quando o aparelho desliga com
# o jogo aberto, é refeito).
# Omega Ruby (000400000011c400) ou Alpha Sapphire (000400000011c500): o ID vem da ROM extraída.
TID=$(grep -o '"program_id": "[0-9a-f]*"' "$GAMEDIR/data/oras/info.json" 2>/dev/null | grep -o '[0-9a-f]\{16\}')
[ -n "$TID" ] || TID=000400000011c400
SAVE="$GAMEDIR/save/$TID"
mkdir -p "$SAVE"
[ -s "$SAVE/settings.ini" ] || printf 'scale=1\nmsaa=1\naniso=1\nshow_fps=1\n' > "$SAVE/settings.ini"
for kv in scale=1 msaa=1 aniso=1; do
  grep -q "^${kv%%=*}=" "$SAVE/settings.ini" || echo "$kv" >> "$SAVE/settings.ini"
done
# Duas telas: uma janela de 1280x480 cobrindo os dois painéis (layout "Two displays": tela de cima do 3DS à esquerda,
# no painel de cima; a de baixo à direita, no painel de baixo, com toque).
for kv in layout=6 split=0 fullscreen=0; do
  k=${kv%%=*}
  if grep -q "^$k=" "$SAVE/settings.ini"; then sed -i "s/^$k=.*/$kv/" "$SAVE/settings.ini"
  else echo "$kv" >> "$SAVE/settings.ini"; fi
done
swaymsg 'for_window [app_id="oras"] fullscreen enable global' > /dev/null 2>&1
# O ROCKNIX deixa o painel de baixo (DSI-1) desligado fora do DraStic: ligar para o jogo.
swaymsg 'for_window [app_id="oras"] output DSI-1 power on' > /dev/null 2>&1
swaymsg 'output DSI-1 power on' > /dev/null 2>&1

# Gráficos: vértices na CPU (compilar os programas de vértices no driver da Mali estoura a memória), resolução 1x,
# shaders compilados antes do desenho que precisa deles (uma engasgada só na primeira vez de cada efeito).
export GPU_CPU_VS=1 GPU_SCALE=1 GPU_SYNC_SHADERS=1
# Shader novo: compila em segundo plano e o desenho espera no máximo 40 ms por ele (antes a engasgada podia
# passar de 200 ms); se não ficou pronto, aquele objeto some por alguns quadros. 0 = esperar a compilação inteira.
export GPU_SHADER_WAIT_MS=40
# Imagens para as telas pela CPU, mostradas com o OpenGL ES do SDL (o caminho Vulkan direto falha na Mali).
export GPU_PRESENT_CPU=1 SDL_RENDER_DRIVER=opengles2
# 30 FPS na velocidade do 3DS: nas cenas pesadas, o desenho de parte dos quadros é pulado (a lógica do jogo continua
# a 30), nenhum VBlank é perdido, e a geração de quadros preenche os pulados com ritmo regular.
export GPU_FRAMESKIP=1 RECOMP_VBLANK_CATCHUP=1 RECOMP_FRAMEGEN=1
# Quadros gerados muito incertos são trocados pelo quadro real mais próximo (sem distorção).
export RECOMP_FRAMEGEN_STRICT=0.055
# Geração de quadros até 32 imagens/s: com o jogo a 30 reais quase não gera (sobra CPU para os quadros reais); nas
# cenas pesadas completa até 32. 0 volta ao ritmo antigo (30/20).
export RECOMP_FG_FPS=32
# VBlank numa thread própria: um engasgo da imagem não rouba tempo do jogo (antes ele ficava mais lento).
export RECOMP_VBLANK_THREAD=1
# Listas de comandos enviadas à GPU de 6 em 6 (antes uma por lista, 12-15 por quadro): menos tempo no driver da Mali.
export GPU_SUBMIT_LISTS=6
# Render targets conferidos só quando algo os altera (não a cada quadro).
export GPU_TRUST_RT=1
# Texturas decodificadas pela CPU conferidas só quando o jogo avisa que as escreveu (não a cada quadro).
export GPU_TEX_TRUST=1
# Programas de vértices novos que o jogo usa são gravados aqui; o passo 7 do README os transforma em código nativo.
export GPU_VS_AOT_DUMP=$GAMEDIR/save/vs_aot_dump.cpp
# Analógico: ganho 2.0 e zona morta 1800 (andar devagar com pouco curso, normal a partir de ~25%).
export RECOMP_STICK_GAIN=2.0 RECOMP_STICK_DEADZONE=1800
# Proteção contra um travamento raro na fila de som do jogo (endereços do Omega Ruby EUA Rev 2: só vale para ele).
if sha1sum "$GAMEDIR/data/oras/code.bin" 2>/dev/null | grep -q "^f0a007360be0e6ea096bb0518cef52c93cf4e165"; then
  export RECOMP_LOOP_BREAK=190c80:14:0,18ec70:14:2,192d24:14:0,192d60:14:0,192d7c:14:0
fi
# Fonte do ROCKNIX com japonês e coreano (o menu do porte fala a língua das ROMs do Japão e da Coreia).
export RECOMP_EXTRA_FONTS=/usr/config/emulationstation/resources/DroidSansFallbackFull.ttf
# Idioma do jogo: o da região da ROM (Japão: japonês; Coreia: coreano; outras: inglês). Para outro, descomente:
# 1 inglês, 2 francês, 3 alemão, 4 italiano, 5 espanhol.
# export RECOMP_LANGUAGE=1

# Modo desempenho: CPU e GPU na frequência máxima enquanto o jogo roda; ao sair, volta o que estava antes.
MODO_DESEMPENHO=1
GPU_DEV=/sys/class/devfreq/fde60000.gpu
if [ "$MODO_DESEMPENHO" = 1 ]; then
  GPU_GOV_ANTES=$(cat $GPU_DEV/governor 2>/dev/null)
  CPU_GOV_ANTES=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)
  echo performance > $GPU_DEV/governor 2>/dev/null
  for c in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do echo performance > $c/scaling_governor 2>/dev/null; done
fi
restaura_modo() {
  [ "$MODO_DESEMPENHO" = 1 ] || return
  [ -n "$GPU_GOV_ANTES" ] && echo "$GPU_GOV_ANTES" > $GPU_DEV/governor 2>/dev/null
  if [ -n "$CPU_GOV_ANTES" ]; then
    for c in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do echo "$CPU_GOV_ANTES" > $c/scaling_governor 2>/dev/null; done
  fi
}
trap 'restaura_modo; restaura_teclado' EXIT
trap 'restaura_modo; restaura_teclado; kill $P 2>/dev/null; exit 0' INT TERM HUP

# O teclado virtual do ROCKNIX (wvkbd) aparece por cima da tela de baixo quando ela é tocada com o botão de função
# apertado, e não some com os sinais de esconder. O jogo não usa esse teclado (tem o próprio, na tela de baixo): ele
# fica fechado enquanto o jogo roda e volta, escondido, ao sair. Para manter o teclado do sistema: TECLADO_SISTEMA=1.
TECLADO_SISTEMA=0
TECLADO_PID=""
if [ "$TECLADO_SISTEMA" != 1 ]; then
  TECLADO_PID=$(pgrep -f "^/bin/bash /usr/bin/rocknix-touchscreen-keyboard" | head -1)
  [ -n "$TECLADO_PID" ] && kill -STOP $TECLADO_PID 2>/dev/null  # (o laço que reabre o teclado espera)
  killall wvkbd-mobintl 2>/dev/null
fi
restaura_teclado() {
  [ -n "$TECLADO_PID" ] && kill -CONT $TECLADO_PID 2>/dev/null
}

# Limite de memória: passando de 1500 MB, guarda_memoria.sh fecha só o jogo, antes de o aparelho travar.
# "Restart game" no menu: o jogo sai com o código 75 e este laço o abre de novo.
export RECOMP_RESTART_EXIT=75
while :; do
  ./oras data/oras &
  P=$!
  echo 1000 > /proc/$P/oom_score_adj
  sh ./guarda_memoria.sh $P 1500 &
  G=$!
  wait $P
  RC=$?
  kill $G 2>/dev/null
  [ "$RC" = 75 ] || break
done
