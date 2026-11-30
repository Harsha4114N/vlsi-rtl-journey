`timescale 1ns / 1ps

module tb_cpu_top_v2;

    reg         clk;
    reg         rst_n;
    wire [3:0]  pc;
    wire [15:0] instr;
    wire [3:0]  alu_result;
    wire [3:0]  wb_data;
    wire        halted;

    cpu_top_v2 uut (
        .clk        (clk),
        .rst_n      (rst_n),
        .pc         (pc),
        .instr      (instr),
        .alu_result (alu_result),
        .wb_data    (wb_data),
        .halted     (halted)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu_v2.vcd");
        $dumpvars(0, tb_cpu_top_v2);

        // Reset CPU & Data Memory
        rst_n = 1'b0;
        @(negedge clk);
        if (pc !== 4'd0) begin $display("ERROR: PC reset failed"); $finish; end
        rst_n = 1'b1;

        // PC=0..4: LDI R0=2, LDI R1=5, LDI R2=9, SW R1->mem[2], SW R2->mem[3]
        repeat (5) @(negedge clk);

        // PC=5: LW R3, 0(R0) -> must read 5 from mem[2]
        if (pc !== 4'd5 || wb_data !== 4'd5) begin
            $display("ERROR LW1 at pc=%0d: wb_data=%0d expected=5", pc, wb_data);
            $finish;
        end
        @(negedge clk);

        // PC=6: LW R1, 1(R0) -> must read 9 from mem[3]
        if (pc !== 4'd6 || wb_data !== 4'd9) begin
            $display("ERROR LW2 at pc=%0d: wb_data=%0d expected=9", pc, wb_data);
            $finish;
        end
        @(negedge clk);

        // PC=7: ADD R2, R3, R1 -> 5 + 9 = 14
        if (pc !== 4'd7 || alu_result !== 4'd14) begin
            $display("ERROR ADD at pc=%0d: alu_result=%0d expected=14", pc, alu_result);
            $finish;
        end
        @(negedge clk);

        // PC=8: SW R2, 2(R0) -> mem[4] <= 14
        @(negedge clk);

        // PC=9: BEQ R1, R2, 12 (9 != 14 -> not taken, advances to PC=10)
        @(negedge clk);

        // PC=10: LW R0, 2(R0) -> must read 14 back from mem[4]
        if (pc !== 4'd10 || wb_data !== 4'd14) begin
            $display("ERROR LW3 at pc=%0d: wb_data=%0d expected=14", pc, wb_data);
            $finish;
        end
        @(negedge clk);

        // PC=11: BEQ R0, R2, 13 (14 == 14 -> taken! Must jump over PC=12 to PC=13)
        @(negedge clk);

        // PC=13: HALT
        if (pc !== 4'd13 || halted !== 1'b1) begin
            $display("ERROR HALT: pc=%0d halted=%b expected pc=13 halted=1", pc, halted);
            $finish;
        end
        @(negedge clk);
        if (pc !== 4'd13 || halted !== 1'b1) begin
            $display("ERROR PC not frozen after HALT: pc=%0d", pc);
            $finish;
        end

        $display("SUCCESS: 16-bit Load-Store RISC CPU executed SW, LW, ALU, BEQ, and HALT!");
        $finish;
    end

endmodule
