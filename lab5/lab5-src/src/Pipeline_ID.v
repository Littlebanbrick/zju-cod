`timescale 1ns / 1ps
`include "defines.vh"

// Combinational ID stage: register read, immediate generation and control
// decoding.  The actual pipeline register after ID is ID_reg_Ex.
module Pipeline_ID(
    input  wire        clk,
    input  wire        rst,
    input  wire        RegWrite_in,
    input  wire [4:0]  Wt_addr_in,
    input  wire [31:0] Wt_data_in,
    input  wire [31:0] inst_in,

    output wire [4:0]  Rd_addr,
    output wire [4:0]  Rs1_addr,
    output wire [4:0]  Rs2_addr,
    output wire [31:0] Rs1_data,
    output wire [31:0] Rs2_data,
    output wire [31:0] Imm_out,
    output wire [2:0]  ImmSel,
    output wire        ALUSrc_B,
    output wire [1:0]  MemtoReg,
    output wire [1:0]  Jump,
    output wire        Branch,
    output wire        BranchN,
    output wire        RegWrite,
    output wire        MemRW,
    output wire [3:0]  ALU_Control,
    output wire        Rs1_used,
    output wire        Rs2_used,
    output wire [1023:0] debug_regs
);

    assign Rd_addr  = inst_in[11:7];
    assign Rs1_addr = inst_in[19:15];
    assign Rs2_addr = inst_in[24:20];

    Regs u_regs(
        .clk(clk),
        .rst(rst),
        .Rs1_addr(Rs1_addr),
        .Rs2_addr(Rs2_addr),
        .Wt_addr(Wt_addr_in),
        .Wt_data(Wt_data_in),
        .RegWrite(RegWrite_in),
        .Rs1_data(Rs1_data),
        .Rs2_data(Rs2_data),
        .debug_regs(debug_regs)
    );

    ImmGen u_imm(
        .ImmSel(ImmSel),
        .inst_field(inst_in),
        .Imm_out(Imm_out)
    );

    SCPU_ctrl u_ctrl(
        .OPcode(inst_in[6:2]),
        .Fun3(inst_in[14:12]),
        .Fun7(inst_in[30]),
        .MIO_ready(1'b0),
        .ImmSel(ImmSel),
        .ALUSrc_B(ALUSrc_B),
        .MemtoReg(MemtoReg),
        .Jump(Jump),
        .Branch(Branch),
        .BranchN(BranchN),
        .RegWrite(RegWrite),
        .MemRW(MemRW),
        .ALU_Control(ALU_Control),
        .CPU_MIO(),
        .Rs1_used(Rs1_used),
        .Rs2_used(Rs2_used)
    );

endmodule
