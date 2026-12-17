`timescale 1ns / 1ps
`include "defines.vh"

module IF_reg_ID(
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        flush,
    input  wire [31:0] PC_in,
    input  wire [31:0] inst_in,
    output reg  [31:0] PC_out,
    output reg  [31:0] inst_out
);

    /* TODO(Lab5-1): IF/ID 流水线寄存器。
       flush 时写入 NOP；en=0 时保持；否则锁存 PC 和指令。 */
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            PC_out   <= 32'b0;
            inst_out <= `NOP_INST;
        end
        else if (flush) begin
            PC_out   <= 32'b0;
            inst_out <= `NOP_INST;
        end
        else if (en) begin
            PC_out   <= PC_in;
            inst_out <= inst_in;
        end
        // else do nothing
    end

endmodule
