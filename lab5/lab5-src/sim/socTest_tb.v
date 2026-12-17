`timescale 1ns / 1ps

module socTest_tb;
    reg clk;
    reg rst;
    reg INT0;

    integer i;
    integer errors;
    integer started;
    reg [31:0] expected [0:31];

    `ifndef ROM_FILE
    `define ROM_FILE "noHazard.mem"
    `endif
    `ifndef RAM_FILE
    `define RAM_FILE "D_mem.mem"
    `endif

    socTest #(
        .ROM_FILE(`ROM_FILE),
        .RAM_FILE(`RAM_FILE)
    ) m0(
        .clk(clk),
        .rst(rst),
        .INT0(INT0)
    );

    always #5 clk = ~clk;

    task init_expected;
        begin
            for (i = 0; i < 32; i = i + 1)
                expected[i] = 32'b0;

            `ifdef TEST_NOHazard
            expected[1]  = 32'h00000001;
            expected[2]  = 32'h00000001;
            expected[3]  = 32'h00000001;
            expected[4]  = 32'h00000001;
            expected[5]  = 32'h80000000;
            expected[6]  = 32'h00000002;
            expected[7]  = 32'h00000000;
            expected[8]  = 32'h00000000;
            expected[9]  = 32'hffffffff;
            expected[10] = 32'h00000001;
            expected[11] = 32'h00000001;
            expected[12] = 32'h000000aa;
            expected[13] = 32'h40000000;
            expected[14] = 32'h00000000;
            expected[15] = 32'hffffffff;
            expected[16] = 32'h00000002;
            expected[17] = 32'h00000001;
            expected[18] = 32'h80000000;
            expected[19] = 32'h00000000;
            expected[20] = 32'h20000000;
            expected[21] = 32'h00000000;
            expected[22] = 32'h7fffffff;
            expected[23] = 32'h00000002;
            expected[24] = 32'h00000003;
            expected[25] = 32'h00000001;
            expected[26] = 32'h200000ff;
            expected[27] = 32'h80000001;
            expected[29] = 32'h000000af;
            expected[30] = 32'h20000001;
            expected[31] = 32'h80000000;
            `elsif TEST_HAZARD_NOP
            expected[1]  = 32'h00000001;
            expected[2]  = 32'h00000001;
            expected[3]  = 32'h00000001;
            expected[4]  = 32'h00000001;
            expected[5]  = 32'h80000000;
            expected[6]  = 32'h80000001;
            expected[7]  = 32'h00000000;
            expected[8]  = 32'h00000001;
            expected[9]  = 32'hfffffffe;
            expected[10] = 32'h80000001;
            expected[11] = 32'h40000000;
            expected[12] = 32'h00000001;
            expected[13] = 32'h80000000;
            expected[14] = 32'h00000001;
            expected[15] = 32'h00000001;
            expected[16] = 32'h00000666;
            `elsif TEST_ISA
            expected[1]  = 32'h12345000;
            expected[2]  = 32'h00000008;
            expected[3]  = 32'h34500000;
            expected[4]  = 32'h00123450;
            expected[5]  = 32'h00123450;
            expected[6]  = 32'hffffffff;
            expected[7]  = 32'hffffffff;
            expected[8]  = 32'h00000000;
            expected[9]  = 32'h00000000;
            expected[10] = 32'hffffffff;
            expected[11] = 32'h34500000;
            expected[12] = 32'h00000041;
            expected[13] = 32'h00000034;
            expected[14] = 32'h00000055;
            `elsif TEST_HAZARD_STALL
            expected[1]  = 32'h00000001;
            expected[2]  = 32'h00000001;
            expected[3]  = 32'h00000001;
            expected[4]  = 32'h00000001;
            expected[5]  = 32'h80000000;
            expected[6]  = 32'h80000001;
            expected[7]  = 32'h00000000;
            expected[8]  = 32'h00000001;
            expected[9]  = 32'hfffffffe;
            expected[10] = 32'h80000001;
            expected[11] = 32'h40000000;
            expected[12] = 32'h00000001;
            expected[13] = 32'h80000000;
            expected[14] = 32'h00000001;
            expected[15] = 32'h00000001;
            expected[16] = 32'h00000666;
            `endif
        end
    endtask

    task check_registers;
        begin
            for (i = 0; i < 32; i = i + 1) begin
                if (m0.debug_regs[i*32 +: 32] !== expected[i]) begin
                    errors = errors + 1;
                    $display("FAIL x%0d: got %h, expected %h",
                             i, m0.debug_regs[i*32 +: 32], expected[i]);
                end
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        INT0 = 1'b0;
        errors = 0;
        started = 0;
        init_expected();

        #23 rst = 1'b0;
        #50000;

        $fatal(1, "FAIL timeout at pc=%h", m0.PC_out);
    end

    `ifdef TEST_ISA
    integer isa_wait;
    initial isa_wait = 0;
    always @(negedge clk) begin
        if (!rst) begin
            if (m0.PC_out == 32'h00000044) begin
                if (isa_wait < 8)
                    isa_wait = isa_wait + 1;
                else begin
                    check_registers();
                    if (errors == 0) begin
                        $display("PASS Lab5 ISA checkpoint: pc=0x44");
                        $finish;
                    end
                    else begin
                        $fatal(1, "FAIL Lab5 ISA checkpoint with %0d error(s)", errors);
                    end
                end
            end
        end
    end
    `else
    always @(negedge clk) begin
        if (!rst) begin
            if (m0.PC_out != 32'b0)
                started = 1;
            else if (started) begin
                check_registers();
                if (errors == 0) begin
                    $display("PASS Lab5 checkpoint: returned to pc=0");
                    $finish;
                end
                else begin
                    $fatal(1, "FAIL Lab5 checkpoint with %0d error(s)", errors);
                end
            end
        end
    end
    `endif

endmodule
