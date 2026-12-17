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
    wire [31:0] alu_b;

    add_32 u_pc4 (
        .a (PC_in),
        .b (32'd4),
        .c (PC4_out)
    );

    add_32 u_pcimm (
        .a (PC_in),
        .b (Imm_in),
        .c (PC_imm_out)
    );

    MUX2T1_32 u_alusrc (
        .I0 (Rs2_in),
        .I1 (Imm_in),
        .s  (ALUSrc_B_in),
        .o  (alu_b)
    );

    ALU u_alu (
        .A             (Rs1_in),
        .B             (alu_b),
        .ALU_operation (ALU_Control_in),
        .res           (ALU_out),
        .zero          (zero_out)
    );

    assign Rs2_out = Rs2_in;

endmodule
