#!/bin/sh
# Passo 2: aplica o patch do porte (adaptações para a Mali-G52, duas telas, otimizações, geração de quadros) ao
# 3dsrecomp. Uso: sh 02_aplicar_patch.sh
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
REPO=$(cd "$(dirname "$0")/.." && pwd)
cd "$WORK/3dsrecomp"
if git apply --check "$REPO/patch/rgds-port.patch" 2>/dev/null; then
  git apply "$REPO/patch/rgds-port.patch"
  echo "Patch aplicado."
elif git apply --reverse --check "$REPO/patch/rgds-port.patch" 2>/dev/null; then
  echo "O patch já estava aplicado."
else
  echo "O patch não se aplica: confira se o 3dsrecomp está no commit 1649de2 sem outras mudanças."
  exit 1
fi
