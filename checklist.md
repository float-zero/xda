# xda 实施与验收清单

本清单记录当前验收基线与开放义务。完成一个任务后更新对应基线。生成清单确认数据来源和执行入口，验收还需要独立证据。

本机构建/测试说明在被忽略的 `build/`；共享协议与生成边界见
[后端文档](patch/llvm-17.0.6/README.md)、[直接生成说明](patch/llvm-17.0.6/DIRECT_XS.md)、
[生成产物清单](tools/GENERATION.md)。下列任务和验收要求不依赖本机设计稿。

## 整体目标与完成条件

范围为四个后端：AArch64、X86（含 x64）、ARM（A32/Thumb）、RISC-V；指令语义来源固定为
LLVM 17.0.6。全指令目标包含对应目标的真实编码形式、公开汇编别名/伪指令和特性约束。
仅编译器内部伪指令可以单列排除，不能把所有 isPseudo 或筛选失败的记录直接移出验收范围。
架构模式、profile、字节序和语法必须显式声明；不以单一模式的成功覆盖其他模式。

- 每条范围内记录分别有解码、打印、汇编状态，以及独立 oracle 证据；生成成功不等于验证成功。
- 生成器不能静默丢弃记录：保留首个阻塞阶段、未知谓词、操作数/helper 和别名引用。
- 未实现特性、形式或 helper 必须有诊断；禁止放宽谓词、空实现或手改生成 XS 来增加表面覆盖。
- 实现按通用 lowering 规则、操作数/helper 家族和目标编码机制批量推进；逐记录状态只用于自动审计与验收，不逐 opcode 编写实现或例外名单。
- 完成时，范围内未实现和未验证项归零，
  四者均通过配置隔离、非法输入、截断、边界和独立编码/文本验证。

当前候选的单条数值汇编、ARM VPT 会话汇编与对象汇编均已完成记录级验收。

## 当前基线

四后端联合发布包含 37 个正式 XS 生成模块。BND 前缀、公共指令身份、X86 立即数范围与非长模式 W 位诊断已依次安装并通过安装后校验，事务记录分别为
`joint-publication.cNEIck`、`joint-publication.AnjCEI`、`joint-publication.OEAbPO` 和 `joint-publication.gdjoFd`。
模块来自定制 LLVM 17.0.6 TableGen 动作。
A64 原四份固定数值 IR 及 ARM/RV/X86 的八个旧生成模块退役。运行时直接使用生成的类型、
分派及指令函数。X86 规范执行包为 schema 2.3 / ABI 9，仅在构建阶段校验。旧 2.1 / ABI 8
适用于此前冻结快照和历史校验入口。

### 四目标联合候选

完整候选 `a64-prefix-release.fAHOnh/candidate` 含 37 个正式 XS 生成模块。四目标的独立 LLVM 17.0.6 证据已绑定
同一指纹 `310fa21603940d45e8f6af25346379191dccc038ac819f15d4d0c45078762565`。
事务 `joint-publication.PcjgPB` 安装了 AArch64 matcher 和 RISC-V fixed_matcher、fixed_pseudo。修正生成器后，当前候选的 37 个生成模块、共 130 份运行时文件已与安装树逐字节核对，发布计划为零改动。

| 架构 / 模式                                     | 解码通过 | 打印通过 | 汇编通过 | 数值 API 开放 | full-isa 开放 |
| ----------------------------------------------- | -------: | -------: | -------: | ------------: | ------------: |
| AArch64 小端                                    |    6,594 |    7,701 |    9,548 |             0 |             0 |
| X86 Real16 / Protected32 / Long64，Intel / AT&T |   17,197 |   17,200 |   18,426 |             0 |             0 |
| RISC-V RV32 / RV64 小端                         |    1,446 |    1,565 |    1,757 |             0 |             0 |
| ARM A32 / Thumb 小端                            |    3,416 |    3,481 |    4,676 |             0 |             0 |

前三个数字列按适用且通过的账本记录计数。全账本无未分类记录、失败状态或历史证据占位。
数值 API 的 34,335 个账本记录涵盖适用于单条数值入口的形式，包括经独立参考确认的拒绝。
full-isa 的 34,407 个记录全部闭合，其中另有 44 个形式通过 ARM VPT 会话汇编，28 个形式通过对象汇编的 LLVM ELF 对照，具体见 U1。逐形式的操作数、profile、
禁用特性和语法组合另外验收。

本机使用 `node tools/acceptance_gate.mjs ~/projs/xda/generated/a64-prefix-release.fAHOnh/candidate --full` 复核。
联合摘要位于 `~/projs/xda/generated/a64-prefix-release.fAHOnh/joint-summary.json`。

公共 Context 固定模式及特性快照，使用独立的结果与缓冲区支持顺序复用。未知架构、模式和
特性拒绝。公共 opcode 使用架构枚举 union，地址、立即数及内存位移已迁为 U64。32 位 WASI 已验证对象字段高字保真，候选 `nKcOpd` 的 24 组四目标公共回归均已分组通过。

四后端联合安装使用持久 journal、锁内摘要复核与恢复。参与共享 flock 协议的读取者获得一致快照，直接读取工作树的进程不具备该保证。构建缓存、上游源码与暂存证据留在仓库外。

## 持续约束

- 指令数据来自 固定 LLVM 17.0.6 TableGen；不手写 opcode/助记符特例表。
- 运行时不解析 inc/td/pack，不调用 XNI/LLVM MC；pack 只作构建校验和审计。
- 生成模块按 `gen/<arch>/` 分层，只通过后端再生；失败保留旧模块，不回退旧解析器。
- MC 操作数和封闭身份集合使用 union/enum；枚举显示直接匹配具名成员，不恢复字符串名称缓存。
- 寄存器结构来自 SubRegs；不通过显示名称恢复编码语义。
- 未实现 helper 明确失败，不填零、不放宽谓词、不输出半条别名。
- 构建缓存、暂存、下载、日志均在仓库外；源码仅维护本仓库一份。

持续检查入口：`tools/tests/direct_source.mjs`；协议与 helper ABI 变更必须同步生成器、消费者和校验。

## 验证基线

下表为既往快照证据。退役入口用于识别历史报告。官方独立 LLVM **17.0.6** 工具链已构建，
schema 2.0 固定快照的 ARM 372 条、X86/RISC-V 基础 687 条、扩展 411 条、x64 51 条
及新增特性族 450 条已对照通过。其他涉及 LLVM 工具、但未注明升级的历史结果仍为
LLVM **15.0.4**；Capstone/Keystone 证据单列，不能统称 LLVM 17 验收。完整历史结果见 [上游报告](tests/upstream/RESULTS.md)。

| 入口                                                             | 已记录结果 / 范围                                                                                                                                              |
| ---------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 联合 29 模块 / joint_public_smoke.xs                             | 默认 XS 四后端公开 Context 通过，隔离全路径事务和中途故障回滚通过                                                                                              |
| X86 LLVM 17 / Capstone / Keystone                                | 106,369 条 LLVM 17 和 3,402 条参考用例重放，保留差异及 1,191 个严格 source UID 逐项分类。另通过 139 个 REP/HLE 探针、19 项分支及地址尺寸对照、5 项生成来源拒绝 |
| ARM / RISC-V 独立汇编                                            | ARM 7,686 个可表示数值用例及 7,333 个原 Capstone 语法用例，RISC-V 3,193 个编码比较通过                                                                         |
| 历史 public_api.xs / generated_a64.xs                            | 2.1 缓存冻结图：默认 msami 全部 19 组通过，独立 Context 复用通过，生成模块 6 组通过；msamx 的 ARM 移位独立用例根表错误已记 XS TODOS，旧快照 SIGSEGV 不宣称修复 |
| multiarch_oracle / extensions_oracle / x64_oracle                | 基础 687/687、首批扩展 411/411、默认特性 x64 双向 51/51                                                                                                        |
| multiarch_upstream / upstream_a64 --decode-only                  | 28/28 / 4403/4403；后者只证明解码成功                                                                                                                          |
| logical_oracle                                                   | 16384 个字段组合对照 LLVM 原函数                                                                                                                               |
| direct_source                                                    | 19 个生成模块及公共架构入口结构                                                                                                                                |
| generation_failure / exec_generation_failure                     | 发布前失败保留旧模块；执行表 13 场景，含跨目标模型不一致、X86/RV 完成后 ARM 校验失败时全 10 模块保留                                                           |
| exec_validation（历史）                                          | schema 2.1 / ABI 8：ARM 110 类、X86 49 类、RISC-V 43 类损坏拒绝，含移位操作数、模型摘要、谓词 DAG 界限及前缀策略                                               |
| publication_failure                                              | 12 场景：复制/备份/恢复失败、锁、路径拒绝；整套事务第 10 个文件失败时恢复全部模块并清锁                                                                        |
| publication / coverage gate（历史）                              | 2.1 特性、执行、覆盖快照与 A64 共 20 文件联合发布；末文件失败时全部恢复并清锁；门槛与历史回归测试合计 10 项通过                                                |
| a64_register_display                                             | 全寄存器普通/向量显示对照固定 LLVM 数据；六个旧名称节不影响生成；缺失别名拒绝                                                                                  |
| a64_printer_model / a64_vector_lane                              | 5 类参数污染不影响再生；10 类错误/溢出绑定、5 类非法模板与坏形状拒绝；7 组独立黄金样本及失败恢复                                                               |
| backend_coverage                                                 | 四目标重复输出一致；X86/RISC-V 与实际导出指令/行数一致；直接 XS/native 输出不变                                                                                |
| arm_oracle / arm_boundaries                                      | schema 2.1 复验：371 条编码/文本/长度对照成功，另 1 条 LLVM SoftFail 明确拒绝（共 372）；绑定 33 个 A32、51 个 Thumb 指令 ID；分支及类型化访存边界单测通过     |
| arm_dsp_oracle                                                   | LLVM 17：60 条新增 Thumb-2 DSP；120 条完整 ID/编码/文本正例、120 条 profile 拒绝、60 条 A32 解码隔离，共 300/300；隔离组不声称验证 A32 汇编                    |
| arm_shift_oracle                                                 | LLVM 17：45 个记录（30 A32、15 Thumb），100 正例、15 特性拒绝、15 模式隔离、13 非法输入及 3 SoftFail 拒绝，共 146/146                                          |
| x86_prefix_policy / x86_feature_shape                            | 18 条 LLVM 参考对照与 2 条明确记录的 LLVM 17 内存宽度输出差异；两模式下先完整辨认编码再判特性，非法/截断及失败恢复通过                                         |
| assembly_diagnostics                                             | ARM/RV/X86 先验证操作数和范围再判特性；合法禁用、非法寄存器、对齐/宽度和 RIP disp32 边界通过，失败输出为空                                                     |
| a64_feature_bridge_oracle / a64_sve_oracle                       | LLVM 17 NOP/CRC32B/PTRUE/LD1W 均核对解码、打印、汇编；SVE 专项 24/24；200 个直接打印程序及别名命令在 Context 初始化时缓存                                      |
| feature_families_oracle / feature_boundaries                     | 新扩展独立编码/文本与禁用特性 450/450；19 项前缀截断、REX.W、立即数、XLEN 与失败恢复断言                                                                       |
| feature_generation / feature_predicate_model                     | OR 因子化、已知否定、未知分支拒绝；LLVM Implies 变异改变模型 SHA 并拒绝旧模型；A64 79 个解码条件和别名特性条件桥接核验                                         |
| exec_printer_model                                               | X86/RISC-V 再生一致；未知 helper 排除相关指令，保留无关绑定                                                                                                    |
| a64_ir_validation                                                | 16 类损坏 IR + 未知 PC 相对打印语义，均拒绝且不发布                                                                                                            |
| a64_system_operands                                              | 7 组 LLVM 黄金编码/文本、15 类非法输入及失败恢复；文本对照 no-aliases                                                                                          |
| a64_pc_relative                                                  | 非零地址、正负偏移、范围/分支对齐、ADR 非四字节对齐、文本往返                                                                                                  |
| a64_tied_constraints / a64_sqdmulh_indexed / a64_operand_recheck | 真实 tie 数据、标量 lane/寄存器边界、独占访存与向量黄金字节                                                                                                    |
| riscv_mixed_stream                                               | C/非 C 消费长度、截断、长编码拒绝、失败续跑及 XLEN 隔离                                                                                                        |
| compiler_enum_patterns / compiler_methods / generated_enums      | 无补丁 XS：13 项枚举回归（含 4096 成员）、跨模块枚举/类和同布局类方法隔离、生成枚举身份/显示                                                                   |

最新完整 A64 报告覆盖 4,403 个固定原码。Keystone 3 条、Capstone 4,400 条均通过解码、
精确编码及往返。Capstone 的 4,389 条规范化文本一致，其余 11 条文本差异均以独立
LLVM 17.0.6 重汇编证实机器码一致。阶段报告位于
`~/projs/xda/upstream-tests/full-heKLLg`。

## 待办：按依赖推进

### U1. 联合配置与 full-isa 汇编义务

生成的目标特性模型提供身份、依赖闭包与布尔条件缓存。四目标共用 matcher 绑定、转换与 writer 命令模型。
当前候选已分类公开伪指令、编译器 lowering、内部伪指令和别名。X86 包括 274 个编译器 lowering 记录、
15 个前缀、1,012 个指令别名和 201 个助记符别名。正式 full-isa 门禁读取同一候选指纹的三维账本，
要求所有义务闭合。LLVM 17 缺少 X86 MPX 指令及 bounds 寄存器记录。

- [x] 为已开放的 profile 补逐谓词边界、非法操作数与禁用特性并存的状态、配置隔离证据。
      新增 profile 或模式时同步核验 LLVM 来源、helper 和独立对照。
- [x] 定义对象汇编契约，完成 A64 的 `TLSDESCCALL` 与 RISC-V 的 27 个公开对象形式。
      通过 LLVM 17.0.6 的机器码、重定位类型、符号或锚点、偏移及加数对照。单条数值入口已有失败诊断与零输出控制。
      对象接口为 `api.Context.assemble_object(statements:Dsa[Str], address:U64):api.ObjectAssembly`。
      AArch64 小端和 RV32/RV64 小端均以每个字符串一条语句处理，普通数值语句可与符号形式混排。
      成功结果的 `data` 是连续的 `.text` 字节，`relocations` 按发射顺序包含段内字节偏移、
      ELF 重定位类型、符号和固定 64 位二补码 addend。`RelocationSymbol.External` 保存未解析符号的名字，
      `Anchor` 保存同段配对位置。`address` 是第一条语句的指令地址；两个段内偏移都从零计数。
      例如，`nop`、`.tlsdesccall foo`、`blr x1` 生成 8 字节和一条位于偏移 4 的
      `R_AARCH64_TLSDESC_CALL`。RV 的 `lla a0, foo+8` 产生一对高低位记录；低位记录引用同段高位锚点。
      全部成功时 `statement_index` 等于输入数目；失败时为首条失败语句的零基索引，文本位置相对该语句，
      字节与重定位数组均为空。公共入口混排、失败回滚和 RV32 地址边界已通过原生 XS 和真实 WASI32 测试（`xs/tests/object_assembly.xs`）。每次调用独立。RV 使用非 PIC、关闭 relaxation 的展开策略。
      RV 支持未解析的外部符号；允许加数的形式接受一个整数字面量，`call`、`tail` 支持 `@plt`。
      调用符号的 `@PLT` 保留为名称的一部分。符号首位的 `$` 按操作数语法解析：`la a0, $12` 拒绝，`jump $abc, a0` 接受。A64 的 `.tlsdesccall` 接受 `.1a`，指令名之前、指令名与符号之间、符号之后均可使用块注释，例如 `/*a*/.tlsdesccall/*b*/sym`。
      RV32 的 addend 按 ELF32 RELA 截取低 32 位，再符号扩展为公共结果的 64 位值。
- [x] 修正 RISC-V 对象展开的生成来源。后端从 LLVM 17.0.6 的 AsmParser、MCCodeEmitter 和 ELF writer 提取规则。上游重定位与指令变异会定向改变输出，非法操作数布局会使生成失败。原始输入双生成一致，最终四目标公共入口及 full-isa 门禁通过。变异测试入口为 `tools/tests/riscv_object_source_generation.mjs`。
      复审回归覆盖三种曾被静默接受的变化：重写地址展开的目标寄存器、绕过 `VKHi` 构造 `SymbolHi`、对调 JALR 两个分支的链接寄存器。这三种输入现在均在生成阶段报错。
      后续回归同时检查四个原始复现：改写符号访存的临时寄存器、将线程局部存储重定位改为仅在 relaxation 开启时发射、重复展开 CALL、在首次赋值后覆写高位 fixup。四种输入均须在生成阶段得到相应诊断。
      生成器同时核验 CALL 与 TPREL 的解析分支能否到达编码器，以及 ELF writer 实际经过的重定位分支。等价 CALL 分派仍可生成，受支持的 ELF 映射变更会反映到输出中。
- [x] 在数值与会话候选 `BAmkAF` 绑定 ARM VPT 的 44 个助记符别名证据。工作树已提供
      `Context.start_assembly()`，每个会话独立验证 VPT/VPST 槽、失败保留槽，
      `finish()` 检查未完成块。公开入口通过 LLVM 17.0.6 的 117 条机器码、UID、
      规范文本和块状态对照，另验证块外拒绝、失败重试及交错会话。复跑入口为
      `node tools/tests/arm_vpt_session.mjs`。本机逐条实测证据位于
      `~/projs/xda/tests/arm-vpt-session-dLMmmK/oracle.json`。

ARM matcher 从 LLVM 17.0.6 的 `instIsBreakpoint` 提取槽消费例外。3,412 个物理
记录中只有四个上游 BKPT/HLT 记录对应此规则。暂存图对照通过九条字节、UID 与槽消费检查，
并验证 Thumbv8.1-M Main 下禁用 HLT、无效 UDF 与带 VPT 后缀 BKPT 均不消费槽。
LLVM 解码器仍将块内的这类无谓词指令判为 SoftFail，解码路径遵循该行为。

X86 的 114,476 条历史重放验证全特性语料。逐谓词验证从归档中为 159 个生成执行
谓词根各选一个 LLVM 17.0.6 精确见证，包含 156 个特性根、两个模式根和一个恒真根。
789 次 XDA 检查验证启用、禁用、非法操作数、零输出及恢复，另有两个执行根及五个
matcher/别名模式条件的反模式对照。
LLVM MC 在显式关闭全部 100 个可对照特性后仍为 156 个特性见证产生同码。
XDA 的类型化禁用策略由配置探针单独检查。156 个特性根在最小显式特性组合下另通过
780 次检查，逐根关闭一个必需特性，涉及 80 种特性开关。

RISC-V 的 718 项原始配置对照包括 599 项接受和 119 项拒绝。116 个生成解码谓词根
各有独立精确见证，共完成 593 次配置与诊断检查。对 112 个根核验特性关闭，对三个根
核验反 XLEN 拒绝。另一根的 `zext.h` 在反 XLEN 下选择独立 LLVM 同证的替代 UID。
三个仅在公开别名或压缩规则出现的条件另通过 15 次检查。关闭 hint 别名的特性后，
基础物理编码仍可解码。另两个 TableGen 条件只用于内部伪指令。
新矩阵与逐项结果位于本机 `~/projs/xda/tests/u1-x86-rv-predicates.oAbJNa/`，
`BAmkAF-config-evidence.json` 将结果绑定到联合候选的源码和指纹。

### A1. A64 直接执行后端的语义覆盖

- [x] 将 4,847 条规则状态逐项关联运行时证据。6,594 个物理 UID、2,951 条生成的匹配别名
      均链接到独立用例。4,841 条规则有关联物理用例，其余 6 条只引用本范围外的 UID。
      关联清单位于 `~/projs/xda/tests/a64-rule-consumers.KIeagE/consumer-evidence.json`。
- [x] 补 load/store 解码重叠、SVE 逻辑立即数、特性和约束的独立验证。LLVM 17.0.6
      对照通过 88 条记录正例、39 条拒绝和 2 条严格输入策略控制，以及 32 条 SVE 用例。
      用例覆盖 scaled/unscaled 访存、边界符号扩展、独占对、writeback 约束、SVE 逻辑
      掩码和 tied 约束。持久回归覆盖 SVE 禁用/启用和非法掩码，custom alias 另有独立
      规范打印与重汇编证据。
      最终候选绑定 6,594 个物理 UID 和 2,953 个指令别名。别名适用性核验包括 3,335 个见证、
      535 个别名打印见证、572 个别名抑制见证与两个拒绝控制，均通过。SVE2-AES/BitPerm/SHA3/SM4
      及 SME2p1/F16F16/F64F64/I16I64 已有专项。九项 TLS 指令、62 项 MOVW 符号重定位与拒绝、
      91 项 MOVW 绝对修补控制复跑通过。

LLVM matcher 审计含 19,094 行，其中 19,054 行为常规生成形式，36 行属于 MOVW 符号重定位，
4 行属于前端改写。19,027 个含书写操作数的形式，其 95,283 个书写槽位与 1,466 对显式
tied 约束均关联负例。最终候选按指纹复跑两个配置各 33,483 项数值边界、32,428 项 profile、
11,040 项最小特性配置、2 项命名操作数特性与 15,280 项系统别名配置，全部与参考证据匹配。
格式化回放覆盖全特性 15,435 项和默认配置 4,796 项，文本差异均有同码对照。
验收收据位于本机 `~/projs/xda/tests/a64-final-acceptance.bdkene/nKcOpd/boundary-and-config-receipt.json`。

- [x] 核对逐谓词的配置组合及诊断边界，补嵌套槽位、对齐及同时缺特性且操作数非法时的状态优先级。
      已在候选 A64 探针与独立 LLVM 17.0.6 上复跑历史报告中的 568 项。双方均拒绝，
      候选均输出零字节。33 项候选判为禁用特性而 LLVM 判为操作数错误，开启全特性后两者
      编码一致。另 535 项候选判为操作数错误而 LLVM 判为缺特性，开启全特性后两者仍拒绝。
      输入见 `a64-final-acceptance.bdkene/formal-matrix/matrix-results.json` 的 `differences`。
      后续工作树回放在 58 个公开扩展、15 个 profile 上按各 matcher 谓词实际读取的特性位归并配置，
      核验了全部 87 类谓词的 223 个可达组合。独立 LLVM 17.0.6 与 XS 的 111 个正例字节及
      112 个拒绝一致。每组再附加非法操作数并重试，223 次均为零输出、操作数错误且重试结果一致。
      数据在本机 `~/projs/xda/tests/a64-delimiters.jLokJI/` 下的 `predicate-evidence.json` 和
      `double-errors.json`。每个组合选择一条见证指令。同图另跑 125,716 项数值边界、对齐和配置断言，
      其中 6,164 项仅细化了错误文本的范围；其余字段逐项一致，详见同目录 `matrix.json`。

- [x] 细分 SVE/SME 公开形式的匹配失败跨度和原因，独立验证剩余约束及配置组合。
      SVE/SME 对照覆盖七种配置、210 项 LLVM 结果。谓词寄存器、tied 源寄存器及矩阵行索引
      已与 LLVM 的错误起始字节逐配置对照。未配对的内存或寄存器列表界符由通用词法器定位，
      回归还断言错误原因与跨度长度。回归入口为 `tools/tests/a64_sve_sme_diagnostics.mjs`。
      通过 LLVM matcher 谓词选出 9,930 个 SVE/SME 形式。22,027 条拒绝控制涵盖其中 9,878 个形式，
      错误跨度命中 LLVM 错误位置、变异槽或未配对界符。另行对照 95 条输入后覆盖全部 9,930 个形式；
      其中 15 条错配界符由 LLVM 指向左括号、XS 指向右括号。逐条证据和收据分别见同目录
      `slot-locations.json`、`sve-supplement.json`、`sve-diagnostic-receipt.json`。

### X1. X86/x64 形式与前缀

- [x] 验证完整 64 位立即数的 LLVM InstAlias 已接入。LLVM 17.0.6 对照覆盖 Intel
      `mov`、AT&T `movq`、扩展寄存器、带符号 imm32 的上下界、64 位最高位和显式
      `movabs`。解码保留 `movabs` 或 `movabsq` 规范输出，32 位模式拒绝 64 位寄存器。
      持久回归为 `xs/tests/x64_movabs_alias.xs`。
- [x] 核验 LOCK、段覆盖、重复前缀、地址大小及模式组合。15 种前缀的 LLVM 17.0.6
      语境对照、139 个重复与 HLE 用例的 176 项断言，以及 5 类生成来源故障拒绝均通过。
- [x] 建立按编码族、opcode map、形式和 LLVM 特性谓词划分的 879 组覆盖矩阵。
      关联 17,855 个记录的纳入状态及解码、打印和编码证据，见
      `~/projs/xda/generated/x86-source-recheck.gidFDO/form-feature-matrix.json`。
- [x] BND 控制流前缀已联合发布（事务 joint-publication.cNEIck），26 个 UID、78 个模式/语法见证通过。独立候选通过三种模式的公开测试，默认策略双跑
      106,605 条（含 106,369 条编码语料、139 条前缀控制与 97 条别名证据）。唯一差异是三种
      模式的 `f2 c3` 由 INVALID 转为 UNSUPPORTED，仍消耗零字节。现有强制 F2 与 HLE
      控制保持通过。证据为 `~/projs/xda/generated/x86-bnd-replay.dknPEP/differences.json`。
      该候选仅支持显式 BND 前缀策略。LLVM 17 缺少 MPX 指令及 bounds 寄存器记录。
- [x] 重放已有 LLVM 17.0.6 源文本见证。946 个 EVEX、82 个 legacy 立即数和 12 个
      相对分支 UID 均有至少一条原码、解码长度、UID 和汇编字节全匹配的用例。总计重放
      11,396 条，逐条结果位于
      `~/projs/xda/generated/x86-source-recheck.gidFDO/{results,relative-result}.json`。
- [x] 复核剩余源文本、原码及前缀证据。审计分母为 17,855 个 LLVM 记录，其中 1,483 个
      内部或目标无关，16,372 个有生成执行入口。33,805 个 matcher 行均有转换。
      16,356 个非前缀 canonical UID 有历史独立解码证据。1,012 个 InstAlias 已有 matcher
      转换，旧语料证实 995 个输入的字节，另 17 个以 97 条新控制通过。JCC_1 已有别名控制。
      两个 moffs32 形式通过原码解码、UID、打印和直接编码验证，普通汇编文本与 LLVM 同样选择
      ModRM。REX64 覆盖独立汇编字节、长模式截断、配对指令及 32 位 DEC。15 种前缀
      均通过语境中的独立字节对照，LOCK、XACQUIRE、XRELEASE 的单字节 token 边界与 LLVM 一致。
      逐行差异包括 1,627 个 EVEX 16 位寻址样本的 disp8 缩放、12 个非长模式的 qword
      转换样本和 164 条直接立即数越界拒绝。LLVM 17 对代表性 16 位 EVEX 源码写入普通
      disp8，但对应解码按 EVEX 元组缩放。保留源文本和原码两种证据。
      清单与前缀报告位于 `~/projs/xda/generated/x86-uid-census.GMMIbn/census-95f-v2.json`
      及 `~/projs/xda/generated/x86-source-recheck.gidFDO/prefix-context-result.json`。

验收：基础 687、扩展 411、x64 51 和接口边界不回退；新增形式同时验证长度/文本/编码、
32/64 隔离、截断和禁用特性拒绝。不以助记符替换实现别名。

### R1. RISC-V 扩展覆盖

最终候选绑定 5,489 项物理与别名证据。27 个需要符号与 ELF 重定位的
公开伪指令形式均通过数值入口的诊断、零输出和 Context 恢复控制。对象汇编义务见 U1。
LLVM 17 对照见本机
`~/projs/xda/generated/rv-public-reloc-verification.fkHDpK/llvm17-object-controls.json`。

- [x] 核对 LLVM 17.0.6 物理记录的生成与消费者证据。1,445 个范围内记录均有独立用例。
      I 基础命令与 M/A/F/D/C/Zba/Zbb/Zbc/Zbs 的相关谓词和逐 UID 结果见
      `~/projs/xda/generated/rv-mode-recheck.BaogGh/extension-evidence.json`。
      持久边界回归覆盖 XLEN、E 寄存器约束、imm12 上下界、六种合法舍入和两个保留原码，
      并验证 D 隐含 F、仅启用 F 时拒绝 D。
- [x] 验证已生成的 RVV 物理规则、解码命名空间、特性谓词及数值伪指令。物理 profile
      对照覆盖生成目标，116 个解码谓词通过 426 条开关组合，包括 190 条拒绝和
      7 条合法替代 UID。数值伪指令与压缩优先级通过 LLVM 17.0.6 的 312 条物化用例和
      21 条专项展开。
- [x] 复核 1,445 个物理 UID 的 XLEN 与 E/I profile。RV32I/RV32E 各通过 1,236 条，
      RV64I/RV64E 各通过 1,364 条，覆盖长度、UID、文本及机器码。5,184 条文本与 LLVM
      17.0.6 一致，16 条经 LLVM 重汇编得到相同机器码。无显式 XLEN 限制的 1,155 个 UID
      均有双模式证据，另外 290 条反模式用例通过 UID 隔离、汇编对照和失败零输出检查。
      `xs/tests/riscv_operand_boundaries.xs` 覆盖 E 的 x15/x16 分界、imm12 边界和 ADDIW 的 XLEN 隔离。
      逐条报告位于 `~/projs/xda/generated/rv-mode-recheck.BaogGh/replay-result.json`。
- [x] 追加别名、禁用特性和上下文组合的独立证据。224 条别名输入匹配 LLVM 17.0.6
      机器码，特性开关组合全部通过。逐条报告位于
      `~/projs/xda/generated/rv-mode-recheck.BaogGh/{alias,predicate}-result.json`。

验收：正反例与 RV32/RV64 隔离齐全；基础/扩展 oracle 和已建立的混合流边界不回退。

### M1. ARM A32 / Thumb

公开 ARM Context 使用生成的固定匹配、编码、解码与打印。ADR、八条 MVE_VSHLL_imm\* 和
t2BFic（助记符 bfcsel）已补齐编码。102 项专项覆盖新编码、早期 Thumb 宽指令与 ADR 的
匹配到打印，并保留专项拒绝。独立大语料及合法记录总量分开计数。

最终数值候选覆盖 3,412 个物理记录、4 个 codegen 编码、267 个公开伪指令、829 个指令别名
和 120 个可单条验证的助记符别名。候选重放包括 385 条宽度用例、8,447 条物理用例和 2,353 条
别名用例，另有 82 条独立模式控制及 44 条 VPT 块外控制。候选的
`audit/evidence/arm-final-numeric-replay.json` 与 `audit/evidence/arm-vpt-scope.json`
保留复跑批次和证据摘要。

- [x] 补已开放 ARM 数值形式的 profile、操作数边界与诊断优先级矩阵。
      候选 `BAmkAF` 通过 392 项配置与边界控制、97 个谓词见证和 82 个模式验证。
      收据见 `~/projs/xda/tests/arm-bitfield-candidate.MDLHao/portable-runtime/arm-profile-current.json`。
      早期 Thumb 长度、分支和 PC 相对形式已有 60 项 LLVM 17.0.6 证据。
      CDE/GCP bank、VFP 系统寄存器选择和 Thumb2 寄存器对已有独立 profile 回归。

- [x] 联合验收并发布 ARM system STM/LDM 与解码路由修复。system STM 拒绝汇编 writeback，
      system LDM writeback 要求列表含 PC。44 条 LLVM 17.0.6 专项覆盖汇编、解码、文本和
      截断，解码路由门禁检出五类注入错误。规范语法 7,686 条、Capstone 拼写 7,333 条和
      四后端公开 Context 联合检查均通过。
- [x] 联合验收并发布 Thumb 寄存器列表约束。48 条 LLVM 17.0.6 专项覆盖 ARMv7-A
      和 ARMv7E-M 的普通 Thumb writeback 和栈别名。8 个受原模式诊断遮盖的反例现在返回
      `OPERAND_ERROR`。规范语法 7,686 条、Capstone 拼写 7,333 条和四后端公开 Context
      联合检查均通过。
- [x] 对参考差集中的四类边界建立可复跑的 LLVM 17.0.6 专项 `tools/tests/arm_reference_boundaries.mjs`。16 种 Rn 位模式中，零值解为 MOVr，其余解为 MOVr_TC；LLVM 源码匹配 MOVr_TC，产生零 Rn 的规范字节。通用和 Windows Thumb 解码均显示 `__brkdiv0`，LLVM 汇编拒绝该拼写而接受同码的 `udf #249`，XDA 接受内部拼写。四条 PACBTI 源码在 M-profile 验证通过，Thumbv7-A 拒绝。NaCl 与通用 triple 对 trap 产生不同机器码，通用 Context 将 NaCl 编码解为 UDF。22 条 XDA 结果及 LLVM 原始输出见 `~/projs/xda/tests/arm-reference-boundaries-jeFhdN/`。原 raw/preferred 722/723、numeric 716/717 是差集数量，其余形式由上一项跟踪。
- [x] ARM matcher 按 LLVM 谓词区分当前模式和其他模式的候选。A32 的非法 LDREXD 寄存器对返回
      `OPERAND_ERROR`，相同文本在 Thumb 正常编码，模式错误的 SWP 和 TBB 仍返回 `UNSUPPORTED`。
      LLVM 17.0.6 对照通过 340 条 profile 用例及失败零输出约束，7,686 条规范语法和
      7,333 条 Capstone 拼写的可解析用例均匹配机器码。ARM matcher 重复生成一致，ARM
      规则清单和 RISC-V matcher 与基线一致。
- [x] 联合验收并发布 ARM 范围诊断修复，仅当前模式候选提供范围证据。1,491 条差分中
      67 条 A32 错误从 `RANGE_ERROR` 改为 `OPERAND_ERROR`，所有成功编码一致。
      Thumb 边界、错模式、禁用特性和错误后复用的持久回归通过。规范语法 7,686 条、
      Capstone 拼写 7,333 条及四后端公开 Context 联合检查通过。

联合事务 `joint-publication.beiDFj` 已安装 Thumb 存储 PC 基址检查、ARM 整数范围诊断与 RV32 XLEN 移位限制。对照记录包括 LLVM 汇编接受但解码拒绝的三种 PC store、1,491 条 ARM 相邻范围控制及 9 条 RISC-V 专项。包含 A64 延迟初始化的正式运行图通过 clean XS 同进程的 20 组公开回归、四目标 smoke 与安装后校验。

验收：生成可复现，默认/扩展/错误模式测试齐全后才宣布接入；结构 pack 生成不算运行时支持。

### C1. 核心类型、状态与诊断

公共 PC、立即数和内存位移使用 U64；字节缓冲区的偏移和消费长度使用 USize。
A64 的直接分支按 64 位地址回绕计算目标差，之后检查指令字段的范围与对齐。
A32/Thumb 先校验 32 位地址，再按架构 PC 偏置（A32 加 8，Thumb 加 4，
Thumb 交换分支另做字对齐）计算 32 位差值。RV32 和 X86 的 Real16/Protected32
入口拒绝高于 `0xffffffff` 的起始地址。RV64 与 Long64 接受完整 U64 起始地址。
汇编范围错误返回空字节，解码范围错误消费零字节。

- [x] 公共 MC 使用架构枚举 union；四目标 formatter 和 A64/X86 直接 encoder 拒绝外架构身份。37 模块联合发布并校验（joint-publication.AnjCEI）。
- [x] A64 的操作数、匹配、编码、打印及规则 helper 已迁入 arch/aarch64，生成器同步切换导入路径，维护事务 `joint-publication.AAMOaO` 已安装并复核。四架构公共 API 的 20 组、ARM 独立 102 例、X86 106,605 例、统一 CLI 和四目标性能探针均通过。
- [x] 明确固定宽度地址、位移溢出/回绕及立即数契约，验证公共入口在 32、64 位宿主的边界。
      A64 词法器将完整整数字面量交给 U64 常量求值器。两种字长的 parse_uint 已核验最大值和溢出边界。
      WASI32 的 class 字段、函数返回、嵌套 union 及 MC 操作数扩容均保留高字。原生 OHOS64
      通过定宽整数 13 项、公共 API 20 组及 A64 分支高地址回绕、溢出零输出和失败后复用。
      在候选 `joint-candidate.gklkEk` 上，WASI32 的 MSAMX 通过完整 A64 PC 相对地址回归和全函数 MA 校验。
      这次修复了 MSAMX 在 Coerce 的 Dsv 分支丢失元素类别引起的根表错误；原生 MSAMX 库测试 689 项通过。
      WASI32 回归触发 10 次 GC；四架构公共 smoke 和全函数 MA 校验均通过。WASI32 的 MSAMI
      使用与宿主标准库构建相同的 VM 容量，也通过完整 A64 PC 相对地址回归。嵌入式默认
      512 寄存器配置运行该回归会报告栈溢出。修复前后日志在本机 `~/projs/xda/tests/current-width.ILeLKc/`，
      原始高字复现见 `~/projs/xda/generated/fixed-width-c2.PEcmHM/wasm32-boundary.tsv`。
      另行尝试将 `public_api.xs` 的 24 组公共回归合并进同一个 WASI32 编译进程时，线性内存分配失败；
      上述四目标 smoke 和定宽边界回归的通过结果只覆盖各自入口。后续 WASI32 分为六组运行，五组
      直接通过，第 2 组将测试地址字面量显式标注为 U64 后通过。原始隐式宽度 verifier 失败保留在 XS 工具链侧。
      在 `joint-candidate.nKcOpd` 的全部 128 份 XS 运行时源码和两处修订测试上，24 组公共回归
      分为六批再次通过，均报告 32 位 VM。运行时与测试绑定见 `~/projs/xda/tests/wasi32-final-nKcOpd.eKnGaA/candidate-binding.json`。
- [x] 四目标公共汇编、解码及配置失败返回类型化诊断，区分操作数、范围、禁用特性、未实现 helper 和六种配置错误，并保留输入字节/文本位置、地址或扩展索引。维护事务 `joint-publication.PkOjlc` 已安装并验后校验；四目标定位和同 Context 恢复、A64 TLS 9 个 LLVM 控制、RISC-V 重定位及统一 CLI 通过。尚未提供操作数索引的 matcher 使用整条指令跨度；format 仍返回字符串。各形式的原因覆盖由 A1/A2 及 ARM 验收项继续跟踪。
- [x] A64 在首次汇编时构造并缓存 matcher，创建后只解码或打印时跳过该成本。五对交错测量的创建中位 33.362→3.661 ms，首次汇编 2.222→31.445 ms（含握手）。独立协程各自持有 Context 的交错执行、失败恢复、输出隔离及上游阶段 smoke 通过。单 Context 维持顺序使用。报告见 `~/projs/xda/tests/a64-purpose.gHaCbB/compare.json`。

验收：接口/模式/结果隔离通过；错误路径无部分结果，不引入字符串适配或魔数分派。

### T1. 工具链、独立验收和性能

- [x] 在 OHOS 上的 Debian 12 ARM64 虚拟机中，用 GCC 12 和标准 LLVM CMake/Ninja 路径完成 265 步构建。生成的 llvm-tblgen 报告 LLVM 17.0.6，帮助列出定制后端。构建日志位于本机 `~/projs/xda/tests/debian-cmake.DjkgaA/guest-resume.log`。跨系统生成内容的比对单独核验。
- [x] A64 record oracle 已扩充独立 LLVM 17.0.6 逐记录验收。88 条正例分别核对 llvm-mc 生成的机器码、该工具从原码独立解出的 MCInst ID、llvm-objdump 规范文本及 XS 重汇编结果；39 条拒绝和 2 条严格输入控制通过。逐条证据见 `~/projs/xda/tests/a64-record-OdkKlO/{cases.json,actual.tsv}`。其他目标与完整覆盖仍按各架构待办验收。
- [x] C1 拆分前固定快照三轮性能报告见 `~/projs/xda/tests/performance.FfPiab/report.json`。冷编译中位 478.154 秒，峰值 RSS 中位 4,927,800 KiB；页缓存未清理，宿主有并行负载。
- [x] 四个目标的直接静态导入通过隔离验证（`static-imports-CMbiIa`）。统一 CLI `node tools/xda.mjs asm|dis` 提供目标、模式、特性、地址与版本化 JSON 输出。端到端 `cli-tests-PlKlLg` 已使用预编译的 C1 worker 验证 stdin/file、Thumb 混合长度、截断、缺失特性、非法字节输入、64 位地址上界及退出状态。
- [x] 在空根 `~/projs/xs/target-xda-clean.PKdofF` 离线重建 release XS。编译器枚举/方法归属及 A64 生成回归通过。公开 API 的全部 20 组通过（`public-api-boundaries.afHMFH/public-api.log`）。独立 LLVM 17.0.6 对照通过基础 687、扩展 411、x64 双向 51 条（`~/projs/xda/tests/clean-release-oracles.oFojMC/`）；X86 规范文本用 llvm-objdump 取得。Capstone/Keystone 原始输入重放 4,403 条全部解码且重汇编机器码相符，11 条 Capstone 文本差异保留在 `upstream-tests/full-kCLmbb`。

验收：不靠伪造字段或枚举转换回避工具链问题；性能与独立 oracle 均可复现。

### G2. 生成发布保证

- [x] 联合发布支持持久事务恢复与协作读取者隔离，保证范围、fsync 和 rename 前提见 `tools/GENERATION.md`。已在不同设备的仓库和 journal 间实测 SIGKILL 后恢复旧版本、重试提交新版本；物理掉电未实测。
- [x] `tools/tests/joint_publication.mjs` 的故障注入和并发读写测试通过；跨设备报告目录为 `~/projs/xda/tests/joint-publication-KlclmH`。

已有普通失败回滚和安装互斥不在待办重复列出。验收测试不得污染正式源码，恢复证据保留在外部。

## 字节码迁移基线：DEX、JVM Class、OpenHarmony ABC

容器解析、指令反汇编和指令汇编接口分别从 `obj`、`xdis` 和 `xasm` 下的对应模块导入。
此范围独立于上述 LLVM 四后端；字节码 ISA 来自对应格式规范和固定生成来源，
不声称由 LLVM TableGen 提供。原 `../usecases/xre` 保持不变，运行不依赖该目录或 XNI。
共享有界读取器已修复子区间 seek、失败读取和 LEB 位宽问题；DEX 分支规则、MUTF-8、
JVM 常量池描述符和版本、ABC ISA 版本均增加了审核回归。生成 XS 通过生成器修改并再生。

主 agent 已独立运行 `tools/tests/bytecode.sh`，包括三格式真实样本、独立编码 golden、
15 个 Class 文件、公开入口与失败隔离；带固定 `ABC_UPSTREAM` 的检查同时验证三套 ISA
再生成、ABC 332 种形式的 664 个 golden 以及 2460 个截断输入。上述结果为默认 MSAMI；
MSAMX 的 Class/ABC 聚合测试遇到工具链 Roots admission 错误，复现已记入 XS 的 TODO。
接口、来源和复跑参数见 [字节码说明](tests/obj/README.md)。

格式解析的结构有效不等于完整 VM 验证。汇编器输出单条指令或显式 payload 字节；
完整容器重写、常量池重排及文件签名重算不在本次接口范围，DEX SHA-1 签名未验证。

ABC 使用固定 OpenHarmony 官方 Ruby 启动器、ISAPI 与官方 YAML 生成常量位偏移的编解码函数。
ERB 后端与 Ruby 再生检查见 [ABC 说明](tools/isa/ABC.md)。

## 暂缓范围

- 后续 LLVM 版本通过更新后端接入，不引入兼容文本解析器。
- 对象汇编 v1 的输出为单个 `.text` 段的字节和 ELF 重定位记录，详见 U1。完整 ELF 文件序列化、用户标签布局和分支松弛留待后续实现。
- 大端及完整高级扩展需各自闭环；非 OHOS 宿主在实际构建验收前不宣布支持。

## 每次变更的完成门槛

1. 运行对应最小测试集合，注明工具版本、范围、已有失败和未运行项；往返不能替代独立 oracle。
2. 生成变更同时包含后端/模板与再生验证；两次输出一致，暂存编译成功后才发布。
3. 检查实际提交树与忽略项，排除构建产物/下载/日志，不强制加入 build/ 本机文档。
4. 更新当前基线与剩余待办；不追加重复历史、不把计划或部分实现勾选为完成。

## XS 源码目录

- `xs/xda/xasm/`、`xs/xda/xdis/` 分别放汇编、反汇编驱动及 JVM、Dalvik、Ark 字节码入口。原生目标继续通过 `api.Context` 选择模式和特性。
- `xs/xda/isa/<平台>/` 放平台指令规则与实现。LLVM TableGen 生成模块位于 `xs/xda/gen/<架构>/`。
- `xs/xda/obj/{class,dex,abc}/` 放容器结构和读取逻辑，`obj/common/` 放共享读取原语，`obj/elf/` 放 ELF32/ELF64 文件解析、节与段的详细结构，以及重定位和汇编片段模型。
