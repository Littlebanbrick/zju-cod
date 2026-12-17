`timescale 1ns / 1ps
`include "defines.vh"

module ImmGen(
    input  wire [2:0]  ImmSel,
    input  wire [31:0] inst_field,
    output reg  [31:0] Imm_out
);

    always @(*) begin
        case (ImmSel)
            `IMM_U: Imm_out = {inst_field[31:12], 12'b0};
            `IMM_I: Imm_out = {{20{inst_field[31]}}, inst_field[31:20]};
            `IMM_S: Imm_out = {{20{inst_field[31]}}, inst_field[31:25], inst_field[11:7]};
            `IMM_B: Imm_out = {{20{inst_field[31]}}, inst_field[7], inst_field[30:25], inst_field[11:8], 1'b0};
            `IMM_J: Imm_out = {{12{inst_field[31]}}, inst_field[19:12], inst_field[20], inst_field[30:21], 1'b0};
            default: Imm_out = 32'b0;
        endcase
    end

endmodule
