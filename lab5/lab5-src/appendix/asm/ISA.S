# Lab5 补充指令覆盖测试
# 覆盖 Hazard 测试未涉及的 lui、slli、srli、srai、sra、sll、slti、
# sltiu、jalr。程序在 0x44 自循环，testbench 检查寄存器。
main:
    lui   x1, 0x12345       # x1 = 0x12345000
    addi  x2, x0, 8         # x2 = 8
    sll   x3, x1, x2        # x3 = 0x34500000
    srl   x4, x1, x2        # x4 = 0x00123450
    sra   x5, x1, x2        # x5 = 0x00123450
    addi  x6, x0, -1        # x6 = 0xffffffff
    srai  x7, x6, 1         # x7 = 0xffffffff
    slti  x8, x6, -1        # x8 = 0
    sltiu x9, x6, 1         # x9 = 0
    sra   x10, x6, x2       # x10 = 0xffffffff
    sll   x11, x1, x2       # x11 = 0x34500000
    ori   x12, x0, 0x41     # x12 = 0x41
    jalr  x13, x12, 0       # 跳到 0x40，x13 = 0x34
    addi  x14, x0, 0x11     # 错误路径，应被冲刷
    addi  x14, x0, 0x22     # 错误路径，应被冲刷
    addi  x14, x0, 0x33     # 错误路径，应被冲刷
pass:
    addi  x14, x0, 0x55     # x14 = 0x55
loop:
    jal   x0, loop
