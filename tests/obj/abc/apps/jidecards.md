# JideCards large ABC acceptance

JideCards is a native ArkTS flashcard application. The pinned repository contains 361 `.ets` files under `entry/src/main` and 14 under `tools/vendor/jide-foundation`. The build takes its foundation HAR from the separately pinned foundation checkout. The local build compiled the application and its pinned foundation library with DevEco Command Line Tools Ets SDK `26.0.0.105`. The unsigned HAP reused native core and sandbox libraries from the project's checksum-verified release. Tests analyzed the packaged bytecode without installing the HAP.

| Input | Pin | SHA-256 of the downloaded input |
| --- | --- | --- |
| [JideCards source archive](https://codeload.github.com/wuweiyouzuoju/jidecards-anki-harmonyos/tar.gz/1bacd2693a1da3d2b32a41f3de95f5a133f73db1) | `1bacd2693a1da3d2b32a41f3de95f5a133f73db1` | `124dc1f87d90f3a4e1b9ee2853f727c9d2ecfd3f2fb0480ccef28476d6f50d41` |
| [Foundation source archive](https://codeload.github.com/wuweiyouzuoju/jide-foundation/tar.gz/a265b67bf0bbb86f824b2409e4b02053da48120b) | `a265b67bf0bbb86f824b2409e4b02053da48120b` | `6da01c481d388f84220677a93cf12d55ef17e02a95944c9c42080680b5782908` |
| [JideCards native library source HAP](https://github.com/wuweiyouzuoju/jidecards-anki-harmonyos/releases/download/v26.11.09.9/jidecards-v26.11.09.9-signed.hap) | `v26.11.09.9` | `56b70f157305b227517f18117756da0423ad9cbab3259d9e50245011ae39b0f7` |

The release HAP checksum matches the upstream checksum file. That HAP ships ABC `13.0.1.0`. Both ABCs in this acceptance are newly compiled as `24.0.0.0`. [Upstream release checksums](https://github.com/wuweiyouzuoju/jidecards-anki-harmonyos/releases/download/v26.11.09.9/SHA256SUMS.txt)

## Build recipe

1. Extract the source archives into sibling directories named `jidecards-source` and `记得系列基础` under an external work directory. The application uses the second path for its local foundation HAR dependency. Configure `DEVECO_SDK_HOME` and `COMMAND_LINE_TOOL_PATH` for the installed CLT, with its `node/bin`, `ohpm/bin` and `hvigor/bin` on `PATH`.
2. Run the foundation's `npm run build:harmony` with `TMPDIR` set to a new ASCII-named external directory. The upstream script expects `DEVECO_STUDIO_HOME/sdk`, `DEVECO_STUDIO_HOME/tools/ohpm` and `DEVECO_STUDIO_HOME/tools/hvigor`. When using CLT, create those links to the corresponding CLT directories in an external shim. The upstream smoke HAP reaches the CLT Clang warning `-Wfloat-to-int-overflow`, promoted to an error by its `-Werror` setting. In the generated `jide-foundation-smoke-*` project, add `-Wno-error=float-to-int-overflow` after `-Werror` in `shared/src/main/cpp/CMakeLists.txt`. Run `hvigorw assembleHar --mode module -p product=default -p module=jide_foundation@default --no-daemon` from that generated project, then copy `shared/build/default/outputs/default/jide_foundation.har` to `记得系列基础/.local/packages/jide_foundation.har`. This changes the warning severity for that build and leaves the foundation source intact.
3. In the application copy, empty `app.signingConfigs` and remove `signingConfig` from each product. Set `compatibleSdkVersion` to `6.1.1(24)` while leaving `targetSdkVersion` at `26.0.0`. Remove `buildOption.externalNativeOptions` from `entry/build-profile.json5`. For each of `arm64-v8a` and `x86_64`, extract `libagent_sandbox.so`, `libjidecards.so`, and `libc++_shared.so` from the release HAP's `libs/<ABI>/` into the application's `entry/libs/<ABI>/`. The foundation's graphics library comes from the rebuilt HAR.
4. From the application copy, run the following commands. The unsigned HAP is `entry/build/default/outputs/default/entry-default-unsigned.hap`.

   ```sh
   export NODE_OPTIONS="--max-old-space-size=8192 --require=$PWD/tools/sdk26-syscap-compat.cjs"
   ohpm install --all
   hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=debug --no-daemon
   ```

## Artifacts and checks

The HAP is 271,738,950 bytes with SHA-256 `74e983216c3f9116ed726a263112c19c8d05b51bc272a40a4c5a9197c791ca6c`. The packaged ABC hashes equal the corresponding compiler outputs in `entry/build/default/intermediates/loader_out/default/ets`.

| Entry | Bytes | SHA-256 |
| --- | ---: | --- |
| `ets/modules.abc` | 21,605,372 | `3b6f616d0ed9998d5142fdedf91f1cda6bb0189a6fa5b86bef452415a819e62d` |
| `ets/widgets.abc` | 132,756 | `3fbe8f0b24416d17e98187b791228204d864c3eb54efa8b6a32575bfcc078786` |

Extract each entry with `unzip -p`, generate the independent disassembly with `ark_disasm --verbose`, and send its original ABC bytes to `xs/tests/arkts_semantics.xs` and `xs/tests/arkts_metadata.xs` on standard input. Compare each projection to the official PA using `node tools/tests/arkts_semantics.mjs official.pa xda.tsv` and `node tools/tests/arkts_metadata.mjs official.pa xda.metadata.tsv`. Keep projections and SDK disassembly outside the repository. The main official PA occupies approximately 344 MiB, so both comparators accept files and read assembly in chunks.

For debug tables, send the same ABC to `xs/tests/ark_debug_rows.xs` and run `node tools/tests/arkts_debug.mjs official.pa xda.debug.tsv`. The comparison checks ordered line and column positions, local register and lifetime ranges, and the names and types shown by the SDK. It decodes the SDK's unsigned display of negative positions as signed integers.

| Metadata | Main module | Widgets |
| --- | ---: | ---: |
| Records | 1,069 | 14 |
| Fields | 6,361 | 31 |
| Methods | 55,538 | 292 |
| Class definitions | 1,166 | 3 |
| Constructor and callable member roles | 28,880 | 74 |
| Module records | 1,059 | 4 |
| Module requests | 5,473 | 2 |
| Module bindings | 10,995 | 35 |

Both metadata and instruction comparisons passed.

| Instruction comparison | Main module | Widgets |
| --- | ---: | ---: |
| Methods | 55,538 | 292 |
| Instructions | 2,628,266 | 16,541 |
| Operands | 3,688,489 | 24,849 |
| Branches | 91,082 | 277 |
| References | 592,175 | 4,451 |
| Exception handlers | 6,450 | 5 |

Both debug table comparisons passed.

| Debug table | Main module | Widgets |
| --- | ---: | ---: |
| Methods checked | 55,538 | 292 |
| Line positions | 440,084 | 2,633 |
| Column positions | 1,035,370 | 7,305 |
| Local variable entries | 185,128 | 1,339 |
