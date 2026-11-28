# DEX 独立对照

`tools/tests/dex_oracle.mjs` 对每个输入 DEX 的全部类、继承、接口、字段、方法签名和访问标志，以及方法寄存器数、异常表、指令偏移、长度、助记符和操作数，与 dexlib2 的结构化结果逐条比较。普通指令另用 XS 汇编，并与输入 DEX 中的原始字节比较。switch payload 比较键与相对目标，array payload 比较元素宽度和有符号值。

准备 JDK 17 或更新版本，将 dexlib2 2.5.2 和 Guava 27.1-android 放在外部目录。下列命令假设从 xda 根目录执行。

```sh
export XS_OHOS_BUILD="${XS_OHOS_BUILD:-$HOME/projs/xda}"
mkdir -p "$XS_OHOS_BUILD/dex-oracle"
curl -fL https://repo.maven.apache.org/maven2/org/smali/dexlib2/2.5.2/dexlib2-2.5.2.jar \
  -o "$XS_OHOS_BUILD/dex-oracle/dexlib2-2.5.2.jar"
curl -fL https://repo.maven.apache.org/maven2/com/google/guava/guava/27.1-android/guava-27.1-android.jar \
  -o "$XS_OHOS_BUILD/dex-oracle/guava-27.1-android.jar"
node tools/tests/dex_oracle.mjs tools/tests/fixtures/dex/sample.dex
```

依赖 SHA-256 如下。运行时从 `JAVA_HOME` 或 `PATH` 选择 Java，`XS_BIN` 可指定 XS 编译器，`XDA_DEXLIB_CLASSPATH` 可指定 Java classpath。设定 `XDA_DEX_JOBS` 可并行检查多个 DEX。两个工具的逐条记录保留在外部 `dex-oracle-run.*` 目录。

| 文件 | SHA-256 |
| --- | --- |
| `dexlib2-2.5.2.jar` | `5a5c8982d8bd7d6e3bb1a0713049e3c78b719ec32b20f6b619885cec30a0dd61` |
| `guava-27.1-android.jar` | `686404f2d1d4d221911f96bd627ff60dac2226a5dfa6fb8ba517073eb97ec0ef` |

对真实 APK，先把所有 `classes*.dex` 解包到 APK 专属的外部目录，再将这些路径全部传给同一个脚本。Etar 与 AntennaPod 的发行版可从 F-Droid 取得。

[Android APK 源码语料](../../../tools/tests/ANDROID_CORPUS.md) 记录了四个固定源码版本和构建步骤。对脚本打印的某个产物目录运行对照，例如 `XDA_DEX_JOBS=4 node tools/tests/dex_oracle.mjs "$stage"/dex/classes*.dex`，其中 `stage` 为该应用的产物目录。

```sh
cd "$XS_OHOS_BUILD/dex-oracle"
curl -fL https://f-droid.org/archive/ws.xsoh.etar_48.apk -o etar.apk
curl -fL https://f-droid.org/repo/de.danoeh.antennapod_3120395.apk -o antennapod.apk
unzip -j etar.apk 'classes*.dex' -d etar
unzip -j antennapod.apk 'classes*.dex' -d antennapod
```

回到 xda 根目录执行下列命令。

```sh
node tools/tests/dex_oracle.mjs "$XS_OHOS_BUILD"/dex-oracle/etar/classes*.dex \
  "$XS_OHOS_BUILD"/dex-oracle/antennapod/classes*.dex
```

| F-Droid 发行包 | SHA-256 |
| --- | --- |
| Etar 1.0.48 | `53b9a090c2a7aba3df0c93c1d7ad6acac2cac36e679a3429517627c567806712` |
| AntennaPod 3.12.3 | `6e79f28f69cef1a8b2e4f5f88c9c3cf3c3d7c51356f01394ac23b0dc5d56a00b` |

| 已验证样本 | DEX 数 | 类 | 方法 | 异常范围 | 指令和 payload | 重汇编字节一致的指令 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| AOSP HelloActivity，源码构建 | 1 | 5 | 6 | 0 | 19 | 19 |
| AOSP LunarLander，源码构建 | 1 | 9 | 42 | 25 | 1,231 | 1,230 |
| Etar 1.0.48，源码构建 | 15 | 9,759 | 70,448 | 3,437 | 967,130 | 965,204 |
| AntennaPod 3.8.0，源码构建 | 22 | 19,138 | 128,332 | 9,797 | 1,634,602 | 1,630,646 |
| Etar 1.0.48，F-Droid 发行包 | 4 | 9,128 | 66,080 | 2,864 | 831,425 | 830,521 |
| AntennaPod 3.12.3，F-Droid 发行包 | 3 | 12,076 | 70,403 | 6,056 | 916,417 | 914,109 |

使用 `sh tools/tests/dex_debug_oracle.sh file.dex ...` 对照同一批 DEX 的参数名、行号、地址、局部变量寄存器与类型、源文件变更。脚本从 `XDA_DEX_ORACLE_DIR`（默认 `~/projs/xda/dex-oracle`）读取上文列出的 dexlib2、Guava JAR，使用 JDK 17 或更新版本。原始事件通过 `xda/obj/dex/debug` 的类型化接口读取。运行 `node tools/tests/dex_debug_test.mjs` 可独立检查事件序列和截断错误。

四份源码构建 APK 的 39 个 DEX 与 dexlib2 完整对齐 1,340,938 条调试记录。其中有 820,985 条源码位置、178,415 个具名参数、194,929 次局部变量开始、118,839 次结束和 27,770 次重新进入作用域。调试流中的源文件变更及序言、尾声事件另外由固定用例覆盖。
