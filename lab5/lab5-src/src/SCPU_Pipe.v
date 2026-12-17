`timescale 1ns / 1ps

// Compatibility wrapper: same external interface as Lab4 SCPU, so the Lab2
// SoC, MIO_BUS, VGA and seven-segment debug path can be reused unchanged.
// Lab5 does not implement interrupts/exceptions; those outputs are tied low.
module SCPU_Pipe(
    input  wire         clk,
    input  wire         rst,
    input  wire         MIO_ready,
    input  wire [31:0]  inst_in,
    input  wire [31:0]  Data_in,
    input  wire         INT0,

    output wire         MemRW,
    output wire         CPU_MIO,
    output wire [31:0]  Addr_out,
    output wire [31:0]  Data_out,
    output wire [31:0]  PC_out,
    output wire [1023:0] debug_regs,
    output wire [31:0]  mepc_o,
    output wire [31:0]  mtvec_o,
    output wire         trap_o
);

    Pipeline_CPU u_cpu(
        .clk(clk),
        .rst(rst),
        .inst_in(inst_in),
        .Data_in(Data_in),
        .MemRW(MemRW),
        .Addr_out(Addr_out),
        .Data_out(Data_out),
        .PC_out(PC_out),
        .debug_regs(debug_regs),
        .PC_ID_o(),
        .PC_EX_o(),
        .PC_MEM_o(),
        .PC_WB_o()
    );

    assign CPU_MIO = 1'b0;
    assign mepc_o  = 32'b0;
    assign mtvec_o = 32'b0;
    assign trap_o  = 1'b0;

endmodule
