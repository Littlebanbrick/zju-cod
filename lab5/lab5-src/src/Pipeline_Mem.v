`timescale 1ns / 1ps
`include "defines.vh"

module Pipeline_Mem(
    input  wire        zero_in,
    input  wire        Branch_in,
    input  wire        BranchN_in,
    input  wire [1:0]  Jump_in,
    input  wire [31:0] PC_imm_in,
    input  wire [31:0] ALU_in,
    input  wire [31:0] Rs2_in,

    output wire        branch_taken,
    output wire [31:0] PC_target,
    output wire [31:0] Addr_out,
    output wire [31:0] Data_out
);

    /* TODO(Lab5-2): 产生 beq/bne 条件、jal/jalr 目标、访存地址和写数据。 */
    assign branch_taken = (Branch_in & zero_in) | (BranchN_in & ~zero_in);
    // 注意地址对齐
    // Jump_in: 2 位控制信号，表示当前指令是不是跳转、是哪种跳转
    //       `JUMP_NONE = 2'b00
    //       `JUMP_JAL  = 2'b01
    //       `JUMP_JALR = 2'b10
    assign PC_target    = Jump_in[1] ? {ALU_in[31:1], 1'b0} : PC_imm_in;
    assign Addr_out     = ALU_in;
    assign Data_out     = Rs2_in;

endmodule
