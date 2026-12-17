`timescale 1ns / 1ps
`include "defines.vh"

module ALU(
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  ALU_operation,
    output reg  [31:0] res,
    output wire        zero
);

    always @(*) begin
        case (ALU_operation)
            `ALU_AND:  res = A & B;
            `ALU_OR:   res = A | B;
            `ALU_ADD:  res = A + B;
            `ALU_SUB:  res = A - B;
            `ALU_SLT:  res = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            `ALU_SLTU: res = (A < B) ? 32'd1 : 32'd0;
            `ALU_XOR:  res = A ^ B;
            `ALU_SRL:  res = A >> B[4:0];
            `ALU_SLL:  res = A << B[4:0];
            `ALU_SRA:  res = $signed(A) >>> B[4:0];
            default:   res = 32'b0;
        endcase
    end

    assign zero = (res == 32'b0);

endmodule
