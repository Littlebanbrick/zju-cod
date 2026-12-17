`timescale 1ns / 1ps
`include "defines.vh"

module Pipeline_WB(
    input  wire [31:0] ALU_in,
    input  wire [31:0] DMem_data_in,
    input  wire [31:0] PC4_in,
    input  wire [31:0] Imm_in,
    input  wire [1:0]  MemtoReg_in,
    output wire [31:0] Data_out
);

    /* TODO(Lab5-2): 根据 MemtoReg 选择 ALU / RAM / PC+4 / imm 写回。 */
    assign Data_out =
        (MemtoReg_in == `MEM_RAM) ? DMem_data_in :
        (MemtoReg_in == `MEM_PC4) ? PC4_in       :
        (MemtoReg_in == `MEM_IMM) ? Imm_in       :
                                    ALU_in;

endmodule
