# AArch64 上游交叉验证

测试来源锁定在 [sources.json](sources.json)：

- [Capstone 5.0.3 AArch64 MC 测试](https://github.com/capstone-engine/capstone/tree/5.0.3/suite/MC/AArch64)：完整 57 个文件，4,400 条启用用例。上游注释掉的 178 行不作为有效 oracle，数量显式核对。
- [Keystone 0.9.2 回归测试](https://github.com/keystone-engine/keystone/tree/0.9.2/suite/regress)：该版本回归目录中的全部 3 条 A64 用例，来自 `all_archs_branch_addr.py` 与 `test_all_archs.py`，包含 PC=0x1000 的 B/BL。

归档 SHA-256 和使用的每个文件的 SHA-256 都固定在清单中，版本/内容变化须显式更新。
下载包、展开文件与运行报告保存在仓库外的构建根；保留 Capstone 的 LICENSE.TXT、
LICENSE_LLVM.TXT 和 Keystone 回归目录自身的 LICENSE。测试驱动不执行上游 Python，
只抽取这两个固定文件中的 A64 输入与期望字节。运行时没有新增手写指令表。

## 比较维度

[upstream_a64.xs](../../xs/tests/upstream_a64.xs) 一次初始化上下文，逐条输出解析/匹配/编码阶段、
解码状态、打印文本与再汇编结果。Node 驱动比较独立的上游期望，不以 xda 自己的输出生成期望。

1. Capstone 字节 → 解码成功/soft fail/失败，逐项记录。
2. Capstone 字节 → 打印文本：同时记录原文完全相同与格式归一化后相同。
3. Capstone 文本 → 字节：记录相同、拒绝或不同。Capstone 提供的是反汇编 oracle，
   同一文本可能对应不同合法编码，因此字节不同是需调查的差异，不自动认定编码器有错。
4. Keystone 文本 + 地址 → 精确字节，这是独立的汇编 golden。
5. xda 打印 → xda 再汇编：单独统计补充性质，不替代上游比较。

归一化仅处理空白、标点周围空格、数字前可选 `#` 和十六进制/十进制表示。
不消除寄存器、操作数、符号、括号、移位或助记符差异；不自动把别名差异算作通过。
尚未支持和已确认错误均保留原始用例、文件/行号、输入地址、实际输出与诊断，不能按助记符批量豁免。

## 运行与退出状态

入口为 `node tools/tests/upstream_a64.mjs`；详细本地运行方法统一见 `build/OHOS_BUILD.md`。
`--offline` 使用已校验缓存，`--basic` 只选择基础 A64 文件与 Keystone 用例，
`--keystone` 单独验证 3 条汇编 golden，`--report-only` 允许完整统计后以零状态退出，明确用于覆盖调查。

默认严格模式在任何用例出现差异时返回非零，不自动生成 xfail 白名单。
下载失败、缓存内容变化、未知用例格式、数量变化、XS 崩溃、超时、缺行或重复行都令运行失败，
即使使用 report-only 也不能掩盖基础设施错误。

报告包含 summary.json（总量及逐文件统计）、results.json（全部结果）、findings.json（差异），
以及实际输入和输出 TSV。记录不包含本机绝对路径或用户名；文件来源使用相对上游路径。

[a64_boundaries.xs](../../xs/tests/a64_boundaries.xs) 另外验证 0–3 字节截断、偏移边界/溢出值、
非法指令、上下文复用、未知架构/模式/字节序和错误汇编输入。所有断言使用 XS assert，
避免该 CLI 忽略 main 返回值而产生假通过。

## 不终止路径与独立算术验证

XS 每条用例开始前发送 ID，驱动在初始化阶段等待最多 60 秒、单条无响应等待最多 15 秒。
超时或运行时崩溃会记录到对应文件/行，并在新进程从下一条继续；该用例不算跳过或通过。
即使 report-only 也返回非零。stdout.log 保留进度，actual.tsv 实时保留已完成结果。

全量用例暴露了逻辑立即数打印的元素宽度错误和不终止循环，以及相邻编码算法的移植错误。
两条路径现共享 core/logical_imm.xs 的有界实现。`tools/tests/logical_oracle.sh` 编译 LLVM
17.0.6 原始 AArch64AddressingModes.h 参考函数，穷举 32/64 位共 16,384 个字段组合，
对照有效性、解码值和规范编码；测试辅助程序不链接进运行时，也不使用 XNI。

本轮完整测量和需修复的问题见 [RESULTS.md](RESULTS.md)。

`tools/tests/upstream_driver_test.mjs` 使用隔离的合成工作进程验证驱动自身：第一条故意不返回，
后续两条仍必须执行，且 report-only 也必须非零退出。这项测试不计入真实指令通过数量。

## 解码专项与新架构

A64 解码专项：

```sh
node tools/tests/upstream_a64.mjs --offline --decode-only
```

该选项仍保存打印/汇编/往返差异，仅改变验收退出条件；默认全项严格模式不变。

多架构基础整数范围：

```sh
node tools/tests/multiarch_upstream.mjs
node tools/tests/multiarch_oracle.mjs
```

前者从已校验的 Capstone 缓存读取 multiarch.json 指定的 28 条，逐条严格比较；后者用
独立 LLVM 集成汇编器生成 687 条编码 golden。两者均检查消费长度、状态和规范文本。
范围、版本和限制见 [RESULTS.md](RESULTS.md)；详细本机操作见 build/OHOS_BUILD.md。

## 执行 ABI 3 扩展与类型化语法

`node tools/tests/extensions_oracle.mjs` 使用独立 clang 集成汇编器生成 golden，检查
CMOV/SSE/SSE2 和 RV M/A/F/D/C 首批用例的解码状态、长度、文本、XS 编码字节。
本机验证为 387/387；不是完整扩展覆盖。基础 687 例仍由 multiarch_oracle.mjs 检查。
`xs/tests/extensions_boundaries.xs` 覆盖关闭特性、非法参数和截断等边界。
RISC-V 使用定制后端直接生成的 native.xs，X86 同样使用后端直接生成的 native.xs。

## LLVM 17 独立复核

`node tools/tests/upstream_a64.mjs --offline --llvm17 --report-only` 用独立
LLVM 17.0.6 反汇编每个归档机器字。报告保留 LLVM 的状态和原始文本，并逐项对照
XS 的解码状态与归一化文本。Keystone 的三个字节断言也用 LLVM 汇编器独立复查。
Keystone 使用绝对目标和显式 PC。汇编时将两者的差值传给 LLVM MC，报告同时保留
原始输入、PC 和传给 LLVM 的操作数。状态差异和 Keystone 字节差异退出非零。

每条记录保留归档版本、文件行号、模式、执行特性、地址和原始字节或文本期望。
固定 Keystone 版本中的 AArch64 测试用例覆盖如下：

- 两条绝对地址 B/BL 和一条基址访存是其 LE 回归的全部精确字节断言。汇编样例重复
  使用同一访存输入。BE 测试入口在当前小端 API 范围之外。
- Fuzz harness 不提供固定期望，不能当作新增上游 golden。
- `node tools/tests/a64_record_oracle.mjs` 用独立 LLVM 对照项目派生的常量表达式、
  操作数边界和拒绝用例。它们单独计数，来源不标作 Keystone 原有 LE 回归。
