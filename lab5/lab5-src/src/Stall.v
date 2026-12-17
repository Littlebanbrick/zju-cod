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
    assign stall = 1'b0;

endmodule
