# LLVM 17.0.6 XDA 后端

本目录维护定制后端的唯一源码：

- `XdaEmitter.cpp`：通过 `TableGen::Emitter::Opt` 注册 `-gen-xda-pack`，直接访问 LLVM RecordKeeper/CodeGen 结构，不解析生成的 C++ inc。
- `XdaExecEmitter.inc`：定制解码/编码记录后端，注册 `-gen-xda-exec-pack`，由 XdaEmitter.cpp 包含。
- [EXEC_PACK_V1.md](EXEC_PACK_V1.md)：X86/ARM/RISC-V 执行表协议与当前支持边界。
- `0001-register-xda-cmake.patch`：标准 LLVM CMake 构建的接入补丁。直接编译脚本自行链接后端源码，不需要应用此补丁。
- `tblgen-hooks/SERIES`：定制 TableGen 的 LLVM 私有模型导出补丁，按文件列出的顺序应用。
  `tools/build_tblgen.sh` 校验原始 LLVM 17.0.6 文件摘要，在外部构建目录建立 TableGen 副本并应用补丁。
  输入源码、补丁和 hook 头文件共同决定副本的缓存键，复用前重新核验补丁后的完整文件摘要。
  独立 LLVM 对照工具使用原版源码和独立构建目录。标准 CMake 接入这些模型时也须在独立源码副本应用同一补丁序列和维护头文件。
- [PACK_V1.md](PACK_V1.md)：版本化 pack 格式、字段、能力边界与验证规则。

结构 pack 提供 names、regs、model；独立执行 pack 提供 X86/ARM/RISC-V 的已导出执行记录。
三者均接入表驱动汇编；A64 全执行表迁移仍未完成。
- `XdaNativeEmitter.inc`：直接 XS 解码代码生成（ARM/RISC-V 定长实现与 X86 入口），注册入口为 `-gen-xda-native`。
- `XdaArmExec.inc`：ARM 定长字段绑定、条件和标志片段、修饰立即数 lowering。
  手动 CMake 构建需与 XdaExecEmitter.inc 一起复制；仅编译 XdaEmitter.cpp。
生成物按 `xs/xda/gen/<arch>/` 组织。后端源码始终在本目录修改；复制到 LLVM 展开树的文件仅为构建输入副本。

详细本机构建、生成、验证和排错指导集中在 `build/OHOS_BUILD.md`。
`build/` 被 Git 忽略，不作为共享源码或构建产物目录。生成头仅包含版本和来源摘要，
不记录作者用户名、机器名、本机绝对路径或时间戳。

- `XdaX86NativeEmitter.inc`：X86 直接解码生成，opcode 分桶与同形函数体去重。
- `XdaA64Helpers.inc`：A64 matcher helper 构建期 lowering；契约见 [A64_HELPERS.md](A64_HELPERS.md)。
- 标准 CMake 接入必须复制所有 `Xda*.inc`，仍只编译 XdaEmitter.cpp。

直接 XS 后端、enum.to_str 和 A64 记录生成路径见 [DIRECT_XS.md](DIRECT_XS.md)。
CMake 构建需要应用记录采集补丁，并复制后端的 `Xda*.inc`、`Xda*.h` 和 `xs/` 模板。

- `XdaMetadataEmitter.inc`：枚举、实例显示方法和 SubRegs 数值关系，不提供字符串数组适配。
- `XdaA64RecordWriter.inc` / `XdaA64RecordMatcher.inc`：将 LLVM CodeGen 的打印、别名和匹配规则直接生成 XS。
- `XdaLayout.inc`：所有 XS 后端共用的排版器，保留字面量内容，统一缩进与分行。

- `XdaCoverage.inc` / `-gen-xda-coverage`：四后端逐记录生成阶段审计，协议见 [COVERAGE.md](COVERAGE.md)。导出不等于 ISA 验证通过。

- `XdaFeatures.inc` / `-gen-xda-features-xs`：从明确选择的 LLVM 特性记录生成具名身份与依赖闭包；执行谓词复用相同模型。稳定 bit ABI 见 `xs/features.def`，再生入口 `tools/gen_features.sh`。
- ARM 的生成特性模块也提供独立于指令表的移位枚举。`XdaArmShiftNames.inc`
  直接调用 LLVM 17.0.6 `ARMAddressingModes.h` 中的 `getShiftOpcStr` 和
  `getShiftOpcEncoding`，并保留 `ARMAsmParser::tryParseShiftRegister` 定义的
  `asl` 输入别名。核心操作数模块重导出该枚举。
