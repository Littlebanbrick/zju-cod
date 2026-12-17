# Lab 5 图

Lab5 的 RTL 目录。`CSSTE_lab5.v` 复用 Lab2 的板级外设和 `VGA_lab4.v`，
外部引脚与 `CSSTE_lab4` 完全一致，只是把 CPU 换成 `SCPU_Pipe`。

`RAM_B` 的 `clka` 接 `~Clk_CPU`，与仿真中的 `.clka(~clk)` 保持一致，使
数据存储器在 CPU 时钟下降沿写入。
