# Class archives from upstream Java projects

Run the JAR comparison with OpenJDK 21 and the XS compiler from the repository's
build instructions. Set `JAVA_HOME` if the JDK binaries are outside `PATH`.

```sh
node tools/tests/class_archive_oracle.mjs path/to/project.jar path/to/distribution/lib/*.jar
```

The runner reads every `.class` entry directly from the JAR, including
multi-release entries and module descriptors. It can also read loose Class
files recursively from an exploded distribution directory. It reports
resource-only inputs and requires at least one Class entry overall. It uses the OpenJDK
`jdk.jdeps` ClassFile and Instruction APIs used by `javap` to independently
read and decode the same bytes. It compares these values in archive order.

- Class name, superclass, major and minor version, flags, constant-pool count
  and interfaces.
- Field and method names, descriptors and flags, and attribute names and
  lengths at class, member and Code scope. xda must also accept the structural
  attribute tree.
- Code presence, max stack and locals, code length, and every exception-table
  entry with its protected range, handler offset and catch-type index.
- Source file names, per-method source line rows, and local variable names
  with slot indexes, descriptors or generic signatures, and half-open byte ranges.
- Every instruction's offset, length, opcode, mnemonic and numeric operands.
  This includes constant-pool indexes, branch targets, and switch keys and
  destinations. xda must resolve referenced constants successfully.

Constant-pool comparisons cover the pool size and instruction reference
indexes. Successful xda resolution exercises the referenced entries and
produces symbolic operand comments. Nested attribute payloads are exercised
by xda's structural parser, with source and debug rows checked through the typed
`ClassDebug` API. Assembly has a separate test path in
[README.md](README.md). Run data and compiler output stay outside the
repository under `XS_OHOS_BUILD` or `~/projs/xda`.

## Source builds

The archives below were built from GitHub source tags. The optional
compile-time dependency JARs came from Maven Central.

| GitHub source tag | Source lock | Build used for the JAR |
| --- | --- | --- |
| [picocli v4.7.6](https://github.com/remkop/picocli/tree/v4.7.6) | `55c60d52f9ff6b6c57821c101eff423297e532b0c6e734049c9173299089b71e` | OpenJDK 17.0.19 `javac -g --release 8` on `src/main/java/picocli/CommandLine.java`, then `jar cf` |
| [jsoup 1.18.3](https://github.com/jhy/jsoup/tree/jsoup-1.18.3) | `14ec068abc15d412065d27547c0ff9e018ab9ab08a3aa36b1e9d258e739193de` | OpenJDK 21.0.13.1 `javac -encoding UTF-8 -g --release 8` on all `src/main/java` sources with `org.jspecify:jspecify:1.0.0`, then `jar cf` |
| [H2 2.3.232](https://github.com/h2database/h2database/tree/version-2.3.232) | `ef4ae7752f7474341a5f6f6bce05fcc7d1d780b192f8a59bd6644a8e0915f22b` | OpenJDK 21.0.13.1, upstream `cd h2 && sh build.sh jar`, with the build's dependency versions pre-fetched into `h2/ext` |
| [Apache Ant 1.10.15](https://github.com/apache/ant/tree/rel/1.10.15) | Git `92fe5ca29625d30b98704806d6379fe9acb001e3` | OpenJDK 21.0.13.1, upstream `sh build.sh -Ddist.dir=<output> dist-lite` |
| [Apache Tomcat 10.1.34](https://github.com/apache/tomcat/tree/10.1.34) | Git `acf7da1801a4751b282a70ced24b73c1046db831` | OpenJDK 21.0.13.1 and Ant 1.10.15, upstream Ant build producing `output/build` |

The H2 build produced `h2/bin/h2-2.3.232.jar`, including its Java 21
multi-release entry. H2 Shell was run from that JAR against an in-memory
database and returned `42` for `SELECT 6*7`. The Class comparison covered
367 `tableswitch`, 234 `lookupswitch`, 10 `wide.iinc`, 4,064
`invokeinterface` and 1,291 `invokedynamic` instructions from that build.

## Comparison results

OpenJDK 21.0.13.1 matched xda across every listed method and instruction.

| Build input | Class files | Methods | With Code | Instructions | Code bytes |
| --- | ---: | ---: | ---: | ---: | ---: |
| picocli JAR | 216 | 2,489 | 2,308 | 46,285 | 96,497 |
| jsoup JAR | 279 | 2,245 | 2,120 | 44,480 | 91,902 |
| H2 distribution JAR | 1,044 | 13,474 | 12,955 | 372,649 | 770,070 |
| Apache Ant 1.10.15 `dist-lite` | 1,283 | 12,142 | 11,873 | 260,858 | 533,983 |
| Apache Tomcat 10.1.34 distribution | 4,332 | 46,786 | 43,329 | 1,301,878 | 2,677,261 |
| AOSP HelloActivity javac directory | 5 | 6 | 6 | 28 | 47 |
| AOSP LunarLander javac directory | 9 | 42 | 42 | 1,911 | 3,557 |
| AntennaPod Gradle javac directories | 858 | 6,289 | 6,117 | 136,350 | 288,658 |
| Etar application javac and Kotlin directories | 486 | 3,185 | 3,123 | 112,004 | 232,226 |

Ant's distribution `lib` contains 26 JARs. Nine contain Class entries and
17 contain resources only. The Tomcat comparison covers all 40 distribution
JARs under `bin`, `lib`, and the examples web app, plus the examples' 94 loose
Class files. Thirty-one JARs contain Class entries, including bundled
dependencies.

```sh
dist="$HOME/projs/xda/jvm-host/tomcat/output/build"
node tools/tests/class_archive_oracle.mjs "$dist"/bin/*.jar "$dist"/lib/*.jar \
  "$dist"/webapps/examples/WEB-INF/lib/*.jar "$dist/webapps/examples/WEB-INF/classes"
```

| Build input | Source files | Line rows | Local descriptors | Local signatures |
| --- | ---: | ---: | ---: | ---: |
| picocli JAR | 216 | 7,784 | 5,440 | 664 |
| jsoup JAR | 279 | 9,761 | 4,942 | 236 |
| H2 distribution JAR | 1,044 | 86,964 | 2 | 0 |
| Apache Ant `dist-lite` | 1,283 | 62,622 | 29,245 | 1,017 |
| Apache Tomcat distribution | 4,309 | 311,549 | 129,320 | 6,976 |
| AOSP HelloActivity javac directory | 5 | 9 | 0 | 0 |
| AOSP LunarLander javac directory | 9 | 386 | 0 | 0 |
| AntennaPod Gradle javac directories | 858 | 32,879 | 16,042 | 705 |
| Etar application javac and Kotlin directories | 486 | 26,408 | 10,954 | 250 |

The Android directories are compiler outputs from the corresponding APK
builds before DEX conversion. The AOSP samples are from Android Development
commit `c4167ea685b16da5d77d1b13cd454ab93ca1d5b8`. The AntennaPod comparison
covers 33 Gradle javac output directories from commit
`f68387199c569197346f50fc2e6ab832d7c781d4`. The Etar comparison covers the
application's javac and Kotlin output directories from commit
`77a9e422273d0e6f12cc9b74a3e4087a9ccbbd92`.

The runner processes complete Class files in batches to bound XS interpreter
memory. With the bundled Eclipse compiler JAR, a larger batch triggered an
interpreter crash. Replaying smaller batches produced a complete match across
769 Class files and 541,018 instructions in that JAR.

### Independent Java module descriptor comparison

With JDK 21, run `sh tools/tests/class_module_oracle.sh <module-info.class> ...`. The XS projection reads the structured Module, ModulePackages and ModuleMainClass attributes. The reference uses the JDK's ModuleDescriptor reader to resolve module versions and flags, dependencies, qualified exports and opens, main class, packages, service uses and ordered providers. The standalone run covered the repository fixture and all 69 descriptors from the Harmonybrew JDK 21.0.13.1 JMODs (2,100 comparison rows). The JDK installation is a separate descriptor corpus.

### Server and build-tool sources

The Ant build used commit `92fe5ca29625d30b98704806d6379fe9acb001e3` (`rel/1.10.15`). From its checkout, run `sh build.sh -Ddist.dir="$work/ant-dist" dist-lite`. Tomcat used commit `acf7da1801a4751b282a70ced24b73c1046db831` (`10.1.34`). From that checkout, run `"$work/ant-dist/bin/ant" -Dbase.path="$work/tomcat-deps" deploy` with JAVA_HOME set. The JARs are under `output/build/bin` and `output/build/lib`. The deployed example classes are under `output/build/webapps/examples/WEB-INF/classes`. Both builds used the upstream build files. [Ant source](https://github.com/apache/ant/tree/92fe5ca29625d30b98704806d6379fe9acb001e3) · [Tomcat source](https://github.com/apache/tomcat/tree/acf7da1801a4751b282a70ced24b73c1046db831)
