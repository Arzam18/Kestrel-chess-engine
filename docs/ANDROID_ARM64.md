# Kestrel 5.3 — Android ARM64 NEON

The Android build targets **AArch64 / Android Bionic / API 24** with the baseline ARM64 NEON instruction set. It generates an 8-search-copy build from `src/kestrel_5_3_base.cpp`, so the UCI `Threads` option supports 1–8 threads. The 128-copy release source is not needed for typical mobile use and would increase executable size and per-process reserved state. The generated mobile build retains the Kestrel 5.3 name and caps the Hash option at 2048 MB.

## Build in GitHub Actions

Run **Build Kestrel Android ARM64 NEON** manually. The workflow pins Android NDK r27c (`27.2.12479018`), downloads the matching Kestrel 5.3 network from the v5.3 release, builds a host reference, then cross-compiles the Android engine.

The resulting artifact is `Kestrel-5.3-Android-ARM64-NEON`. The neural-network data is embedded in the executable; no separate network file is needed in DroidFish.

## Local build

Install Android NDK r27c and set `ANDROID_NDK_ROOT` (or `ANDROID_NDK_HOME`). Download the network into the repository root as `kestrel_net.bin`:

```sh
curl -fL -o kestrel_net.bin \
  https://github.com/Alon-Berg/Kestrel-chess-engine/releases/download/v5.3/kestrel_net_5_3.bin
scripts/build-android-arm64.sh
```

The binary is named `dist/kestrel-5.3-android-arm64-neon`.

## SIMD and compatibility notes

- NEON is enabled with `-march=armv8-a+simd`; `-mtune=cortex-a76` changes tuning, not the supported instruction set.
- The feature-transformer kernels vectorize the signed-int8 row / int16 scale updates, accumulator refresh and deltas. The supported `NN_L2=16`, `NN_L3=32` evaluation path also uses NEON for clipped feature products, exact four-pair integer accumulation and the fused float layers.
- The network's active data path uses signed-int8 weights with per-neuron int16 scales and int16 activations / dense-layer weights. It does not provide an appropriate signed-int8 × signed-int8 accumulation path for SDOT/UDOT, so this build intentionally does **not** require or emit DotProd instructions.
- Android worker threads use the upstream explicit 8 MiB pthread stack. The search, move generation, time management, evaluation weights, network format and UCI logic are otherwise unchanged.
- The artifact is a PIE AArch64 executable with 16 KiB `PT_LOAD` alignment and a statically linked C++ runtime. Android device runtime and NPS still need to be checked in DroidFish after Actions completes.
