# Lab 5：五级流水线 RV32I CPU

本目录是 Lab 5 的 RTL、仿真和测试程序。CPU 采用经典五级流水线：

```text
IF -> ID -> EX -> MEM -> WB
```

## 设计约定

- 与 Lab 4-3 相同的 26 条 RV32I 指令；
- 不实现中断/异常，`SCPU_Pipe` 保留 Lab 4 `SCPU` 接口并把这些输出接 0；
- 不实现 forwarding，数据冒险用 stall + NOP 解决；
- 分支/跳转在 MEM 阶段确定，发生控制冒险时冲刷 IF/ID、ID/EX、EX/MEM；
- ROM/RAM 使用 RTL，不使用 IP 核，不使用 `.coe`；
- 程序使用 `.mem` + `$readmemh`；
- `Regs` 在 `negedge clk` 写，`RAM_B` 实例化时 `.clka(~clk)`，实现 Double Bump；
- 板级顶层 `CSSTE_lab5.v` 保持与 `CSSTE_lab4` 相同的外部引脚，VGA 直接复用
  `VGA_lab4.v`。

## 目录

```text
lab5/
├── src/
│   ├── defines.vh
│   ├── ALU.v / Regs.v / ImmGen.v / SCPU_ctrl.v
│   ├── Pipeline_IF.v / IF_reg_ID.v
│   ├── Pipeline_ID.v / ID_reg_Ex.v
│   ├── Pipeline_Ex.v / Ex_reg_Mem.v
│   ├── Pipeline_Mem.v / Mem_reg_WB.v / Pipeline_WB.v
│   ├── Stall.v / Pipeline_CPU.v / SCPU_Pipe.v
│   ├── ROM_D.v / RAM_B.v / socTest.v
│   └── board/CSSTE_lab5.v / VGA_lab4.v
├── program/*.mem
├── appendix/asm/*.S
├── sim/
│   ├── socTest_tb.v
│   ├── run_iverilog.sh
│   └── check_lab5.sh
└── constraints/A7.xdc
```

## 仿真

```bash
./sim/check_lab5.sh
```

或单独运行：

```bash
./sim/run_iverilog.sh noHazard
./sim/run_iverilog.sh Hazard_NOP
./sim/run_iverilog.sh Hazard_Stall
./sim/run_iverilog.sh ISA
```

前三个测试在 CPU 返回 `PC = 0` 时检查全部通用寄存器；`ISA` 补充测试
覆盖 `lui/slli/srli/srai/sra/sll/slti/sltiu/jalr`，在 `PC=0x44` 检查。

## 上板

把 Lab 2 的板级源码、`lab5/src/*.v`、`lab5/src/board/*.v` 以及必要的
`.mem` 文件加入 Vivado 工程，将顶层设为 `CSSTE_lab5`。VGA 仍使用 Lab4
的显示方式，不要求显示流水线各级的 PC/指令。
