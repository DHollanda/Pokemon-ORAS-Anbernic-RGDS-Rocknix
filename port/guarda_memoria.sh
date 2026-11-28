#!/bin/sh
# Guarda de memória: fecha o processo $1 se ele passar de $2 MB de RAM (verifica a cada meio segundo).
# (O kernel do ROCKNIX não tem o controlador de memória dos cgroups, então não dá para usar MemoryMax.)
P=$1
LIMITE_KB=$(( ${2:-1500} * 1024 ))
while kill -0 "$P" 2>/dev/null; do
  RSS=$(awk '/^VmRSS:/ {print $2}' "/proc/$P/status" 2>/dev/null)
  if [ -n "$RSS" ] && [ "$RSS" -gt "$LIMITE_KB" ]; then
    echo "guarda_memoria: $((RSS / 1024)) MB > limite de $((LIMITE_KB / 1024)) MB: jogo fechado" >&2
    kill -9 "$P"
    exit 1
  fi
  sleep 0.5
done
