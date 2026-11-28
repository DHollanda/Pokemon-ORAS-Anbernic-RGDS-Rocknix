#!/bin/sh
# Passo 4: monta o "sysroot" para a compilação cruzada: as bibliotecas ARM64 copiadas do próprio RG DS (pelo SSH) +
# os cabeçalhos do PC + a libshaderc ARM64 oficial do Ubuntu, e o arquivo de toolchain do clang para o Cortex-A55.
# Uso: sh 04_preparar_rgds.sh <IP do RG DS>      (precisa da chave SSH: veja o README)
set -e
WORK=${ORAS_WORK:-/root/oras-rgds}
IP=$1
[ -n "$IP" ] || { echo "uso: sh 04_preparar_rgds.sh <IP do RG DS>"; exit 1; }
K="-o BatchMode=yes -o StrictHostKeyChecking=accept-new"
S=$WORK/sysroot-rgds
mkdir -p "$S/lib/pkgconfig" "$S/lib/cmake/SDL3" "$S/include" "$WORK/porte/lib"

# 1) bibliotecas do aparelho
for l in libSDL3.so.0 libcurl.so.4 libvulkan.so.1 libfreetype.so.6 libharfbuzz.so.0 libfontconfig.so.1; do
  ssh $K root@$IP "cat \$(readlink -f /usr/lib/$l)" > "$S/lib/$l"
  ln -sf $l "$S/lib/${l%%.so*}.so"
done
# 2) libshaderc ARM64 (Ubuntu 24.04): vai junto com o porte para o aparelho
if [ ! -f "$WORK/porte/lib/libshaderc.so.1" ]; then
  T=$(mktemp -d)
  wget -q -O "$T/s.deb" http://ports.ubuntu.com/pool/universe/s/shaderc/libshaderc1_2023.8-1build1_arm64.deb
  dpkg-deb -x "$T/s.deb" "$T/x"
  cp "$(find "$T/x" -name 'libshaderc.so.1*' -type f | head -1)" "$WORK/porte/lib/libshaderc.so.1"
  rm -rf "$T"
fi
cp "$WORK/porte/lib/libshaderc.so.1" "$S/lib/"
ln -sf libshaderc.so.1 "$S/lib/libshaderc.so"
file "$S/lib/libSDL3.so.0" | cut -c1-90

# 3) cabeçalhos
cp -r /usr/local/include/SDL3 /usr/local/include/vulkan /usr/local/include/vk_video "$S/include/"
cp -r /usr/include/freetype2 /usr/include/harfbuzz /usr/include/fontconfig /usr/include/shaderc "$S/include/"
cp -r /usr/include/x86_64-linux-gnu/curl "$S/include/"

# 4) pkg-config e configuração do SDL3 apontando para o sysroot
pc() { printf 'Name: %s\nDescription: %s\nVersion: %s\nCflags: %s\nLibs: -L%s/lib %s\n' "$1" "$1" "$2" "$3" "$S" "$4" > "$S/lib/pkgconfig/$1.pc"; }
pc freetype2 26.0 "-I$S/include/freetype2" "-lfreetype"
pc harfbuzz 10.0 "-I$S/include/harfbuzz" "-lharfbuzz"
pc fontconfig 2.15 "-I$S/include" "-lfontconfig"
pc shaderc 2023.8 "-I$S/include" "-lshaderc"
cat > "$S/lib/cmake/SDL3/SDL3Config.cmake" <<EOF
if(NOT TARGET SDL3::SDL3)
  add_library(SDL3::SDL3 SHARED IMPORTED)
  set_target_properties(SDL3::SDL3 PROPERTIES IMPORTED_LOCATION "$S/lib/libSDL3.so.0" INTERFACE_INCLUDE_DIRECTORIES "$S/include")
endif()
set(SDL3_FOUND TRUE)
EOF
printf 'set(PACKAGE_VERSION 3.4.8)\nset(PACKAGE_VERSION_COMPATIBLE TRUE)\n' > "$S/lib/cmake/SDL3/SDL3ConfigVersion.cmake"

# 5) toolchain do clang para o RG DS (RK3568, Cortex-A55)
cat > "$S/toolchain.cmake" <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_C_COMPILER clang)
set(CMAKE_CXX_COMPILER clang++)
set(CMAKE_C_COMPILER_TARGET aarch64-linux-gnu)
set(CMAKE_CXX_COMPILER_TARGET aarch64-linux-gnu)
set(CMAKE_C_FLAGS_INIT "-mcpu=cortex-a55")
set(CMAKE_CXX_FLAGS_INIT "-mcpu=cortex-a55")
set(_L "-fuse-ld=lld -L$S/lib -Wl,-rpath-link,$S/lib -Wl,--allow-shlib-undefined")
set(CMAKE_EXE_LINKER_FLAGS_INIT "\${_L}")
set(CMAKE_SHARED_LINKER_FLAGS_INIT "\${_L}")
set(CMAKE_FIND_ROOT_PATH $S /usr/aarch64-linux-gnu)
set(CMAKE_PREFIX_PATH $S)
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
set(ENV{PKG_CONFIG_LIBDIR} $S/lib/pkgconfig)
set(ENV{PKG_CONFIG_PATH} "")
set(ENV{PKG_CONFIG_SYSROOT_DIR} "")
EOF
echo "Sysroot do RG DS pronto em $S"
