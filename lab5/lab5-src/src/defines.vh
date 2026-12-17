`ifndef LAB5_DEFINES_VH
`define LAB5_DEFINES_VH

// RV32I opcodes (5-bit field inst[6:2], matching SCPU_ctrl)
`define OPC_LOAD    5'b00000
`define OPC_ALU_IMM 5'b00100
`define OPC_ALU     5'b01100
`define OPC_STORE   5'b01000
`define OPC_BRANCH  5'b11000
`define OPC_JAL     5'b11011
`define OPC_JALR    5'b11001
`define OPC_LUI     5'b01101

// ImmSel
`define IMM_U 3'b000
`define IMM_I 3'b001
`define IMM_S 3'b010
`define IMM_B 3'b011
`define IMM_J 3'b100

// ALU_Control
`define ALU_AND  4'b0000
`define ALU_OR   4'b0001
`define ALU_ADD  4'b0010
`define ALU_SUB  4'b0110
`define ALU_SLT  4'b0111
`define ALU_SLTU 4'b1001
`define ALU_XOR  4'b1100
`define ALU_SRL  4'b1101
`define ALU_SLL  4'b1110
`define ALU_SRA  4'b1111

// Jump
`define JUMP_NONE 2'b00
`define JUMP_JAL  2'b01
`define JUMP_JALR 2'b10

// MemtoReg
`define MEM_ALU  2'b00
`define MEM_RAM  2'b01
`define MEM_PC4  2'b10
`define MEM_IMM  2'b11

// Canonical NOP: addi x0, x0, 0
`define NOP_INST 32'h00000013

`endif
