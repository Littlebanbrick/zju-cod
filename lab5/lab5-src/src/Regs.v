`timescale 1ns / 1ps

// Lab5 register file.
// The write port is intentionally on the falling edge (Double Bump).  In a
// pure-stall pipeline this lets WB write a value in the same cycle in which ID
// still reads it, without adding forwarding paths.
module Regs(
    input  wire          clk,
    input  wire          rst,
    input  wire [4:0]    Rs1_addr,
    input  wire [4:0]    Rs2_addr,
    input  wire [4:0]    Wt_addr,
    input  wire [31:0]   Wt_data,
    input  wire          RegWrite,
    output wire [31:0]   Rs1_data,
    output wire [31:0]   Rs2_data,
    output wire [1023:0] debug_regs
);

    reg [31:0] register [0:31];
    integer i;

    assign Rs1_data = (Rs1_addr == 5'd0) ? 32'b0 : register[Rs1_addr];
    assign Rs2_data = (Rs2_addr == 5'd0) ? 32'b0 : register[Rs2_addr];

    genvar gi;
    generate
        for (gi = 0; gi < 32; gi = gi + 1) begin : gen_debug
            assign debug_regs[gi*32 +: 32] = (gi == 0) ? 32'b0 : register[gi];
        end
    endgenerate

    always @(negedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                register[i] <= 32'b0;
        end
        else if (RegWrite && (Wt_addr != 5'd0)) begin
            register[Wt_addr] <= Wt_data;
        end
    end

endmodule
