`timescale 1ns / 1ps
`include "defines.vh"

module Pipeline_CPU(
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] inst_in,
    input  wire [31:0] Data_in,

    output wire        MemRW,
    output wire [31:0] Addr_out,
    output wire [31:0] Data_out,
    output wire [31:0] PC_out,
    output wire [1023:0] debug_regs,

    // Optional stage-debug ports.  They are not required by the Lab2/Lab4
    // peripheral interface; VGA can keep using PC_out and debug_regs.
    output wire [31:0] PC_ID_o,
    output wire [31:0] PC_EX_o,
    output wire [31:0] PC_MEM_o,
    output wire [31:0] PC_WB_o
);

    wire [31:0] PC_IF;
    wire [31:0] PC_ID;
    wire [31:0] inst_ID;
    wire [31:0] PC_EX;
    wire [31:0] inst_EX;
    wire [31:0] PC_MEM;
    wire [31:0] inst_MEM;
    wire [31:0] PC_WB;
    wire [31:0] inst_WB;

    wire [4:0]  Rd_addr_ID;
    wire [4:0]  Rs1_addr_ID;
    wire [4:0]  Rs2_addr_ID;
    wire [31:0] Rs1_data_ID;
    wire [31:0] Rs2_data_ID;
    wire [31:0] Imm_ID;
    wire [2:0]  ImmSel_ID;
    wire        ALUSrc_B_ID;
    wire [1:0]  MemtoReg_ID;
    wire [1:0]  Jump_ID;
    wire        Branch_ID;
    wire        BranchN_ID;
    wire        RegWrite_ID;
    wire        MemRW_ID;
    wire [3:0]  ALU_Control_ID;
    wire        Rs1_used_ID;
    wire        Rs2_used_ID;

    wire [31:0] PC_EX_w;
    wire [4:0]  Rd_addr_EX;
    wire [31:0] Rs1_data_EX;
    wire [31:0] Rs2_data_EX;
    wire [31:0] Imm_EX;
    wire        ALUSrc_B_EX;
    wire [1:0]  Jump_EX;
    wire        Branch_EX;
    wire        BranchN_EX;
    wire        RegWrite_EX;
    wire        MemRW_EX;
    wire [1:0]  MemtoReg_EX;
    wire [3:0]  ALU_Control_EX;

    wire [31:0] PC4_EX;
    wire [31:0] PC_imm_EX;
    wire [31:0] ALU_EX;
    wire        zero_EX;
    wire [31:0] Rs2_ex_out;

    wire [31:0] PC_MEM_w;
    wire [31:0] PC4_MEM;
    wire [31:0] PC_imm_MEM;
    wire [31:0] ALU_MEM;
    wire [31:0] Rs2_MEM;
    wire [31:0] Imm_MEM;
    wire [4:0]  Rd_addr_MEM;
    wire        zero_MEM;
    wire [1:0]  Jump_MEM;
    wire        Branch_MEM;
    wire        BranchN_MEM;
    wire        RegWrite_MEM;
    wire        MemRW_MEM;
    wire [1:0]  MemtoReg_MEM;

    wire        branch_taken_MEM;
    wire [31:0] PC_target_MEM;
    wire [31:0] Addr_MEM;
    wire [31:0] Data_MEM;

    wire [31:0] PC_WB_w;
    wire [31:0] PC4_WB;
    wire [31:0] ALU_WB;
    wire [31:0] DMem_data_WB;
    wire [31:0] Imm_WB;
    wire [4:0]  Rd_addr_WB;
    wire [1:0]  MemtoReg_WB;
    wire        RegWrite_WB;
    wire [31:0] Data_WB;

    wire stall;
    wire redirect;
    wire pc_taken_MEM;
    wire [31:0] PC_redirect;

    // IF
    Pipeline_IF u_if(
        .clk(clk),
        .rst(rst),
        .en((~stall) | redirect),
        .PCSrc(redirect),
        .PC_in(PC_redirect),
        .PC_out(PC_IF)
    );

    IF_reg_ID u_if_id(
        .clk(clk),
        .rst(rst),
        .en(~stall),
        .flush(redirect),
        .PC_in(PC_IF),
        .inst_in(inst_in),
        .PC_out(PC_ID),
        .inst_out(inst_ID)
    );

    // ID
    Pipeline_ID u_id(
        .clk(clk),
        .rst(rst),
        .RegWrite_in(RegWrite_WB),
        .Wt_addr_in(Rd_addr_WB),
        .Wt_data_in(Data_WB),
        .inst_in(inst_ID),
        .Rd_addr(Rd_addr_ID),
        .Rs1_addr(Rs1_addr_ID),
        .Rs2_addr(Rs2_addr_ID),
        .Rs1_data(Rs1_data_ID),
        .Rs2_data(Rs2_data_ID),
        .Imm_out(Imm_ID),
        .ImmSel(ImmSel_ID),
        .ALUSrc_B(ALUSrc_B_ID),
        .MemtoReg(MemtoReg_ID),
        .Jump(Jump_ID),
        .Branch(Branch_ID),
        .BranchN(BranchN_ID),
        .RegWrite(RegWrite_ID),
        .MemRW(MemRW_ID),
        .ALU_Control(ALU_Control_ID),
        .Rs1_used(Rs1_used_ID),
        .Rs2_used(Rs2_used_ID),
        .debug_regs(debug_regs)
    );

    ID_reg_Ex u_id_ex(
        .clk(clk),
        .rst(rst),
        .en(~stall),
        .flush(stall | redirect),
        .PC_in(PC_ID),
        .inst_in(inst_ID),
        .Rd_addr_in(Rd_addr_ID),
        .Rs1_in(Rs1_data_ID),
        .Rs2_in(Rs2_data_ID),
        .Imm_in(Imm_ID),
        .ALUSrc_B_in(ALUSrc_B_ID),
        .Jump_in(Jump_ID),
        .Branch_in(Branch_ID),
        .BranchN_in(BranchN_ID),
        .RegWrite_in(RegWrite_ID),
        .MemRW_in(MemRW_ID),
        .MemtoReg_in(MemtoReg_ID),
        .ALU_Control_in(ALU_Control_ID),
        .PC_out(PC_EX_w),
        .inst_out(inst_EX),
        .Rd_addr_out(Rd_addr_EX),
        .Rs1_out(Rs1_data_EX),
        .Rs2_out(Rs2_data_EX),
        .Imm_out(Imm_EX),
        .ALUSrc_B_out(ALUSrc_B_EX),
        .Jump_out(Jump_EX),
        .Branch_out(Branch_EX),
        .BranchN_out(BranchN_EX),
        .RegWrite_out(RegWrite_EX),
        .MemRW_out(MemRW_EX),
        .MemtoReg_out(MemtoReg_EX),
        .ALU_Control_out(ALU_Control_EX)
    );

    assign PC_EX = PC_EX_w;

    // EX
    Pipeline_Ex u_ex(
        .PC_in(PC_EX),
        .Rs1_in(Rs1_data_EX),
        .Rs2_in(Rs2_data_EX),
        .Imm_in(Imm_EX),
        .ALUSrc_B_in(ALUSrc_B_EX),
        .ALU_Control_in(ALU_Control_EX),
        .PC4_out(PC4_EX),
        .PC_imm_out(PC_imm_EX),
        .ALU_out(ALU_EX),
        .zero_out(zero_EX),
        .Rs2_out(Rs2_ex_out)
    );

    Ex_reg_Mem u_ex_mem(
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .flush(redirect),
        .PC_in(PC_EX),
        .inst_in(inst_EX),
        .PC4_in(PC4_EX),
        .PC_imm_in(PC_imm_EX),
        .ALU_in(ALU_EX),
        .Rs2_in(Rs2_data_EX),
        .Imm_in(Imm_EX),
        .Rd_addr_in(Rd_addr_EX),
        .zero_in(zero_EX),
        .Jump_in(Jump_EX),
        .Branch_in(Branch_EX),
        .BranchN_in(BranchN_EX),
        .RegWrite_in(RegWrite_EX),
        .MemRW_in(MemRW_EX),
        .MemtoReg_in(MemtoReg_EX),
        .PC_out(PC_MEM_w),
        .inst_out(inst_MEM),
        .PC4_out(PC4_MEM),
        .PC_imm_out(PC_imm_MEM),
        .ALU_out(ALU_MEM),
        .Rs2_out(Rs2_MEM),
        .Imm_out(Imm_MEM),
        .Rd_addr_out(Rd_addr_MEM),
        .zero_out(zero_MEM),
        .Jump_out(Jump_MEM),
        .Branch_out(Branch_MEM),
        .BranchN_out(BranchN_MEM),
        .RegWrite_out(RegWrite_MEM),
        .MemRW_out(MemRW_MEM),
        .MemtoReg_out(MemtoReg_MEM)
    );

    assign PC_MEM = PC_MEM_w;

    // MEM
    Pipeline_Mem u_mem(
        .zero_in(zero_MEM),
        .Branch_in(Branch_MEM),
        .BranchN_in(BranchN_MEM),
        .Jump_in(Jump_MEM),
        .PC_imm_in(PC_imm_MEM),
        .ALU_in(ALU_MEM),
        .Rs2_in(Rs2_MEM),
        .branch_taken(branch_taken_MEM),
        .PC_target(PC_target_MEM),
        .Addr_out(Addr_MEM),
        .Data_out(Data_MEM)
    );

    assign pc_taken_MEM = branch_taken_MEM | (Jump_MEM != `JUMP_NONE);
    // Any branch/jump in MEM means younger instructions are on the wrong path.
    assign redirect = Branch_MEM | BranchN_MEM | (Jump_MEM != `JUMP_NONE);
    assign PC_redirect = pc_taken_MEM ? PC_target_MEM : PC4_MEM;

    Mem_reg_WB u_mem_wb(
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .PC_in(PC_MEM),
        .inst_in(inst_MEM),
        .PC4_in(PC4_MEM),
        .ALU_in(ALU_MEM),
        .DMem_data_in(Data_in),
        .Imm_in(Imm_MEM),
        .Rd_addr_in(Rd_addr_MEM),
        .MemtoReg_in(MemtoReg_MEM),
        .RegWrite_in(RegWrite_MEM),
        .PC_out(PC_WB_w),
        .inst_out(inst_WB),
        .PC4_out(PC4_WB),
        .ALU_out(ALU_WB),
        .DMem_data_out(DMem_data_WB),
        .Imm_out(Imm_WB),
        .Rd_addr_out(Rd_addr_WB),
        .MemtoReg_out(MemtoReg_WB),
        .RegWrite_out(RegWrite_WB)
    );

    assign PC_WB = PC_WB_w;

    // WB
    Pipeline_WB u_wb(
        .ALU_in(ALU_WB),
        .DMem_data_in(DMem_data_WB),
        .PC4_in(PC4_WB),
        .Imm_in(Imm_WB),
        .MemtoReg_in(MemtoReg_WB),
        .Data_out(Data_WB)
    );

    Stall u_stall(
        .RegWrite_EX(RegWrite_EX),
        .Rd_addr_EX(Rd_addr_EX),
        .RegWrite_MEM(RegWrite_MEM),
        .Rd_addr_MEM(Rd_addr_MEM),
        .Rs1_addr_ID(Rs1_addr_ID),
        .Rs2_addr_ID(Rs2_addr_ID),
        .Rs1_used_ID(Rs1_used_ID),
        .Rs2_used_ID(Rs2_used_ID),
        .stall(stall)
    );

    assign MemRW   = MemRW_MEM;
    assign Addr_out = Addr_MEM;
    assign Data_out = Data_MEM;
    assign PC_out   = PC_IF;
    assign PC_ID_o  = PC_ID;
    assign PC_EX_o  = PC_EX;
    assign PC_MEM_o = PC_MEM;
    assign PC_WB_o  = PC_WB;

endmodule
