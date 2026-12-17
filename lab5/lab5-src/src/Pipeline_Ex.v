`timescale 1ns / 1ps

module Pipeline_Ex(
    input  wire [31:0] PC_in,
    input  wire [31:0] Rs1_in,
    input  wire [31:0] Rs2_in,
    input  wire [31:0] Imm_in,
    input  wire        ALUSrc_B_in,
    input  wire [3:0]  ALU_Control_in,

    output wire [31:0] PC4_out,
    output wire [31:0] PC_imm_out,
    output wire [31:0] ALU_out,
    output wire        zero_out,
    output wire [31:0] Rs2_out
);

    /* TODO(Lab5-2): 计算 PC+4、PC+imm，选择 ALU B 输入，并实例化 ALU。 */
    assign PC4_out    = 32'b0;
    assign PC_imm_out = 32'b0;
    assign ALU_out    = 32'b0;
    assign zero_out   = 1'b0;
    assign Rs2_out    = Rs2_in;

endmodule
