# 四后端覆盖审计

`-gen-xda-coverage` 直接读取 LLVM 17.0.6 RecordKeeper，输出 schema 1 JSON。
`sh tools/gen_coverage.sh` 在外部构建目录生成四目标报告，各自重复生成比对，并记录有序
manifest 与 SHA256SUMS。它不修改运行时模块，不在运行时解析 JSON。

每条指令记录包含 LLVM ID、名称、AsmString、当前首个生成阻塞阶段、导出行数、谓词、
未知谓词、操作数 Record/MC 绑定、打印与解码 helper。别名另列名称、AsmString、目标
指令引用和未验证状态。顺序确定，不写时间戳或本机路径。

X86/ARM/RISC-V 的 disposition 来自实际执行生成流程，pack、直接 XS 和 native 不维护另一套
筛选规则。阶段包括 pseudo、parser-only、operand-count、predicate、mode、record-kind、
encoding、form、prefix、operand-lowering、printer 与 exported-unverified。
阶段是**首个阻塞点**，修复后可能暴露后续缺口；不是该记录全部失败原因的列表。

A64 当前依赖固定 IR，非伪指令记为 legacy-bridge-unverified，不能据此说全部不支持或
全部已支持。alias-unverified 不表示别名可执行或不可执行，
只表示尚无逐别名验收证据。pseudo 单列用于审查，不自动等同于用户范围外。

`exported-unverified` 只证明执行记录被导出，不证明任意解码、打印或汇编测试已通过。
条件码展开可使一个指令 ID 对应多行；不能将行数作为支持的指令数。
完整目标需要把独立 oracle 证据分别绑定到解码、打印、汇编和特性/模式，再关闭全部缺口。

`node tools/tests/backend_coverage.mjs` 检查四目标报告确定性、ID/别名引用、阶段计数、未知
谓词来源，以及 X86/ARM/RISC-V 导出 ID/行数和实际 XS 的一致性；同时核对现有直接 XS/native
模块没有因审计接入发生变化。原始大清单留在外部构建目录，不作为手工维护的指令表提交。

当前四目标基线（记录/别名，不是已支持指令数）：AArch64 7953/2953，X86 17855/1012，
ARM 4450/829，RISC-V 12288/244。正式生成脚本的外部暂存快照附带 coverage.json，
并纳入重复输出比对与 SHA256SUMS。

回归门槛需要显式指定先前审阅的目录：

```sh
node tools/tests/backend_coverage.mjs --baseline "$PREVIOUS_COVERAGE"
node --test tools/tests/coverage_regression_test.mjs
```

基线目录包含 `AArch64.json`、`X86.json`、`ARM.json` 和 `RISCV.json`，可使用先前生成或
审计时保存的清单。schema、目标与 LLVM 版本必须一致。比较以 LLVM record 名为键，列出
导出记录消失、退回阻塞阶段或导出行数下降。新增记录与行数增长允许通过。每次审计分开保存
新清单，基线由评审者选择。

有意减少导出时可加 `--allow <file>`。文件是 JSON 数组，每条提供
`target`、`record`、`previous_rows`、`current_rows`、`reason`。目标、记录和前后行数
须精确匹配，理由不能为空，重复、通配和未消费条目均失败。没有 `--baseline` 时只核验
当前清单和生成产物的一致性。

## 1.7 到 2.0 的特性迁移

X86 保持 1588 个导出记录和 1753 行，RISC-V 保持 313 个记录和 313 行。
ARM 从 280 个记录和 2897 行增至 340 个记录和 2957 行，新增行是独立的 Thumb-2 DSP 记录。
逐行迁移核对同时检查编码、操作数绑定和语法。旧特性位与新谓词结果在 X86 256 种配置
（两种模式的全部公开扩展组合）、RISC-V 1024 种配置及 ARM 14 种配置（七种沿用 profile
的 A32/Thumb 选择）上未发现已保留行的可用性差异。X86 此轮另有独立的前缀策略更正，
迁移对比从行形状中剥离前缀策略及原来不可执行的 32 位 REX.W 情况，前缀行为另行用
LLVM 17 oracle 核验。

迁移后的谓词 DAG 可以让 OR 的多条同形行合并。本次未发生导出行下降；测试通过修改
LLVM 的 RISC-V CLZ 谓词，验证两个正向分支共用一行以及已知否定、未知原子与特性闭包行为。

## 发布门槛

执行发布以 `xs/xda/gen/{x86,arm,riscv}/coverage.json` 为已接受快照。每份包含 schema、
LLVM、目标、RecordKeeper 来源摘要、候选产物摘要和导出记录及其行数；完整清单仍保留在
外部构建目录。A64 继续使用固定 IR 的 legacy 审计，尚无用于这一门槛的同类执行快照。

`gen_exec` 和 `gen_features` 使用 `tools/coverage_gate.mjs` 验证候选实际行数。原有导出
消失、同一名称的 LLVM ID 改变或行数下降时阻止发布。基线缺失或与当前正式模块不匹配也
停止。暂存时记录正式基线、候选产物及特性模块摘要，持发布锁后重新核验，覆盖快照与执行
模块随后同事务更新。首次接受从已审核且与正式产物一致的外部快照显式生成，现存基线拒绝
重新初始化。

发布例外文件是通过 `XDA_COVERAGE_ALLOW` 指定的 JSON 数组，字段为 `target`、`record`、
`previous_id`、`current_id`、`previous_rows`、`current_rows`、`reason`。已移除记录的
`current_id` 为 null、`current_rows` 为 0。匹配必须精确，所有条目均须消费，重复或无
理由条目拒绝。外部历史对比的 `--allow` 文件仍用于它自己的可选审计。
