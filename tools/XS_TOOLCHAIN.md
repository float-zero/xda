# XS 工具链

xda 直接使用 XS 本体源码构建的编译器，不维护或应用 XS 补丁。
LLVM 定制后端仍维护在 `patch/llvm-17.0.6/`，不受此变更影响。

需要包含 2026-11-18 修复的 XS 源码：

- 大枚举具名 match 的覆盖检查建立名称索引，按判别值维护覆盖集合。
- 词法行号查询使用共享换行索引，保留 Unicode、CRLF、注释、多行文本和自动分号语义。
- 跨模块同名类型、同布局类的方法按类型身份解析。

源码只维护一份，直接从 XS 工作区构建；不再建立用于打补丁的文件链接视图。
OHOS 默认编译器位置为 `~/projs/xs/target-xda/release/xs`，构建缓存位于 XS 外部构建根。
生成脚本和测试均允许通过 `XS_BIN` 显式指定其他编译器；不会回退到旧的打补丁版本。
xda 的 LLVM、生成暂存和测试日志继续放在 `~/projs/xda/`。

本机构建命令见 `build/OHOS_BUILD.md`，其中平台环境以 XS 自身构建说明为准。
编译器升级后运行：

```sh
node tools/tests/compiler_enum_patterns.mjs
node tools/tests/compiler_methods.mjs
"$XS_BIN" xs/tests/generated_enums.xs
"$XS_BIN" xs/tests/generated_a64.xs
"$XS_BIN" xs/tests/public_api.xs
node tools/tests/multiarch_oracle.mjs
node tools/tests/extensions_oracle.mjs
node tools/tests/x64_oracle.mjs
node tools/tests/upstream_a64.mjs --offline --report-only
```

还需执行生成入口的暂存编译检查，确保 pack 校验器和生成模块均可由新编译器执行。
保留具名枚举匹配和 X86Mode/RiscVMode 等语义类型，不因移除工具链补丁改变生成 ABI。
