`timescale 1ns / 1ps
`include "defines.vh"

module Ex_reg_Mem(
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        flush,

    input  wire [31:0] PC_in,
    input  wire [31:0] inst_in,
    input  wire [31:0] PC4_in,
    input  wire [31:0] PC_imm_in,
    input  wire [31:0] ALU_in,
    input  wire [31:0] Rs2_in,
    input  wire [31:0] Imm_in,
    input  wire [4:0]  Rd_addr_in,
    input  wire        zero_in,
    input  wire [1:0]  Jump_in,
    input  wire        Branch_in,
    input  wire        BranchN_in,
    input  wire        RegWrite_in,
    input  wire        MemRW_in,
    input  wire [1:0]  MemtoReg_in,

    output reg  [31:0] PC_out,
    output reg  [31:0] inst_out,
    output reg  [31:0] PC4_out,
    output reg  [31:0] PC_imm_out,
    output reg  [31:0] ALU_out,
    output reg  [31:0] Rs2_out,
    output reg  [31:0] Imm_out,
    output reg  [4:0]  Rd_addr_out,
    output reg         zero_out,
    output reg  [1:0]  Jump_out,
    output reg         Branch_out,
    output reg         BranchN_out,
    output reg         RegWrite_out,
    output reg         MemRW_out,
    output reg  [1:0]  MemtoReg_out
);

    /* TODO(Lab5-2): EX/MEM 流水线寄存器，rst/flush 时插入气泡。 */
    always @(posedge clk or posedge rst) begin
        if (rst || flush) begin
            PC_out       <= 32'b0;
            inst_out     <= `NOP_INST;
            PC4_out      <= 32'b0;
            PC_imm_out   <= 32'b0;
            ALU_out      <= 32'b0;
            Rs2_out      <= 32'b0;
            Imm_out      <= 32'b0;
            Rd_addr_out  <= 5'b0;
            zero_out     <= 1'b0;
            Jump_out     <= `JUMP_NONE;
            Branch_out   <= 1'b0;
            BranchN_out  <= 1'b0;
            RegWrite_out <= 1'b0;
            MemRW_out    <= 1'b0;
            MemtoReg_out <= `MEM_ALU;
        end
        else if (en) begin
            PC_out       <= PC_in;
            inst_out     <= inst_in;
            PC4_out      <= PC4_in;
            PC_imm_out   <= PC_imm_in;
            ALU_out      <= ALU_in;
            Rs2_out      <= Rs2_in;
            Imm_out      <= Imm_in;
            Rd_addr_out  <= Rd_addr_in;
            zero_out     <= zero_in;
            Jump_out     <= Jump_in;
            Branch_out   <= Branch_in;
            BranchN_out  <= BranchN_in;
            RegWrite_out <= RegWrite_in;
            MemRW_out    <= MemRW_in;
            MemtoReg_out <= MemtoReg_in;
        end
    end

endmodule
