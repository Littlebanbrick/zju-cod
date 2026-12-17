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
    assign branch_taken = 1'b0;
    assign PC_target    = 32'b0;
    assign Addr_out     = ALU_in;
    assign Data_out     = Rs2_in;

endmodule
