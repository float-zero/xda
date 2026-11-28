# XDA execution pack 2.1 / ABI 8

源为 LLVM 17.0.6 RecordKeeper / CodeGen，X86 操作数位置由 RecognizableInstr 推导，
ARM 和 RISC-V 位映射来自 Inst 的常量/变量位。X86 条件助记符取自 InstAlias。
ARM 条件和标志打印片段由 LLVM 打印模型和条件 helper 降级。

## 头（48 字节）

magic 为 ASCII `XDAEXEC2`，其后十个 u32 little endian 字段：

| 偏移 | 字段 | 合法值 |
| --- | --- | --- |
| 8 / 12 | schema major / minor | 2 / 1 |
| 16 | arch | 2=X86，3=ARM，4=RISCV |
| 20 | LLVM | 0x110006 |
| 24 | helper ABI | 8 |
| 28 | capability | 3=decode + encode |
| 32 | 记录数 | 1..65536 |
| 36 | payload 长度 | 文件长度减 48 |
| 40 | payload FNV-1a 32 | 必须一致 |
| 44 | 来源 FNV-1a 32 | 规范化 RecordKeeper 文本 |

总大小上限 16MiB；整数使用规范 unsigned LEB128，最大 64 位。
字符串为长度加 ASCII 字节，上限 4096 字节，只允许可打印 ASCII 和 tab。

## 顺序 payload

1. 特性 Atom 数量（1..4096），32 字节特性模型 SHA-256，按目标本地 ID 1..N 排列的
   LLVM Record 名。ID 0 保留给 Unknown。
2. 谓词数量（1..65536）及依拓扑顺序排列的节点，详见下节。
3. 寄存器名数量和列表，序号与 LLVM 枚举一致，0 为无寄存器。
4. 九组各 32 项的寄存器编码映射：byte 无 REX、byte 有 REX、word、dword、qword、
   固定宽度目标的整数寄存器、RV FPR32、RV FPR64、X86 VR128。ARM 在整数寄存器组使用 0..15。
   RIP 不占用 RAX 的编码位置。
5. 别名数量及 `(name, register_id)` 列表。
6. 指令：`opcode, modes, predicate, size, form, mask, value, byte, map, prefix, rex, opsize`，
   然后语法命令数量、命令，操作数数量及操作数。X86 和 RISC-V 的 mode 位 1=32，2=64。
   ARM 每行限定一种模式，1=A32（4 字节），2=Thumb（2 字节或 4 字节，宽指令要求 Thumb2）。
   定长编码的 X86 专用字段均为 0。
7. 语法命令：wire tag 0 携带字面文本，tag 1 携带操作数序号；读取边界立即转换为
   `syntax.Command.Literal(Str) / Operand(USize)` union。没有占位符语言。
8. 操作数：`source, width, signed, shift, relative, kind, bank, bias, allowed, nonzero, bit_count`，
   后接 `bit_count` 对 `(instruction_bit, operand_bit)`。

source 是封闭 ABI：0=固定提取，1=ModRM.reg，2=ModRM.rm，3=opcode register，
4=立即数，5=tied，6=XLEN 立即数，7=条件常量，8=fence，9=舍入模式，
10=固定操作数，11=压缩 LUI，12=零偏移间接寄存器，13=A32 修饰立即数，14=Thumb 修饰立即数。
ARM 允许 0/5/7/13..25。7 表示已展开到固定编码的条件或标志，无运行时绑定。
13/14 仅用于各自模式的 4 字节编码，操作数为 32 位立即数，`signed/shift/relative/bias/nonzero` 均为 0。
其 12 个绑定完整覆盖编码立即数字段的第 0..11 位，由目标 helper 在 32 位值和编码字段间转换。
ARM 位映射不得覆盖固定指令位，也不得在指令位上互相覆盖。寄存器使用整数组及 16 位允许掩码，
tied 引用普通寄存器操作数。

| source | 模式 | 字节长度 | 位宽 | 符号 | shift |
| --- | --- | --- | --- | --- | --- |
| 15 A32 branch | A32 | 4 | 26 | signed | 1 或 2 |
| 16 Thumb branch | Thumb | 2 | 7 / 9 / 12 | unsigned / signed / signed | 1 |
| 16 Thumb branch | Thumb | 4 | 21 | signed | 1 |
| 17 Thumb long branch | Thumb | 4 | 25 | signed | 1 |
| 18 Thumb exchange branch | Thumb | 4 | 25 | signed | 1 |

分支是立即数 kind，PC 基准由 source 决定，wire 的 `relative`、`bias` 和 `nonzero`
均为 0。映射覆盖归一化字段第 0 到 `width - shift - 1` 位，source 18 的位 0 隐含为零。
Thumb 长分支的 J1/J2 与符号位转换由通用目标 helper 完成。

| source | 模式 | 字节长度 | 位宽 | shift | 绑定目的位及允许基址 |
| --- | --- | --- | --- | --- | --- |
| 19 A32 immediate memory | A32 | 4 | 17 | 0 | 位 0..11 为幅值、位 12 为加减、位 13..16 为基址；基址掩码在 0xffff 内 |
| 20 Thumb immediate memory | Thumb | 4 | 17 | 0 | 位 0..11 为幅值、位 13..16 为基址，隐含加法；基址掩码在 0x7fff 内 |
| 21 Thumb scaled memory | Thumb | 2 | 8 | 0..2 | 位 0..2 为基址、位 3..7 为缩放前的幅值；基址掩码为 0xff |
| 22 Thumb SP-relative memory | Thumb | 2 | 8 | 2 | 位 0..7 为缩放前的幅值；基址掩码为 1 << 13 |

访存采用 kind 3 和整型寄存器组，`signed`、`relative`、`bias` 和 `nonzero` 为 0。
缩放只应用于位移幅值。运行时 ARM 地址表示保留加减方向，包括负零。

| source | 模式 | 绑定目的位掩码 | 操作数 |
| --- | --- | --- | --- |
| 23 ArmShiftImmediate | A32 | 0xfef | 立即数移位 |
| 24 ArmShiftRegister | A32 | 0xf6f | 寄存器移位 |
| 25 ThumbShiftImmediate | Thumb | 0xfef | 立即数移位 |

移位采用 kind 5、整型寄存器组、4 字节编码及宽度 12；`signed`、`shift`、`bias`、
`relative`、`nonzero` 全为 0。目的位仅表示归一化字段，不能覆盖指令固定编码位。
基寄存器允许掩码由 LLVM 操作数类导出。A32 立即数/寄存器编码的固定 bit4/bit7 由后端验证。
运行时使用 `ArmShiftedRegister` 和类型化移位量及方向，显示名由 ARM 生成模块提供。

kind：1=寄存器，2=立即数，3=内存，4=tied，5=移位寄存器；wire 边界转换为具名枚举。
运行时 `operand.Value` 区分 Register、Immediate、Memory、ArmMemory 和 ArmShiftedRegister；
编码使用 Fixed/X86 union。

## 特性模型与谓词

2.0 / ABI 7 引入目标本地特性 ID 和谓词节点；2.1 / ABI 8 扩展 ARM 移位寄存器。
校验器拒绝旧 major/minor 和 ABI。模型摘要覆盖
目标、按 ID 排列的 Record 名与公开名、公开选择及隐藏角色、LLVM Implies、profile 根与
`all_features` 的可选集合。校验器用同目标生成模块的摘要、计数和 Record 名核验输入。

| wire tag | 节点 | 参数 |
| --- | --- | --- |
| 0 | Always | 无，且只能位于 node 0 |
| 1 | Feature | Atom ID 1..N |
| 2 | Not | 单一子节点 ID；Not(Always) 表示假 |
| 3 | All | 元数及严格递增的子节点 ID |
| 4 | Any | 元数及严格递增的子节点 ID |

All/Any 元数为 2..64，所有子节点 ID 必须早于父节点，单个节点的最大深度为 64
（叶节点为 0），总子引用上限为 1048576。构建期后端归并等价生成节点；校验器要求同一个
All/Any 内部子引用唯一，允许不同 ID 表达相同谓词。行只引用合法谓词 ID；ARM 宽 Thumb 行
在 Thumb2 为假时必须可证明不可用。

`-gen-xda-features-xs` 从 LLVM SubtargetFeature 生成身份与 Implies 传递闭包。公开选择使用
目标具名扩展，profile 与 CPU/编译器偏好、执行模式分开。`all_features` 只启用公开扩展
集合。AssemblerCondDag 的 all_of/any_of/not 由后端降低，未知原子不会因否定变为可执行；
只保留已知可以证明的 OR 分支。编译器在 Context 初始化时用生成的 XS 函数计算谓词缓存，
热路径只查询 Bool 结果，pack DAG 由构建期校验器读取。

X86 map 的 wire 值 0/1/2/3 转换为 Primary/Escape0F/Escape0F38/Escape0F3A。
prefix 4 表示 LLVM OpPrefix PS 所需的无强制前缀策略，与常规无前缀的 tag 0 区分；
16 位操作数 forms 把 0x66 作为宽度选择。prefix 5 进一步标识后端已核验的宽度族，
仅用于 64 位模式、REX.W、固定操作数尺寸并具有整型寄存器组中 64 位寄存器操作数的行。
后端根据同族 PS 16 位记录验证冗余 0x66 可以作为被 REX.W 覆盖的尺寸前缀；
pack 校验器检查行的模式和操作数形态，协议未编码同族记录之间的链接。
机器的前缀检查直接使用生成的类型，不通过特性谓词推断。

模型更新用 `sh tools/gen_features.sh --install`，先暂存四份特性模块及三目标依赖的执行
模块，校验并编译全部候选，再在同一发布事务内安装。`--stage-exec` 只生成完整候选。
模型一致时，`gen_exec.sh <target> --install` 支持单独发布执行模块，在暂存校验与持发布锁
阶段各核对同目标已发布的 feature 模块。
X86 同一 opcode/prefix/form 的 REX.W=0/1 变体由后端判别；没有 W=1 对应变体的
WIG SIMD 仍可忽略 REX.W，不用助记符特例表区分。

## 直接代码生成与验证

RISC-V 同一规范化记录经 `-gen-xda-native` 生成 `gen/riscv/native.xs`。
后端合并连续位段，输出掩码判断、移位表达式、寄存器范围校验、符号扩展和 tied 赋值。
解码不再遍历操作数描述或逐位映射。字符串只表示实际汇编文本。
X86 同样生成 native.xs：按 opcode map/byte 分桶，直接调用操作数提取函数，
同形函数体在后端合并。通用 prefix/form 检查和 ModRM/SIB 字节读取留在 machine.xs；
运行时不遍历指令/操作数描述。RIP/EIP 角色由 LLVM 寄存器 ID 指定，不比较显示名。
ARM 共用定长代码生成，按指令模式调用 A32/Thumb 修饰立即数 helper。A32 按小端字读取，
Thumb 宽指令按两个小端半字读取，首半字进入规范化指令位 31..16。

`validate_exec.xs` 现仅完整验证 pack，真正的 XS 源码由 `-gen-xda-exec-xs` 直接生成。
有界读取与 wire 标签转换位于 `xs/tools/tbl/exec_pack.xs`、`exec_wire.xs`，不进入运行时。拒绝头部不匹配、坏 checksum、超大计数、
非规范/溢出 varint、非法字符、越界引用、未知标签、非法 helper 参数、tied 链和尾随内容。
`gen_exec.sh` 核对校验器报告的目标，重复生成 pack 和源码并比较，编译暂存模块且执行已知指令后再发布。
同一目标的 decode/native 两个模块共同回滚；manifest、SHA256SUMS 覆盖生成物。禁止同架构并发发布。
脚本只做文件/命令编排，不解析表内容。

## 范围

- X86 32/64：normal encoding 主 map/0F/0F38/0F3A map，整数、CMOV、首批 SSE/SSE2/SSE3/SSSE3/SSE4.1/SSE4.2，Intel 文本。
- RV32/RV64：I/M/A/F/D/C/Zba/Zbb/Zbc/Zbs 已导出形式，2/4 字节长度，不展开指令别名。
- ARMv7 小端 A32、Thumb 和 Thumb-2 接入首批整数指令，包括条件和标志变体、已导出的普通及
  修饰立即数形式、数值地址 PC 相对分支和立即数基址访存。IT 状态、其他寻址与分支形式、
  复杂寄存器及浮点/SIMD helper 仍待覆盖。
- 三个架构均接入表驱动汇编；基础特性默认开启，extensions/all_features 控制扩展。
- 未支持谓词在构建期排除。RV V、AVX/EVEX、16 位寻址、segment/LOCK 等未覆盖。
- 不宣称完整 ISA 或全部 LLVM helper；实际验证范围见测试报告。
