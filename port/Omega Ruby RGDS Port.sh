#!/bin/bash
# Pokémon Omega Ruby: porte nativo (3dsrecomp) para o Anbernic RG DS com ROCKNIX.
# Arquivos em /storage/roms/ports/omega-ruby-rgds/. No jogo, Select + Start abre o menu do porte (saves, gráficos, sair).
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
SAVE="$GAMEDIR/save/000400000011c400"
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
# Imagens para as telas pela CPU, mostradas com o OpenGL ES do SDL (o caminho Vulkan direto falha na Mali).
export GPU_PRESENT_CPU=1 SDL_RENDER_DRIVER=opengles2
# 30 FPS na velocidade do 3DS: nas cenas pesadas, o desenho de parte dos quadros é pulado (a lógica do jogo continua
# a 30), nenhum VBlank é perdido, e a geração de quadros preenche os pulados com ritmo regular.
export GPU_FRAMESKIP=1 RECOMP_VBLANK_CATCHUP=1 RECOMP_FRAMEGEN=1
# Quadros gerados muito incertos são trocados pelo quadro real mais próximo (sem distorção).
export RECOMP_FRAMEGEN_STRICT=0.055
# Render targets conferidos só quando algo os altera (não a cada quadro).
export GPU_TRUST_RT=1
# Programas de vértices novos que o jogo usa são gravados aqui; o passo 7 do README os transforma em código nativo.
export GPU_VS_AOT_DUMP=$GAMEDIR/save/vs_aot_dump.cpp
# Analógico: ganho 2.0 e zona morta 1800 (andar devagar com pouco curso, normal a partir de ~25%).
export RECOMP_STICK_GAIN=2.0 RECOMP_STICK_DEADZONE=1800
# Proteção contra um travamento raro na fila de som do jogo (endereços do Omega Ruby EUA Rev 2: apague a linha para
# outras versões).
export RECOMP_LOOP_BREAK=190c80:14:0,18ec70:14:2,192d24:14:0,192d60:14:0,192d7c:14:0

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
./oras data/oras &
P=$!
echo 1000 > /proc/$P/oom_score_adj
sh ./guarda_memoria.sh $P 1500 &
wait $P
