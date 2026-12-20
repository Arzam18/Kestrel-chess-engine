#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NDK="${ANDROID_NDK_ROOT:-${ANDROID_NDK_HOME:-}}"
API="${ANDROID_API:-24}"
OUT="${1:-$ROOT/dist/kestrel-6.0.1-android-arm64-neon}"
if [[ "$OUT" != /* ]]; then OUT="$ROOT/$OUT"; fi

if [[ -z "$NDK" || ! -d "$NDK/toolchains/llvm/prebuilt/linux-x86_64" ]]; then
  echo "Set ANDROID_NDK_ROOT or ANDROID_NDK_HOME to an Android NDK installation." >&2
  exit 2
fi
if [[ ! -s "$ROOT/kestrel_net.bin" ]]; then
  echo "Missing kestrel_net.bin. Download the Kestrel 6.0.1 release network into the repository root first." >&2
  exit 2
fi

TOOLCHAIN="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin"
CXX="$TOOLCHAIN/aarch64-linux-android${API}-clang++"
if [[ ! -x "$CXX" ]]; then
  echo "Android compiler not found: $CXX" >&2
  exit 2
fi

mkdir -p "$(dirname "$OUT")" "$ROOT/build"
cd "$ROOT"   # The source embeds kestrel_net.bin with assembler .incbin relative to cwd.
python3 scripts/make_threads.py 8 build/kestrel_6_0_1_android.cpp \
  --src src/kestrel_6_0_1_base.cpp \
  --id-name "Kestrel 6.0.1 Android" \
  --hash-max 2048
"$CXX" \
  -std=c++17 -O3 -DNDEBUG \
  -march=armv8-a+simd -mtune=cortex-a76 \
  -fPIE -pthread \
  -Wl,-z,max-page-size=16384 \
  -Wl,-z,relro -Wl,-z,now \
  -static-libstdc++ \
  -o "$OUT" build/kestrel_6_0_1_android.cpp

chmod 755 "$OUT"
echo "Built: $OUT"
