# DevEco whole-application ABC tests

From the repository root, run `node tools/tests/arkts_applications.mjs`. Pass application IDs after the script name to run a subset, such as `node tools/tests/arkts_applications.mjs chatcube`. The runner fetches each pinned GitHub commit, builds each application with `devecocli build` in debug mode, extracts `ets/modules.abc` from the produced unsigned HAP and checks it against Hvigor's intermediate. It runs the SDK's verbose `ark_disasm` and the XS projections on the same packaged ABC.

The checkout, HAP, ABC, disassembly, XS projections and report are stored in a fresh `arkts-applications.*` directory under `${XS_OHOS_BUILD:-$HOME/projs/xda}/tests`. Use `XDA_DEVECO_CLI` to select the DevEco CLI executable, `COMMAND_LINE_TOOL_PATH` to select its DevEco installation, and `XS_BIN` to select the XS executable. `XDA_DEVECO_SDK` can point the disassembler lookup directly to the installation's `sdk/default/openharmony` directory. The tested toolchain is DevEco CLI 1.3.10 and SDK 26.0.0.105.

| Application | Pinned `.ets` and `.ts` files in `src/main` | Build adjustment | License |
| --- | ---: | --- | --- |
| Weather App | 7 | Compatibility SDK retargeted to API 24 | [MIT](https://github.com/Explore-In-HMOS/weather-app/blob/febdb63aa0170278ad4d858a54648b04944fd6dd/LICENSE) |
| App Usage Analyzer | 20 | Upstream API 24 profile | [MIT](https://github.com/1322208983/harmonyos-arkts-demo/blob/9aaaa87f0da4769967476517559556db4bbbdf89/LICENSE) |
| Focus Timer | 39 | Compatibility and target SDK retargeted to API 24 | [MIT](https://github.com/Explore-In-HMOS/focus-timer/blob/a85cf40d86cadad7b4e1e93e88fce3a56c183fce/LICENSE) |
| HarmonyOS Games | 15 | Compatibility SDK retargeted to API 24 | [MIT](https://github.com/dividez/harmonyos-games/blob/78482622646cb5294d06c0aab1571f31b308b24c/LICENSE) |
| LinuxDo Harmony | 65 | Upstream API 26 profile template copied into place | [Apache-2.0](https://github.com/xyuuii/linuxdo-harmony/blob/3525d86a8911adfe31bf723de3801abb6b046e33/LICENSE) |
| ChatCube | 258 | Upstream profile template copied into place, configured unsigned, and retargeted to API 24 | [MIT](https://github.com/LongLiveY96/chatcube/blob/fd729d0f5c607763adc8ce054ad29171c66c78dc/LICENSE) |
| Qingye Reader | 313 | Public commit with in-tree source engine and QuickJS. Disabled signing, set compatibility to API 24, and removed the unsupported `app.capabilities` build-profile setting | [GPL-3.0](https://github.com/wip3l/qingye-reader/blob/31c847e3eee033b1ec368dae4e1c93ccd4dd7c27/LICENSE) |
| Lnga Harmony | 365 | Upstream API 26 profile, configured unsigned | [GPL-2.0](https://github.com/apap6628114/lnga_harmony/blob/8212695bc8b77a7ee84a82582afab7bbfe73b8ed/LICENSE) |
| Linys Browser NEXT | 208 | Built the `home` module unsigned with compatibility and target SDK retargeted to API 24 | [MIT](https://github.com/awaLiny2333/LinysBrowser_NEXT/blob/cc841ac62543e876989cf62cef668b54e7276e9d/LICENSE) |
| Jingmo | 197 | Built the `default` product module with its linked source modules, configured unsigned and retargeted to API 24 | [MIT](https://github.com/hefengbao/jingmo-for-HarmonyOS/blob/a208f3fdc95c0914749072e811301b9dfd6678d6/LICENSE) |

The Games application links its two local HAR modules, `basic` and `number`, into the HAP's ABC. The runner checks that the compiled package includes records from both. Qingye Reader builds QuickJS from the pinned repository and the runner checks for the compiled shared library in the packaged HAP for both target architectures. Retargeting edits only the checked-out build profile and selects ABC 24.0.0.0 for the current XDA ISA. The runner verifies production source paths are unchanged and excludes package cache directories when counting them. Application sources and packages stay in the external checkout.

| Application | Compiled methods | Instructions | Classes | Module tables |
| --- | ---: | ---: | ---: | ---: |
| Weather App | 225 | 13,206 | 7 | 8 |
| App Usage Analyzer | 682 | 36,220 | 19 | 20 |
| Focus Timer | 1,045 | 50,483 | 33 | 38 |
| HarmonyOS Games | 338 | 13,881 | 16 | 17 |
| LinuxDo Harmony | 4,076 | 271,085 | 59 | 66 |
| ChatCube | 14,480 | 868,050 | 351 | 261 |
| Qingye Reader | 25,297 | 1,822,482 | 715 | 312 |
| Lnga Harmony | 13,163 | 808,215 | 515 | 357 |
| Linys Browser NEXT | 8,004 | 376,150 | 177 | 207 |
| Jingmo | 6,759 | 311,332 | 337 | 220 |
| Total | 74,069 | 4,571,104 | 2,229 | 1,506 |

For each run, `summary.json` records separate instruction and metadata counts alongside HAP, ABC and disassembly hashes.
Linys embeds the build time, so its ABC hash can vary across builds. Both oracles use the ABC extracted from the same HAP.

[The JideCards build recipe](jidecards.md) records its pinned native dependencies and application-specific setup.
