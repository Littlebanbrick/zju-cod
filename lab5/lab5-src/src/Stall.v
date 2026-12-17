`timescale 1ns / 1ps

module Stall(
    input  wire       RegWrite_EX,
    input  wire [4:0] Rd_addr_EX,
    input  wire       RegWrite_MEM,
    input  wire [4:0] Rd_addr_MEM,
    input  wire [4:0] Rs1_addr_ID,
    input  wire [4:0] Rs2_addr_ID,
    input  wire       Rs1_used_ID,
    input  wire       Rs2_used_ID,
    output wire       stall
);

    /* TODO(Lab5-3): 检测 ID 级源寄存器与 EX/MEM 级目的寄存器的数据冒险。
       注意 Rd=0、Rs1_used、Rs2_used 条件。本实验不实现 forwarding。 */
    // Rd == 0 (向 x0 写入) 不构成冒险

    // hazard_EX：生产者还在 EX 级，结果尚未算出
    wire hazard_EX  = RegWrite_EX  && (Rd_addr_EX  != 5'd0) &&
                    // ID 级的指令要读 rs1，
                    // 而且它读的寄存器号正好等于 EX 级的指令要写的目的寄存器号（rd），
                    // 构成写后读依赖
                      ((Rs1_used_ID && (Rs1_addr_ID == Rd_addr_EX)) ||
                       (Rs2_used_ID && (Rs2_addr_ID == Rd_addr_EX)));

    // hazard_MEM：生产者已经到 MEM 级，结果算出来了，但还没写回 Regs
    wire hazard_MEM = RegWrite_MEM && (Rd_addr_MEM != 5'd0) &&
                      ((Rs1_used_ID && (Rs1_addr_ID == Rd_addr_MEM)) ||
                       (Rs2_used_ID && (Rs2_addr_ID == Rd_addr_MEM)));

    assign stall = hazard_EX | hazard_MEM;

endmodule
