`timescale 1ns / 1ps
`include "defines.vh"

module Mem_reg_WB(
    input  wire        clk,
    input  wire        rst,
    input  wire        en,

    input  wire [31:0] PC_in,
    input  wire [31:0] inst_in,
    input  wire [31:0] PC4_in,
    input  wire [31:0] ALU_in,
    input  wire [31:0] DMem_data_in,
    input  wire [31:0] Imm_in,
    input  wire [4:0]  Rd_addr_in,
    input  wire [1:0]  MemtoReg_in,
    input  wire        RegWrite_in,

    output reg  [31:0] PC_out,
    output reg  [31:0] inst_out,
    output reg  [31:0] PC4_out,
    output reg  [31:0] ALU_out,
    output reg  [31:0] DMem_data_out,
    output reg  [31:0] Imm_out,
    output reg  [4:0]  Rd_addr_out,
    output reg  [1:0]  MemtoReg_out,
    output reg         RegWrite_out
);

    /* TODO(Lab5-2): MEM/WB 流水线寄存器。 */
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            PC_out        <= 32'b0;
            inst_out      <= `NOP_INST;
            PC4_out       <= 32'b0;
            ALU_out       <= 32'b0;
            DMem_data_out <= 32'b0;
            Imm_out       <= 32'b0;
            Rd_addr_out   <= 5'b0;
            MemtoReg_out  <= `MEM_ALU;
            RegWrite_out  <= 1'b0;
        end
        else if (en) begin
            PC_out        <= PC_in;
            inst_out      <= inst_in;
            PC4_out       <= PC4_in;
            ALU_out       <= ALU_in;
            DMem_data_out <= DMem_data_in;
            Imm_out       <= Imm_in;
            Rd_addr_out   <= Rd_addr_in;
            MemtoReg_out  <= MemtoReg_in;
            RegWrite_out  <= RegWrite_in;
        end
    end

endmodule
