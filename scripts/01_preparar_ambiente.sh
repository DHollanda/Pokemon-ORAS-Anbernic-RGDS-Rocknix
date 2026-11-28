#!/bin/sh
# Passo 1: prepara o ambiente de compilação no Ubuntu 24.04 (WSL no Windows, ou Linux x86-64 nativo).
# Instala compiladores e bibliotecas, baixa o 3dsrecomp na versão base do porte, os cabeçalhos do Vulkan e o SDL 3.
# Uso (como root): sh 01_preparar_ambiente.sh        Pasta de trabalho: $ORAS_WORK (padrão /root/oras-rgds)
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
mkdir -p "$WORK"
cd "$WORK"

export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q \
  build-essential clang-18 lld-18 llvm-18 cmake ninja-build git python3 pkg-config \
  g++-aarch64-linux-gnu gcc-aarch64-linux-gnu \
  libvulkan-dev vulkan-tools glslang-tools spirv-tools mesa-vulkan-drivers \
  libshaderc-dev libegl-dev libgles-dev libgl-dev \
  libfreetype-dev libharfbuzz-dev libfontconfig-dev libcurl4-openssl-dev zlib1g-dev \
  libx11-dev libxext-dev libxrandr-dev libxcursor-dev libxi-dev libxss-dev libxfixes-dev libxtst-dev \
  libwayland-dev libxkbcommon-dev wayland-protocols libdecor-0-dev libdrm-dev libgbm-dev \
  libasound2-dev libpulse-dev libpipewire-0.3-dev libudev-dev libdbus-1-dev libibus-1.0-dev \
  rsync curl wget unzip openssh-client file
update-alternatives --install /usr/bin/clang clang /usr/bin/clang-18 100
update-alternatives --install /usr/bin/clang++ clang++ /usr/bin/clang++-18 100
update-alternatives --install /usr/bin/ld.lld ld.lld /usr/bin/ld.lld-18 100

# 3dsrecomp na versão em que o patch se baseia
if [ ! -d 3dsrecomp ]; then
  git clone https://github.com/nathsou/3dsrecomp.git 3dsrecomp
fi
(cd 3dsrecomp && git config core.autocrlf false && git checkout -q 1649de2 && (git switch -c rgds-port 2>/dev/null || git switch rgds-port))

# cabeçalhos do Vulkan 1.4 (os do Ubuntu são antigos demais)
[ -d Vulkan-Headers ] || git clone -q --depth 1 --branch v1.4.369 https://github.com/KhronosGroup/Vulkan-Headers.git
cmake -S Vulkan-Headers -B Vulkan-Headers/build -G Ninja >/dev/null
cmake --install Vulkan-Headers/build --prefix /usr/local >/dev/null

# SDL 3.4 (para a versão de PC e os cabeçalhos da versão do RG DS)
[ -d sdl-src ] || git clone -q --depth 1 --branch release-3.4.8 https://github.com/libsdl-org/SDL.git sdl-src
cmake -S sdl-src -B sdl-src/build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
  -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF >/dev/null
ninja -C sdl-src/build >/dev/null
cmake --install sdl-src/build >/dev/null
ldconfig 2>/dev/null || true
echo "Ambiente pronto em $WORK"
