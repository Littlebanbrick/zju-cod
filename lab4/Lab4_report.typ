// COD 实验报告 —— Lab 4：单周期 RV32I CPU
// 本文件基于 report_template.typ 撰写

// ===== 全局样式 =====

#show raw.where(block: true): set block(
  fill: luma(250),
  inset: 6pt,
  radius: 3pt,
)
#show raw.where(block: true): set text(
  size: 9pt,
  font: ("Courier New", "NSimSun", "SimSun", "Microsoft YaHei UI"),
)
#show raw.where(block: false): set text(
  font: ("Courier New", "NSimSun", "SimSun", "Microsoft YaHei UI"),
)
#show raw.where(block: true): set par(leading: 1.15em)

#show table: set table(stroke: 0.2pt)
#show table.cell: set text(size: 12pt)
#show table.cell: set par(leading: 0.3em, spacing: 0.5em)
#show table.cell.where(y: 0): set block(above: 0.5em, below: 0.5em)

#show math.equation.where(block: true): set text(size: 12pt)
#show math.equation.where(block: true): it => block(
  fill: luma(245),
  inset: 8pt,
  radius: 3pt,
)[#it]
#show math.equation.where(block: false): set text(size: 12pt)

#set page(
  paper: "a4",
  margin: (left: 2.4cm, right: 2.4cm, top: 2.4cm, bottom: 2.8cm),
  numbering: "1",
  number-align: bottom + center,
  header: context [
    #text(size: 12pt, fill: gray.darken(25%))[ZJU / Computer Organization]
    #h(1fr)
    #text(size: 12pt, fill: gray.darken(25%))[#datetime.today().display("[month repr:short] [day], [year]")]
  ],
  footer: context align(center)[
    #text(size: 11pt, fill: gray.darken(50%))[#counter(page).display()]
  ],
)

#set text(
  font: ("Times New Roman", "Georgia"),
  size: 14pt,
  lang: "en",
)
#set par(
  justify: true,
  first-line-indent: 0em,
  leading: 0.75em,
  spacing: 1em,
)

#set heading(numbering: none)
#show heading.where(level: 1): it => [
  #text(size: 20pt, weight: "bold", it.body)
  #v(0.35em)
]
#show heading.where(level: 2): it => [
  #v(0.55em)
  #text(size: 15pt, weight: "semibold", it.body)
  #v(0.25em)
]
#show heading.where(level: 3): it => [
  #v(0.35em)
  #text(size: 13pt, weight: "semibold", it.body)
  #v(0.15em)
]

#show figure.caption: it => [
  #set text(size: 10pt, fill: gray.darken(40%))
  #it.supplement
  #context it.counter.display(it.numbering)
  #it.separator
  #it.body
]

// ===== 封面 =====
#align(center + horizon)[
  #v(0%)
  #text(size: 35pt, weight: "bold")[
    Lab 4
    \
    单周期 RV32I CPU
  ]
  #image("../icon_ZJU.png", width: 40%)
  #v(2em)
  #text(size: 20pt)[作者：王传宇 3250102681]
  #v(0.5em)
  #text(size: 20pt)[指导教师：杨坤]
  #v(0.5em)
  #text(size: 20pt)[时间：2026-11-19]
  #v(0.5em)
]

#pagebreak()

// ===== 正文 =====

= 一、实验基本信息

#figure(
  table(
    columns: (auto, 1fr),
    align: (left + horizon, left + horizon),
    table.header([项目], [内容]),
    table.hline(),
    [课程名称], [计算机组成],
    [实验名称], [单周期 RV32I CPU],

    [前置实验], [Lab 1（ALU、RegFile）、Lab 2（SoC 实验环境）],
    [实验器件], [xc7a100tcsg324-1（Nexys A7）],
    [开发工具], [Vivado],
  ),
  caption: [实验基本信息],
  supplement: [表],
  kind: table,
)

= 二、实验目的

参照实验文档。

= 三、实验环境与 Lab 2 复用关系

== 3.1 硬件复用边界

Lab 4 复用 Lab 2 的完整板级 SoC，需要完成的只有 `SCPU` 内部的数据通路、主控制器与 ALU 译码、指令扩展和简化中断控制。因此仿真只需要 `SCPU`、`ROM_D`、`RAM_B` 三个模块，上板时再把 `SCPU` 放回 Lab 2 的完整 SoC 中。

== 3.2 CPU 外部接口

`SCPU` 保持与 Lab 2 兼容的存储器/总线接口，并增加中断与调试接口。`debug_regs` 的约定为 `debug_regs[32*i +: 32] == x_i`，其中 `x0` 恒为 0。这样只需一根 1024 位总线，就能把 32 个通用寄存器逐级引到 VGA 或 testbench，避免手工连接。

== 3.3 存储器初始化

所有程序和数据均以 `.mem` 文件提供，由 `$readmemh` 初始化：

#figure(
  table(
    columns: (auto, auto, auto),
    align: (center + horizon, center + horizon, center + horizon),
    table.header([汇编源], [机器码], [阶段]),
    table.hline(),
    [`I_mem_4.S`], [`I_mem_4.mem`], [Lab 4.2],
    [`I_more.S`], [`I_mem_more.mem`], [Lab 4.3],
    [`I_more_INT.S`], [`I_mem_INT.mem`], [Lab 4.4],
  ),
  caption: [测试程序与机器码的对应关系],
  supplement: [表],
  kind: table,
)

#pagebreak()

= 四、实验内容

本实验分四个阶段：Lab 4.1 数据通路（不单独验收）、Lab 4.2 控制器与基础指令（检查点 `PC = 0x70`）、Lab 4.3 指令扩展（`PC = 0xa4`）、Lab 4.4 简化中断（`PC = 0xc4`）。代码上使用一个统一工程，按阶段逐步增加功能。

== 4.1 数据通路

=== 4.1.1 整体结构

单周期 CPU 在每个时钟周期内完成一条指令的全部工作。`DataPath` 把 PC 寄存器、三个加法器、寄存器堆、立即数生成、ALU、写回选择器和下一 PC 选择器连成一条组合通路，控制器只负责给出八个控制信号。

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (left + horizon, left + horizon, left + horizon),
    table.header([环节], [实例], [作用]),
    table.hline(),
    [PC 寄存器], [`REG32 u_pc`], [每个时钟沿更新为 `PC_next`，输出即 `PC_out`],
    [PC+4], [`add_32 u_pc4`], [顺序执行的下一地址，也是 `jal`/`jalr` 的写回值],
    [PC+imm], [`add_32 u_pcb`], [`beq`/`bne`/`jal` 的目标地址],
    [rs1+imm], [`add_32 u_jalr`], [`jalr` 的寄存器间接目标],
    [立即数], [`ImmGen u_immgen`], [五种格式的位拼接与符号扩展],
    [寄存器堆], [`Regs u_regs`], [两个组合读口、一个同步写口],
    [ALU 的 B 口], [`MUX2T1_32 u_alusrc`], [`ALUSrc_B` 选 `R2` 或 `Imm`],
    [运算], [`ALU u_alu`], [10 种运算，并给出 `zero`],
    [写回], [`MUX4T1_32 u_wb`], [`MemtoReg` 四选一],
    [异常单元], [`RV_Int u_rint`], [产生 `mepc`、`mtvec`、`trap`],
  ),
  caption: [数据通路的组成],
  supplement: [表],
  kind: table,
)

=== 4.1.2 控制编码约定

#figure(
  table(
    columns: (auto, 1fr),
    align: (left + horizon, left + horizon),
    table.header([信号], [编码]),
    table.hline(),
    [`ImmSel[2:0]`], [`000` U，`001` I，`010` S，`011` B，`100` J],
    [`MemtoReg[1:0]`], [`00` ALU，`01` RAM，`10` PC+4，`11` 立即数],
    [`Jump[1:0]`], [`00` 普通/分支，`01` jal，`10` jalr],
    [`Branch` / `BranchN`], [分别表示 beq / bne],
  ),
  caption: [控制信号的编码约定],
  supplement: [表],
  kind: table,
)

#pagebreak()

ALU 控制编码：

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    table.header([编码], [运算], [编码], [运算]),
    table.hline(),
    [`0000`], [AND], [`1001`], [SLTU],
    [`0001`], [OR], [`1100`], [XOR],
    [`0010`], [ADD], [`1101`], [SRL],
    [`0110`], [SUB], [`1110`], [SLL],
    [`0111`], [SLT], [`1111`], [SRA],
  ),
  caption: [ALU 控制编码],
  supplement: [表],
  kind: table,
)

=== 4.1.3 立即数生成

RV32I 的立即数位序较为复杂，五种格式的拼接方式如下：

```verilog
U: {inst[31:12], 12'b0}
I: {{20{inst[31]}}, inst[31:20]}
S: {{20{inst[31]}}, inst[31:25], inst[11:7]}
B: {{20{inst[31]}}, inst[7], inst[30:25], inst[11:8], 1'b0}
J: {{12{inst[31]}}, inst[19:12], inst[20], inst[30:21], 1'b0}
```

其中 B 型与 J 型的最低位固定为 0，因为跳转目标一定 2 字节对齐；U 型不做符号扩展，低 12 位直接补 0。

=== 4.1.4 ALU 输入与写回

```verilog
alu_b = ALUSrc_B ? imm : rs2_data;
```

写回选择由 `MemtoReg` 决定：

#figure(
  table(
    columns: (auto, 1fr),
    align: (center + horizon, left + horizon),
    table.header([`MemtoReg`], [写回数据]),
    table.hline(),
    [`00`], [ALU 结果],
    [`01`], [RAM 读出数据],
    [`10`], [PC + 4],
    [`11`], [立即数（`lui`）],
  ),
  caption: [写回数据的选择],
  supplement: [表],
  kind: table,
)

`lw`、`sw`、`jalr` 都需要 ALU 做加法来生成地址或跳转目标，因此这三条指令的 `ALU_Control` 均为 `ADD`。

=== 4.1.5 分支与跳转

```verilog
wire branch_taken = (Branch & zero) | (BranchN & ~zero);
wire [31:0] JALR_tgt = {JALR_sum[31:1], 1'b0};
```

`Branch` 与 `BranchN` 表示“当前指令是 beq / bne”，是否真的跳转由 ALU 的 `zero` 决定，两者在数据通路里合成——控制器没有 `zero` 输入，无法独自判断分支是否成立。

下一 PC 的选择按下表优先级进行：

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (center + horizon, left + horizon, left + horizon),
    table.header([优先级], [条件], [下一 PC]),
    table.hline(),
    [1], [`mret`], [`mepc`],
    [2], [异常/中断（`trap`）], [`mtvec`],
    [3], [`jal`], [`PC + imm_J`],
    [4], [`jalr`], [`rs1 + imm_I`，清 bit0],
    [5], [分支且条件成立], [`PC + imm_B`],
    [6], [其他], [`PC + 4`],
  ),
  caption: [下一 PC 的选择优先级],
  supplement: [表],
  kind: table,
)

=== 4.1.6 单周期时序注意事项

寄存器堆为同步写、组合读，PC 与寄存器堆都在时钟上升沿更新。因此检查波形时：

+ `PC_out` 表示当前正在执行的指令地址；
+ 当前指令写入的通用寄存器，在 PC 离开该指令之后才会更新。

这一点与 Lab 4.2、Lab 4.3 的检查点直接相关：`0x70` 处的 `jal x26, loop` 与 `0xa4` 处的 `jalr x25, x24, -160`，其写回动作发生在 PC 离开检查点之后，所以 testbench 在检查点后一个周期才比较寄存器。

== 4.2 控制器与基础指令

=== 4.2.1 基础指令集

Lab 4.2 支持 17 条指令：R 型 `add`、`sub`、`and`、`or`、`xor`、`slt`、`srl`；I 型 `addi`、`andi`、`ori`、`xori`、`slti`、`srli`、`lw`；S 型 `sw`；B 型 `beq`；J 型 `jal`。

控制器采用两级译码：第一级按 `Opcode` 决定指令大类并给出控制信号，第二级按 `{Fun7, Fun3}` 或 `Fun3` 决定 `ALU_Control`。`case` 开头先把所有输出赋默认值（不写、不跳、不访存），避免综合出锁存器。

#pagebreak()

=== 4.2.2 主控制真值表

#figure(
  table(
    columns: (auto, auto, auto, auto, auto, auto, auto, auto),
    align: center + horizon,
    table.header([指令], [`ImmSel`], [`ALUSrc_B`], [`MemtoReg`], [`Jump`], [`RegWrite`], [`MemRW`], [`ALUop`]),
    table.hline(),
    [R 型], [`000`], [0], [`00`], [`00`], [1], [0], [R 译码],
    [`lw`], [`001`], [1], [`01`], [`00`], [1], [0], [ADD],
    [`sw`], [`010`], [1], [`00`], [`00`], [0], [1], [ADD],
    [`beq`/`bne`], [`011`], [0], [`00`], [`00`], [0], [0], [SUB],
    [`jal`], [`100`], [0], [`10`], [`01`], [1], [0], [ADD],
    [`jalr`], [`001`], [1], [`10`], [`10`], [1], [0], [ADD],
    [`lui`], [`000`], [0], [`11`], [`00`], [1], [0], [ADD],
    [ALU-I], [`001`], [1], [`00`], [`00`], [1], [0], [I 译码],
  ),
  caption: [主控制真值表],
  supplement: [表],
  kind: table,
)

需要注意：`Branch` 与 `BranchN` 只在 `beq` / `bne` 时分别置位；异常指令和 `ecall` / `mret` 不能写寄存器或存储器；`jal` 与 `lui` 的 `inst[14:12]` 是立即数的一部分，不能当作 `funct3` 校验。

=== 4.2.3 ALU 译码

```verilog
case ({Fun7, Fun3})
    {7'b0000000, 3'b000}: ALU_Control = `ALU_ADD;
    {7'b0100000, 3'b000}: ALU_Control = `ALU_SUB;
    {7'b0000000, 3'b111}: ALU_Control = `ALU_AND;
    {7'b0000000, 3'b110}: ALU_Control = `ALU_OR;
    {7'b0000000, 3'b100}: ALU_Control = `ALU_XOR;
    {7'b0000000, 3'b010}: ALU_Control = `ALU_SLT;
    {7'b0000000, 3'b101}: ALU_Control = `ALU_SRL;
    // 4.3 追加
    {7'b0000000, 3'b011}: ALU_Control = `ALU_SLTU;
    {7'b0000000, 3'b001}: ALU_Control = `ALU_SLL;
    {7'b0100000, 3'b101}: ALU_Control = `ALU_SRA;
    default:              ill_instr  = 1'b1;
endcase
```

I 型只能看 `Fun3`，但 `srli` 与 `srai` 的 `Fun3` 同为 `101`，必须再检查 `Fun7`：

```verilog
case (Fun3)
    3'b000: ALU_Control = `ALU_ADD;      // addi
    // 中间略
    3'b101: ALU_Control = (Fun7 == 7'b0100000) ? `ALU_SRA : `ALU_SRL;
    default: ill_instr = 1'b1;
endcase
```

=== 4.2.4 非法指令

在本实验支持的指令集之外，控制器应拉高 `ill_instr`。本次实现中，各分支的 `default` 都置 `ill_instr`。

== 4.3 指令扩展

Lab 4.3 的必做指令共 26 条。相对于 Lab 4.2 新增 R 型 `sltu`、`sra`、`sll`，I 型 `sltiu`、`srai`、`slli`、`jalr`，B 型 `bne`，U 型 `lui`。

#figure(
  table(
    columns: (auto, 1fr),
    align: (left + horizon, left + horizon),
    table.header([指令], [实现要点]),
    table.hline(),
    [`sltu`], [无符号比较 `A < B`],
    [`sra`], [算术右移 `$signed(A) >>> B[4:0]`],
    [`sll`], [逻辑左移 `A << B[4:0]`],
    [`sltiu`], [立即数先符号扩展，再做无符号比较],
    [`srai`], [检查 `inst[30] = 1`，算术右移],
    [`slli`], [检查 `funct7 = 0000000`，逻辑左移],
    [`lui`], [写回 `{inst[31:12], 12'b0}`],
    [`jalr`], [ALU 计算 `rs1 + imm`，目标地址清 bit0],
  ),
  caption: [新增指令的实现要点],
  supplement: [表],
  kind: table,
)

`sltiu` 的立即数需要先符号扩展，再做无符号比较，不能直接把原始立即数当成无符号数。`sltu` 与 `sra` 在 `ALU.v` 中分别用 `A < B` 和 `$signed(A) >>> B[4:0]` 实现，其中 `$signed` 必不可少——`A` 默认是无符号的，直接写 `A >>> B` 会退化为逻辑右移。

指令扩展只改动控制器，`DataPath` 不需要新增任何通路：`jump` 的 `JALR` 编码、`MemtoReg` 的 `MEM_IMM` 编码在 4.1 阶段已经预留，`jalr` 的专用加法器也已经在数据通路里。

== 4.4 简化中断

=== 4.4.1 三种异常

本实验只实现三种异常/中断，均跳转到固定向量：

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: (left + horizon, left + horizon, center + horizon, left + horizon),
    table.header([类型], [触发源], [`mtvec`], [处理程序]),
    table.hline(),
    [非法指令], [`ill_instr`], [`0x04`], [`ill_init`],
    [`ecall`], [`ecall`], [`0x08`], [`eca_init`],
    [外部中断], [`INT0` 上升沿], [`0x0c`], [`int_init`],
  ),
  caption: [三种异常与固定向量],
  supplement: [表],
  kind: table,
)

不实现完整的 CSR 特权模型，也不要求 `mcause`、`mtval`、`mstatus` 等字段，只需要一个 `mepc` 返回地址寄存器、固定向量 `mtvec`、`mret` 指令以及 `INT0` 的上升沿检测。

=== 4.4.2 进入异常

发生异常时，`RV_Int` 给出 `trap` 与 `mtvec`，数据通路在时钟沿完成两件事：`mepc <= PC + 4`，`PC <= mtvec`。三个向量地址上存放的都是跳转指令：

```asm
0x00: jal x0, main
0x04: jal x0, ill_init
0x08: jal x0, eca_init
0x0c: jal x0, int_init
```

`RV_Int` 的核心逻辑：

```verilog
assign int_pulse = INT0 & ~INT0_d;
assign trap      = ill_instr | ecall | int_pulse;
assign mtvec     = ill_instr ? 32'h00000004 :
                   ecall     ? 32'h00000008 :
                               32'h0000000c;

always @(posedge clk or posedge rst) begin
    if (rst)          mepc <= 32'b0;
    else if (trap)    mepc <= pc_plus4;
end
```

=== 4.4.3 mret 与返回

`mret` 的功能就是让 PC 跳回 `mepc`：

```verilog
assign PC_next = trap ? mtvec : mret ? mepc : 正常选择;
```

本实验采用简化语义：`mepc` 保存的是异常指令的下一条顺序指令 `PC + 4`，而不是异常指令自身。异常返回后程序从下一条指令继续执行。

=== 4.4.4 ecall 与 mret 的译码

`SYSTEM` 的 opcode 为 `1110011`，两条指令的区别只在 `funct7`：

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (left + horizon, center + horizon, left + horizon),
    table.header([指令], [机器码], [识别条件]),
    table.hline(),
    [`ecall`], [`0x00000073`], [`funct3 = 000`，`rs1 = 0`，`rd = 0`，`funct7 = 0000000`],
    [`mret`], [`0x30200073`], [`funct3 = 000`，`rs1 = 0`，`rd = 0`，`funct7 = 0011000`],
  ),
  caption: [`ecall` 与 `mret` 的编码],
  supplement: [表],
  kind: table,
)

```verilog
`OP_SYSTEM: begin
    if (Fun7 == 7'b0000000)          ecall = 1'b1;
    else if (Fun7 == 7'b0011000)     mret  = 1'b1;
    else                             ill_instr = 1'b1;
end
```

=== 4.4.5 外部中断边沿检测

`INT0` 是电平信号，不能每个时钟周期都响应，否则中断会反复触发、永远返回不了主程序。`RV_Int` 用一拍寄存器检测上升沿：

```verilog
reg INT0_d;
always @(posedge clk or posedge rst) begin
    if (rst) INT0_d <= 1'b0;
    else     INT0_d <= INT0;
end
assign int_pulse = INT0 & ~INT0_d;
```

这样 `INT0` 保持高电平时只响应一次，松开后再次拨动才会产生下一次请求。下板时 `INT0` 接到 `SW[15]`，仿真时由 testbench 在指定时刻拉高。

= 五、仿真和上板

== 5.1 仿真

仿真加入 `lab4/src` 与 `sim/socTest_tb.v`，Top 设为 `socTest_tb`，用 `TEST_MORE` / `TEST_INT` 宏选择测试程序，不定义宏时运行基础测试。testbench 通过 `debug_regs` 读取 32 个通用寄存器，在检查点之后一个周期逐一比较，全部匹配才打印 `PASS`。

#figure(image("wave-photos/base.png", width: 70%), caption: [Lab 4.2 基础测试波形（检查点 `PC = 0x70`）], supplement: [图])

#figure(image("wave-photos/more.png", width: 70%), caption: [Lab 4.3 指令扩展测试波形（检查点 `PC = 0xa4`）], supplement: [图])

#figure(image("wave-photos/int.png", width: 70%), caption: [Lab 4.4 中断测试波形（检查点 `PC = 0xc4`）], supplement: [图])

三组测试的 `PC_out` 均到达检查点，32 个通用寄存器的值与预期完全一致。

== 5.2 上板

上板复用 Lab 2 的工程：用 Lab 4 的 `SCPU` 替换 Lab 2 的 CPU，并加入相应的辅助文件。
调试时设置 `SW[8] = 1` 进入手动单步，每拨一次 `SW[10]` 执行一条指令；`SW[7:5]` 选择数码管的显示内容。

#figure(
  table(
    columns: (auto, 1fr),
    align: (center + horizon, left + horizon),
    table.header([`SW[7:5]`], [数码管显示]),
    table.hline(),
    [`111`], [`PC_out` 字节地址],
    [`001`], [`PC_out[31:2]` 字地址],
    [`010`], [`Inst_in` 当前指令],
    [`100`], [`addr_bus` 访存地址],
  ),
  caption: [数码管显示通道的选择],
  supplement: [表],
  kind: table,
)

下面按执行顺序给出上板现象。PC 依次经过复位入口、非法指令异常、`ecall` 异常，最后到达循环点 `0xc4`。

#let shot(path, label) = block(width: 100%)[
  #image(path, width: 100%)
  #v(-6pt)
  #align(center, text(size: 9pt, fill: gray.darken(45%))[#label])
]

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 8pt,
    shot("board_photos/pc0x00_pc.jpg")[复位后 `PC = 0x00000000`],
    shot("board_photos/pc0x20_pc.jpg")[`jal` 生效，`PC = 0x00000020`],
  ),
  caption: [启动：复位后第一条指令 `jal x0, main` 直接跳到 `main`],
  supplement: [图],
  kind: image,
)

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 8pt,
    shot("board_photos/pc0x2c_pc.jpg")[`0x2c`：`bge`，非法指令],
    shot("board_photos/pc0x2c_inst_fe62dae3.jpg")[同一地址取到的指令 `FE62DAE3`],
    shot("board_photos/pc0x04_pc.jpg")[trap 后 `PC = 0x00000004`],
    shot("board_photos/pc0xc8_pc.jpg")[向量的 `jal` 跳到 `ill_init`],
    shot("board_photos/pc0x30_pc.jpg")[`mret` 返回 `mepc = 0x00000030`],
  ),
  caption: [非法指令异常：`0x2C → 0x04 → 0xC8 → 0x30`],
  supplement: [图],
  kind: image,
)

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 8pt,
    shot("board_photos/pc0x74_pc.jpg")[`0x74`：`ecall`],
    shot("board_photos/pc0x74_inst_00000073.jpg")[同一地址取到的指令 `00000073`],
    shot("board_photos/pc0x08_pc.jpg")[trap 后 `PC = 0x00000008`],
    shot("board_photos/pc0xe0_pc.jpg")[向量的 `jal` 跳到 `eca_init`],
    shot("board_photos/pc0x78_pc.jpg")[`mret` 返回 `mepc = 0x00000078`],
  ),
  caption: [`ecall` 异常：`0x74 → 0x08 → 0xE0 → 0x78`],
  supplement: [图],
  kind: image,
)

#figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 8pt,
    shot("board_photos/pc0x0c_pc.jpg")[在 `0x50` 拨动 `SW15` 后 trap，`PC = 0x0000000C`],
    shot("board_photos/pc0xd4_pc.jpg")[向量的 `jal` 跳到 `int_init`],
    shot("board_photos/pc0xdc_pc.jpg")[`int_init` 的 `mret`],
    shot("board_photos/pc0x54_pc.jpg")[返回 `mepc = 0x00000054`],
  ),
  caption: [外部中断：`0x50 → 0x0C → 0xD4 → 0xDC → 0x54`],
  supplement: [图],
  kind: image,
)

#figure(
  grid(
    columns: (1fr, 1fr, 1fr),
    gutter: 8pt,
    shot("board_photos/pc0xc4_pc.jpg")[`PC = 0x000000c4`],
    shot("board_photos/pc0xc4_inst_f5dff06f.jpg")[指令 `F5DFF06F`],
    shot("board_photos/pc0xc4_0x31.jpg")[字地址 `00000031`],
  ),
  caption: [循环点 `0xc4` 的三种显示通道（`SW[7:5]` 依次为 `111`、`010`、`001`）],
  supplement: [图],
  kind: image,
)

从照片可以看到：非法指令使 PC 从 `0x2C` 跳到 `0x04`，`ecall` 使 PC 从 `0x74` 跳到 `0x08`，外部中断使 PC 从 `0x50` 跳到 `0x0C`，三次异常都经过各自的处理程序并正确返回到 `mepc`，说明 `mtvec` 的分派与 `mepc` 的保存逻辑在硬件上工作正常。

本次未连接 VGA 显示器，寄存器堆的验证以仿真为主；`debug_regs`、`mepc_o`、`mtvec_o` 接口均已保留并接入 `VGA_lab4.v`。

= 六、思考题

== 1. Branch 型指令的立即数为什么没有编码最低位？

因为指令地址至少 2 字节对齐（RV32I 支持 16 位压缩指令），分支目标一定是偶数，`imm[0]` 恒为 0、不含信息量。省下这一位并入 `imm[10:1]`，使 B 型的跳转范围达到 ±4 KiB。

== 2. 如果要把 lw 改成支持 lb/lh，数据通路和控制器分别需要增加什么？

控制器方面，`LOAD` 不再只有一种指令，需要按 `funct3` 区分 `000`（`lb`）、`001`（`lh`）、`010`（`lw`），并对其他取值拉高 `ill_instr`；`ImmSel` 仍然用 I 型。

数据通路方面，需要在 `Data_in` 与写回 MUX 之间增加一个“取字节/半字 + 符号扩展”单元：根据 `funct3` 决定取一个字节还是一个半字，根据地址低两位选择 32 位数据中的哪一段，再按需符号扩展到 32 位。`MemtoReg` 的 `MEM_RAM` 编码仍然够用，只是它指向的不再是原始 `Data_in` 而是这个单元的输出。

== 3. 为什么本实验的 mepc 保存 PC+4，而不是异常指令自身的 PC？这样简化了什么？

因为本实验的异常处理程序不重试异常指令：非法指令与 `ecall` 处理完就继续往下执行，外部中断也没有“回到被打断指令重新执行”的必要。保存 `PC + 4` 意味着不需要区分异常类型，也不需要软件去修改返回地址。这样做省掉了 `mcause`、`mtval` 等 CSR 字段、精确现场保护以及异常指令本身可能产生的副作用处理。真正的 RISC-V 保存异常指令自身的 PC，是因为缺页等异常在处理完成后必须重新执行那条指令；本实验不涉及这类语义。

== 4. 如果 INT0 改为边沿触发信号，RV_Int 还需要上升沿检测吗？

不需要。边沿触发信号本身只在一拍内有效，直接送入 `trap` 即可，再做一次上升沿检测反而会漏掉脉冲。


== 5. 若要支持 auipc，数据通路需要增加哪条写回路径？

`auipc rd, imm` 的语义是 `rd = PC + (imm << 12)`，因此需要一条“`PC + 立即数`”的写回路径。

具体做法：把 `u_pcb` 算出的 `PCBranch`（即 `PC + Imm`）接到写回 MUX 的一个新输入上，`MemtoReg` 增加一个编码（例如 `3'b100`），`ImmSel` 使用 U 型。控制器只需新增 `OP_AUIPC` 分支：`ImmSel = IMM_U`、`MemtoReg = MEM_PC_IMM`、`RegWrite = 1`、`ALU_Control = ADD`。

注意 `auipc` 的写回值不能复用 `MEM_PC4`，因为它的立即数不为零；也不能复用 `MEM_ALU`，因为 ALU 的 A 口接的是 `rs1` 而不是 `PC`。
