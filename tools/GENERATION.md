# 生成产物与发布

硬件指令数据固定为 LLVM 17.0.6。定制 TableGen 从 RecordKeeper 和 LLVM CodeGen 的
解码、匹配与打印模型直接生成 XS。运行时只使用目标的生成模块。审计 pack、JSON 模型、
官方 C++ 表和构建模板留在各自的构建或来源层。

| 目标 | 联合生成模块 |
| --- | --- |
| AArch64 | features、names、regs、dis、matcher、emit、writer、helpers |
| X86 | features、predicates、selector、operands、writer、encoder、match_rules |
| ARM | features、fixed_catalog、fixed_native、fixed_matcher、fixed_writer、fixed_encoder |
| RISC-V | ARM 所列六个同名角色，另有 fixed_pseudo、fixed_compression |

每个目标还生成 `opcode.xs` 与 `opcode_catalog.xs`，联合图共 37 个模块，
按目标放在 `xs/xda/gen/<arch>/`。前者只声明 LLVM 指令身份枚举，后者负责 ID 查询与记录名显示。
公共 `api.Mc.opcode` 是四架构的枚举 union，解码失败的身份为 `Unknown`。
各目标在打印或直接编码前验证身份，再将目标枚举降为内部表索引。
直接导入目标 Context 可只加载本目标的执行表。共享配置和指令模型还会载入其他目标的
特性模块与枚举声明。公共 `api.Context` 提供四目标分派，静态导入四目标的执行表。
`node tools/tests/static_imports.mjs` 使用缺少其他目标执行表的四个外部快照验证直接导入。
A64 的原四份固定数值 IR 和 ARM、RISC-V、
X86 的八个旧生成入口已退役。X86 规范执行 pack（schema 2.3 / ABI 9）仅验证七个
X86 模块的摘要、数据以及引用。结构 pack 及旧执行 pack 仍有历史审计入口；它们对应各自能力，
无需作为当前 Context 的运行时输入。

## 构建与审计

- `tools/build_tblgen.sh` 在外部目录构建定制工具。LLVM 的私有 emitter 挂钩通过固定补丁
  应用到共享源之外的校验副本。原 LLVM 的粒度与口径由官方未改工具独立对照。
- `tools/gen_joint_candidate.sh --check-public` 用固定工具生成四目标图，重复生成比对，
  校验 X86 pack 和对应模块，检查目标 smoke，并以公开 Context 跑四后端。
- RISC-V 对象汇编的指令身份与操作数来自 TableGen。生成 `fixed_pseudo.xs` 时，后端从输入
  `RISCV.td` 所在目录读取 LLVM 17.0.6 的 `AsmParser/RISCVAsmParser.cpp`、
  `MCTargetDesc/RISCVMCCodeEmitter.cpp` 和 `MCTargetDesc/RISCVELFObjectWriter.cpp`，
  提取伪指令展开、fixup 与 ELF 重定位的对应关系。缺失文件或无法识别的规则会使生成失败。
- 规范 X86 动作通过 `tools/x86_td_input.sh` 解析 `td-overlays/X86Xda.td`。解析器先校验
  官方 `X86InstrSystem.td` 的 SHA-256。附加的 TableGen 记录只描述 VIA XSTORE 的
  可选 F3，实际编码仍由原 LLVM 记录给出。缺失、空、重复、错误的记录及源指纹漂移
  均经 `tools/tests/x86_repeat_generation.mjs` 验证拒绝。
- 规则审计、匹配/解码/打印模型和 pack 写入外部候选的 `audit/`。生成成功不能替代逐记录
  的独立解码、文本和编码验证。保留 strict LLVM、Capstone、Keystone 的分类和原始差异。
  X86 的 F2 BND 控制流前缀由 BND_PREFIX 显式启用。MPX 指令与 BND 寄存器尚未实现。

参考后端固定为
[Capstone a71a4e51180180ae1bb3364f09da10bb02e33dc5](https://github.com/capstone-engine/capstone/tree/a71a4e51180180ae1bb3364f09da10bb02e33dc5)
与 [Keystone 0d9567f08c0c23e8f604b2cad3d49450c93cfb40](https://github.com/keystone-engine/keystone/tree/0d9567f08c0c23e8f604b2cad3d49450c93cfb40)。

## 联合发布

候选清单分别固定模块清单、退役清单、来源及校验值。经独立语义审核后，批准记录列出
每条源文件和生成文件的预期前置与后置摘要。新文件或已退役文件用空值表示不存在。
正式安装用 `sh tools/publish_joint.sh STAGE APPROVAL.json`。发布器在独占锁下验证计划，
完整备份旧文件及新文件到外部工作目录，再写入校验和绑定的恢复清单。发布控制脚本本身须单独更新。

下一步将恢复标记原子写入仓库 `.tmp/publish.pending`，再替换正式文件。新文件先写入
目标同目录临时文件，文件同步后以 rename 落位，再同步父目录。退役也同步父目录。
后置摘要与模块清单通过后删除标记并同步其目录，此时提交结束。外部暂存、备份目录
和仓库可以分属不同文件系统，跨设备只读写字节，没有跨设备 rename。

读取同一工作区的多个文件时，使用 `sh tools/publish_joint.sh --read COMMAND [ARG...]`。
整个命令持有仓库 `.tmp/publish.flock` 的共享锁。参加此协议的读取者等到写者退出，
并在发现恢复标记时拒绝运行。直接调用 XS、IDE、Git 或其他直接访问文件的进程可能
观察到逐文件更新，也不能通过锁协调外部编辑。此范围内仅支持使用同一个锁 inode
及 flock 锁域的本机进程。不要在运行期间删除、替换或清理 `.tmp` 或其中的锁文件。
新文件的父目录须先创建，空目录由安装准备步骤管理。

普通失败尝试立即回滚。SIGKILL、系统重启或恢复失败后，使用
`sh tools/publish_joint.sh --recover` 在独占锁下恢复前置版本。
恢复先检查标记绑定的清单、所有备份摘要、现场文件及模块清单；遇到未知内容、损坏备份
或外部卷离线即停止，保留标记和证据。恢复中再次中断可重复运行同一命令。
保留外部 journal 目录直到事务完成，并将其与标记路径一同纳入恢复预案。

掉电恢复依赖两个文件系统兑现文件及目录 fsync 与同目录 rename 的持久性语义，
且外部 journal 位置可重新挂载访问。物理断电及共享目录服务端缓存未通过实机验证。
`node tools/tests/joint_publication.mjs` 在外部快照测试普通失败、SIGKILL、重复恢复、
损坏备份与并发读取。设置 `XDA_TEST_PUBLICATION_EXTERNAL_BUILD` 为另一可写设备上的目录
可另外验证跨文件系统备份和恢复。需要支持 `-F` 的 flock。
已经切换联合图的仓库只从联合入口安装硬件模块。分目标脚本可外部生成和审计。
字节码生成独立于此流程，见 [字节码说明](../tests/obj/README.md)。

## 逐记录验收

`tools/gen_joint_candidate.sh --check-public --acceptance-inventory` 另外运行
`-gen-xda-acceptance-inventory`。四份 `audit/<arch>/acceptance-inventory.json`
来自 LLVM 17.0.6 的 RecordKeeper、MatcherModel 和各 AsmWriter 变体。清单保留物理
记录、LLVM 公开匹配中的伪指令、内部伪指令、未分类记录，以及 InstAlias、
MnemonicAlias 和额外编码。实际匹配行和打印变体界定别名的验收维度；未找到公开角色
的别名保留为未分类。尚未绑定到 LLVM 记录的手写解析器语法需要另行审计。

`node tools/acceptance_gate.mjs STAGE` 输出逐记录账本。物理记录分别需要解码 ID 与长度、
规范打印或独立重汇编证据、独立汇编字节。公开伪指令需要汇编扩展证据，别名按其真实
匹配和打印角色收集证据。账本保留比较失败及原因；旧证据带 `historical` 状态。
缺失证据或未分类记录保持开放。

AArch64 物理基线入口是 `node tools/tests/a64_acceptance_baseline.mjs STAGE WITNESSES.json ATTRIBUTES.json`。
在外部候选中生成测试探针，使用 LLVM 17.0.6 独立重放解码和汇编，并记录 XS 的逐条结果。
非唯一编码保留实际解码输入与规范重汇编机器码；打印文字差异单列为 LLVM 重汇编检验。
此入口的用例覆盖指定的模式、地址和特性，其他配置与公开别名另有待追踪项。

维护发布使用 `scope: "maintenance"`（schema 1 无 scope 时也按维护处理）。完整 ISA 发布
必须在批准记录中设置 `scope: "full-isa"`。同一个联合发布入口在替换前和后复核全部四个目标的
账本闭合、证据摘要和候选运行时图。完整范围的维护者在生成后准备每目标的
`audit/acceptance-<arch>.json` 和其引用的 `audit/evidence/` 比对工件，再审批 SHA256SUMS。
每份证据绑定运行时源码、生成表、工具清单与 LLVM 记录清单的共同指纹。

`node tools/tests/a64_alias_acceptance.mjs STAGE ALIASES.json ATTRIBUTES.json` 复用当前
AArch64 物理基线的指纹，核对别名汇编与 LLVM 规范打印选择。读取已校验的生成规则清单，
为 frontend rewrite 保留原始匹配记录、改写 UID、规范打印和 LLVM 拒绝的拼写。
账本区分见证中优先打印的别名与被其他规范拼写覆盖的别名。附加记录的证据作为
`audit/evidence/aarch64-alias-applicability.json` 保留，核对失败仍阻止该别名闭合。

生成验收清单还区分汇编指令伪编码与编译器重复编码。公共 `.insn` 一类指令只要求
汇编证据；相同 LLVM 位描述与汇编字符串的编译器编码记录保留三维验收，并列出规范
解码 UID 候选。只产生重定位的指令会保留为开放义务。

`node tools/tests/acceptance_reference_links.mjs STAGE ARM-DECODE.json ARM-ASSEMBLE.json X86-STRICT.json`
按源文件、行、目标配置、字节和 LLVM ID 连接历史 ARM/X86 参考语料与当前验收清单。
历史 ARM 驱动已有的 ID、状态观察与尚缺的消耗长度分别统计。X86 另列来源记录与
LLVM 选定汇编 ID 的关联缺口。此交叉表保留历史差异，候选发布仍需当前指纹下的证据。
