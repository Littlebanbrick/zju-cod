`timescale 1ns / 1ps
`include "defines.vh"

module ID_reg_Ex(
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        flush,

    input  wire [31:0] PC_in,
    input  wire [31:0] inst_in,
    input  wire [4:0]  Rd_addr_in,
    input  wire [31:0] Rs1_in,
    input  wire [31:0] Rs2_in,
    input  wire [31:0] Imm_in,
    input  wire        ALUSrc_B_in,
    input  wire [1:0]  Jump_in,
    input  wire        Branch_in,
    input  wire        BranchN_in,
    input  wire        RegWrite_in,
    input  wire        MemRW_in,
    input  wire [1:0]  MemtoReg_in,
    input  wire [3:0]  ALU_Control_in,

    output reg  [31:0] PC_out,
    output reg  [31:0] inst_out,
    output reg  [4:0]  Rd_addr_out,
    output reg  [31:0] Rs1_out,
    output reg  [31:0] Rs2_out,
    output reg  [31:0] Imm_out,
    output reg         ALUSrc_B_out,
    output reg  [1:0]  Jump_out,
    output reg         Branch_out,
    output reg         BranchN_out,
    output reg         RegWrite_out,
    output reg         MemRW_out,
    output reg  [1:0]  MemtoReg_out,
    output reg  [3:0]  ALU_Control_out
);

    /* TODO(Lab5-1): ID/EX 流水线寄存器。
       rst/flush 时写入气泡，en=1 时锁存 ID 级的数据和控制信号。 */
    always @(posedge clk or posedge rst) begin
        if (rst || flush) begin
            PC_out          <= 32'b0;
            inst_out        <= `NOP_INST;
            Rd_addr_out     <= 5'b0;
            Rs1_out         <= 32'b0;
            Rs2_out         <= 32'b0;
            Imm_out         <= 32'b0;
            ALUSrc_B_out    <= 1'b0;
            Jump_out        <= `JUMP_NONE;
            Branch_out      <= 1'b0;
            BranchN_out     <= 1'b0;
            RegWrite_out    <= 1'b0;
            MemRW_out       <= 1'b0;
            MemtoReg_out    <= `MEM_ALU;
            ALU_Control_out <= `ALU_ADD;
        end
        else if (en) begin
            PC_out          <= PC_in;
            inst_out        <= inst_in;
            Rd_addr_out     <= Rd_addr_in;
            Rs1_out         <= Rs1_in;
            Rs2_out         <= Rs2_in;
            Imm_out         <= Imm_in;
            ALUSrc_B_out    <= ALUSrc_B_in;
            Jump_out        <= Jump_in;
            Branch_out      <= Branch_in;
            BranchN_out     <= BranchN_in;
            RegWrite_out    <= RegWrite_in;
            MemRW_out       <= MemRW_in;
            MemtoReg_out    <= MemtoReg_in;
            ALU_Control_out <= ALU_Control_in;
        end
    end

endmodule
