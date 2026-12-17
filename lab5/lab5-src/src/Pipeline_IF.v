`timescale 1ns / 1ps

module Pipeline_IF(
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        PCSrc,
    input  wire [31:0] PC_in,
    output reg  [31:0] PC_out
);

    /* TODO(Lab5-1): PC 寄存器。
       rst 时清零；en=1 时在 PCSrc 选择下更新为 PC_in 或 PC_out+4。 */
    always @(posedge clk or posedge rst) begin
        if (rst)
            PC_out <= 32'b0;
        else if (en)
            PC_out <= PCSrc ? PC_in : PC_out + 32'd4;
    end

endmodule
