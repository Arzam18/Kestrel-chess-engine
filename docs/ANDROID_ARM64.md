# Kestrel 6.0.1 — Android ARM64 NEON

The Android build targets **AArch64 / Android Bionic / API 24** with baseline ARM64 NEON. It generates an 8-search-copy build from `src/kestrel_6_0_1_base.cpp`, so the UCI `Threads` option supports 1–8 threads. The generated build retains the Kestrel 6.0.1 search, evaluation settings and bare-king endgame fixes, and caps the Hash option at 2048 MB.

## Build in GitHub Actions

Run **Build Kestrel Android ARM64 NEON** manually. The workflow pins Android NDK r27c (`27.2.12479018`), downloads `kestrel_net_6_0_1.bin` from the official v6.0.1 release, verifies the KSTRNET4 header, builds a host reference against the 6.0.1 depth-12 benchmark (333,591 nodes), then cross-compiles the Android engine.

The resulting artifact is `Kestrel-6.0.1-Android-ARM64-NEON`. The neural-network data is embedded in the executable as `kestrel_net.bin`; no separate network file is needed in DroidFish. The 6.0.1 release notes state that its network bytes are identical to the 6.0 network, but the workflow deliberately downloads the version-matched 6.0.1 asset.

## Local build

Install Android NDK r27c and set `ANDROID_NDK_ROOT` (or `ANDROID_NDK_HOME`). Download and validate the official 6.0.1 network into the repository root as `kestrel_net.bin`:

```sh
curl -fL -o kestrel_net.bin \
  https://github.com/Alon-Berg/Kestrel-chess-engine/releases/download/v6.0.1/kestrel_net_6_0_1.bin
scripts/build-android-arm64.sh
```

The binary is named `dist/kestrel-6.0.1-android-arm64-neon`.

## SIMD and compatibility notes

- NEON is enabled with `-march=armv8-a+simd`; `-mtune=cortex-a76` changes tuning, not the supported instruction set.
- The ARM64 NEON kernels are ported from the previous 5.3 Android implementation into the 6.0.1 base source: signed-int8 feature-row / int16 scale updates, fused make/unmake accumulator deltas, Finny-cache row passes, clipped feature products, exact layer-2 integer accumulation, and fused float layer operations.
- The source keeps the scalar fallback for non-AArch64 targets and the existing AVX2 implementation unchanged. The Android artifact is baseline NEON only; it does not require or advertise DotProd instructions.
- The network is the official Kestrel 6.0.1 `KSTRNET4` file and is embedded in the executable with `.incbin`.
- The Android worker threads use the upstream explicit 8 MiB pthread stack. The 6.0.1 search logic, including its bare-king endgame fix, is retained.
- The workflow verifies the AArch64 PIE format, Android linker, 16 KiB `PT_LOAD` alignment, static C++ runtime, and expected NEON instructions. Actual phone runtime and NPS still need to be checked in DroidFish after Actions completes.
