`timescale 1ns / 1ps
`include "defines.vh"

module SCPU_ctrl(
    input  wire [4:0]  OPcode,   // inst[6:2]
    input  wire [2:0]  Fun3,     // inst[14:12]
    input  wire        Fun7,     // inst[30]
    input  wire        MIO_ready,

    output reg  [2:0]  ImmSel,
    output reg         ALUSrc_B,
    output reg  [1:0]  MemtoReg,
    output reg  [1:0]  Jump,
    output reg         Branch,
    output reg         BranchN,
    output reg         RegWrite,
    output reg         MemRW,
    output reg  [3:0]  ALU_Control,
    output reg         CPU_MIO,
    output reg         Rs1_used,
    output reg         Rs2_used
);

    // MIO_ready is kept for interface compatibility with Lab2/Lab4.
    // The pipeline CPU does not perform bus wait states.
    always @(*) begin
        ImmSel     = `IMM_I;
        ALUSrc_B   = 1'b0;
        MemtoReg   = `MEM_ALU;
        Jump       = `JUMP_NONE;
        Branch     = 1'b0;
        BranchN    = 1'b0;
        RegWrite   = 1'b0;
        MemRW      = 1'b0;
        ALU_Control = `ALU_ADD;
        CPU_MIO    = 1'b0;
        Rs1_used   = 1'b0;
        Rs2_used   = 1'b0;

        case (OPcode)
            `OPC_ALU: begin
                ImmSel    = `IMM_I;
                ALUSrc_B  = 1'b0;
                MemtoReg  = `MEM_ALU;
                RegWrite  = 1'b1;
                Rs1_used  = 1'b1;
                Rs2_used  = 1'b1;
                case ({Fun7, Fun3})
                    {1'b0, 3'b000}: ALU_Control = `ALU_ADD;
                    {1'b1, 3'b000}: ALU_Control = `ALU_SUB;
                    {1'b0, 3'b111}: ALU_Control = `ALU_AND;
                    {1'b0, 3'b110}: ALU_Control = `ALU_OR;
                    {1'b0, 3'b100}: ALU_Control = `ALU_XOR;
                    {1'b0, 3'b010}: ALU_Control = `ALU_SLT;
                    {1'b0, 3'b011}: ALU_Control = `ALU_SLTU;
                    {1'b0, 3'b101}: ALU_Control = `ALU_SRL;
                    {1'b1, 3'b101}: ALU_Control = `ALU_SRA;
                    {1'b0, 3'b001}: ALU_Control = `ALU_SLL;
                    default: begin
                        ALU_Control = `ALU_ADD;
                        RegWrite    = 1'b0;
                    end
                endcase
            end

            `OPC_ALU_IMM: begin
                ImmSel   = `IMM_I;
                ALUSrc_B = 1'b1;
                MemtoReg = `MEM_ALU;
                RegWrite = 1'b1;
                Rs1_used = 1'b1;
                case (Fun3)
                    3'b000: ALU_Control = `ALU_ADD;   // addi
                    3'b111: ALU_Control = `ALU_AND;   // andi
                    3'b110: ALU_Control = `ALU_OR;    // ori
                    3'b100: ALU_Control = `ALU_XOR;   // xori
                    3'b010: ALU_Control = `ALU_SLT;   // slti
                    3'b011: ALU_Control = `ALU_SLTU;  // sltiu
                    3'b101: ALU_Control = Fun7 ? `ALU_SRA : `ALU_SRL; // srai / srli
                    3'b001: ALU_Control = `ALU_SLL;   // slli
                    default: begin
                        ALU_Control = `ALU_ADD;
                        RegWrite    = 1'b0;
                    end
                endcase
            end

            `OPC_LOAD: begin
                ImmSel   = `IMM_I;
                ALUSrc_B = 1'b1;
                MemtoReg = `MEM_RAM;
                RegWrite = 1'b1;
                ALU_Control = `ALU_ADD;
                Rs1_used = 1'b1;
            end

            `OPC_STORE: begin
                ImmSel   = `IMM_S;
                ALUSrc_B = 1'b1;
                MemtoReg = `MEM_ALU;
                RegWrite = 1'b0;
                MemRW    = 1'b1;
                ALU_Control = `ALU_ADD;
                Rs1_used = 1'b1;
                Rs2_used = 1'b1;
            end

            `OPC_BRANCH: begin
                ImmSel   = `IMM_B;
                ALUSrc_B = 1'b0;
                MemtoReg = `MEM_ALU;
                RegWrite = 1'b0;
                ALU_Control = `ALU_SUB;
                Rs1_used = 1'b1;
                Rs2_used = 1'b1;
                case (Fun3)
                    3'b000: Branch  = 1'b1; // beq
                    3'b001: BranchN = 1'b1; // bne
                    default: begin
                        Branch  = 1'b0;
                        BranchN = 1'b0;
                    end
                endcase
            end

            `OPC_JAL: begin
                ImmSel   = `IMM_J;
                ALUSrc_B = 1'b1;
                MemtoReg = `MEM_PC4;
                Jump     = `JUMP_JAL;
                RegWrite = 1'b1;
            end

            `OPC_JALR: begin
                ImmSel   = `IMM_I;
                ALUSrc_B = 1'b1;
                MemtoReg = `MEM_PC4;
                Jump     = `JUMP_JALR;
                RegWrite = 1'b1;
                ALU_Control = `ALU_ADD;
                Rs1_used = 1'b1;
            end

            `OPC_LUI: begin
                ImmSel   = `IMM_U;
                ALUSrc_B = 1'b0;
                MemtoReg = `MEM_IMM;
                RegWrite = 1'b1;
            end

            default: begin
                // Keep all default control values: this is a bubble.
            end
        endcase
    end

endmodule
