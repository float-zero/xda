# Android APK 源码语料

[android_corpus.sh](android_corpus.sh) 固定 GitHub 源码提交，在 `~/projs/xda/android-corpus`
编译 Android 应用，验证 APK 签名和 ZIP 完整性，再提取所有 `classes*.dex`。脚本打印每个应用
的产物目录，目录中的 `SHA256SUMS` 可用 `sha256sum -c SHA256SUMS` 检查。签名密钥和构建时间
会影响 APK 哈希，各次构建应分别记录摘要。

| 应用 | 源码版本 | 构建 |
| --- | --- | --- |
| HelloActivity、LunarLander | [AOSP android-8.1.0_r1](https://github.com/aosp-mirror/platform_development/tree/c4167ea685b16da5d77d1b13cd454ab93ca1d5b8/samples) | 全部应用资源和 Java 源码，SDK 35.0.0 AAPT2、D8、zipalign、apksigner，minSdk 23 |
| Etar Calendar | [v1.0.48](https://github.com/Etar-Group/Etar-Calendar/tree/77a9e422273d0e6f12cc9b74a3e4087a9ccbbd92) | Gradle 8.10，先执行 `aarGen` 再执行 `:app:assembleDebug`，子模块固定在父仓库 gitlink |
| AntennaPod | [3.8.0](https://github.com/AntennaPod/AntennaPod/tree/f68387199c569197346f50fc2e6ab832d7c781d4) | Gradle 8.10.2，`:app:assembleFreeDebug` |

在具备 Android SDK 宿主工具的环境中，设置 `JAVA_HOME` 和 `ANDROID_HOME` 后运行。SDK
需安装 Android 平台 35、Build Tools 34.0.0 和 35.0.0，Etar 的外部库还需要平台 33。

```sh
sh tools/tests/android_corpus.sh
sh tools/tests/android_corpus.sh HelloActivity AntennaPod
```

无参数时构建表中全部应用，传项目名时只构建指定项目。可用 `XDA_ANDROID_CORPUS_ROOT`
指定其他仓库外路径。AOSP 小样本保留 D8 的输入，`classes/` 包含 `javac` 生成的
class 文件，`dex/` 包含最终 APK 中提取的 DEX。

## OHOS ARM64 宿主

原生 Java 使用 Harmonybrew OpenJDK 21，例如 `JAVA_HOME=$HOME/.harmonybrew/opt/openjdk@21/libexec`。
Google 的 SDK Linux Build Tools 为 x86-64。本机使用 Harmonybrew 的 `qemu-x86_64`
和解包在仓库外的 Debian 12 amd64 glibc、zlib、libgcc、libstdc++ 运行 AAPT2 和 zipalign。
手工安装 SDK 时，平台包和 Build Tools 压缩包需分别解包到 `platforms/android-{33,35}`
和 `build-tools/{34.0.0,35.0.0}`。本次使用的 SDK 包为
[`platform-33-ext3_r03.zip`](https://dl.google.com/android/repository/platform-33-ext3_r03.zip)、
[`platform-35_r02.zip`](https://dl.google.com/android/repository/platform-35_r02.zip)、
[`build-tools_r34-linux.zip`](https://dl.google.com/android/repository/build-tools_r34-linux.zip) 和
[`build-tools_r35_linux.zip`](https://dl.google.com/android/repository/build-tools_r35_linux.zip)。

例如在外部工具链目录创建以下脚本，分别保存为 `aapt2` 和 `zipalign`。设置
`XDA_ANDROID_AAPT2` 和 `XDA_ANDROID_ZIPALIGN` 为对应可执行脚本绝对路径，
`XDA_ANDROID_GLIBC_AMD64` 为解包后的 `lib/x86_64-linux-gnu` 目录。

```sh
#!/bin/sh
set -eu
lib=${XDA_ANDROID_GLIBC_AMD64:?Set XDA_ANDROID_GLIBC_AMD64}
exec qemu-x86_64 -E "LD_LIBRARY_PATH=$lib" "$lib/ld-linux-x86-64.so.2" \
    "$ANDROID_HOME/build-tools/35.0.0/${0##*/}" "$@"
```

当前 OHOS shell 启动 Gradle 包装脚本时会传入带引号的 JVM 参数。可提前将桌面 Gradle
分发包解压到仓库外，使用以下可执行脚本作为 `XDA_ANDROID_GRADLE`。将
`XDA_ANDROID_GRADLE_DIST` 设置为解压目录的父目录，脚本按项目 wrapper 配置选择版本。
Kotlin Gradle 插件的宿主识别使用 `-Dos.name=Linux`。

```sh
#!/bin/sh
set -eu
version=$(sed -n 's|^distributionUrl=.*gradle-\([0-9.]*\)-bin\.zip$|\1|p' \
    gradle/wrapper/gradle-wrapper.properties)
test -n "$version"
distribution=${XDA_ANDROID_GRADLE_DIST:?Set XDA_ANDROID_GRADLE_DIST}
exec "$JAVA_HOME/bin/java" -cp "$distribution/gradle-$version/lib/gradle-launcher-$version.jar" \
    org.gradle.launcher.GradleMain -Dos.name=Linux "$@"
```

Etar 的 `aarGen` 会启动嵌套 Gradle 构建。将下列属性写入专用 Gradle 缓存下的
`gradle.properties`，使嵌套构建也使用 AAPT2 包装脚本。专用缓存默认是
`~/projs/xda/android-corpus/gradle-cache`，可通过 `XDA_ANDROID_GRADLE_CACHE` 指定。

```properties
android.aapt2FromMavenOverride=/absolute/path/to/aapt2
```

## 本机实测

2026-11-28 在 OHOS ARM64 上从源码构建了以下四个 APK。签名和 ZIP 校验均通过，Android
SDK 35.0.0 的 `dexdump -c` 验证了全部 39 个 DEX 的校验和。

| 应用 | APK 字节数 | DEX 文件数 | DEX 总字节数 | DEX class_def 总数 |
| --- | ---: | ---: | ---: | ---: |
| HelloActivity | 12,790 | 1 | 2,152 | 5 |
| LunarLander | 123,841 | 1 | 16,528 | 9 |
| Etar | 9,772,907 | 15 | 15,265,516 | 9,759 |
| AntennaPod | 19,561,897 | 22 | 27,919,292 | 19,138 |

这次构建的 APK、从 APK 提取的 `dex-from-apk/` 和 `SHA256SUMS` 位于
`~/projs/xda/android-corpus/out/<应用名>/`。
