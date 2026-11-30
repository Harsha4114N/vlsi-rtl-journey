`timescale 1ns / 1ps

module tb_cpu_top;

    reg         clk;
    reg         rst_n;
    wire [2:0]  pc;
    wire [11:0] instr;
    wire [3:0]  alu_result;
    wire        halted;

    cpu_top uut (
        .clk        (clk),
        .rst_n      (rst_n),
        .pc         (pc),
        .instr      (instr),
        .alu_result (alu_result),
        .halted     (halted)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    integer cycle;

    initial begin
        $dumpfile("cpu_top.vcd");
        $dumpvars(0, tb_cpu_top);

        // Reset CPU
        rst_n = 1'b0;
        @(negedge clk);
        if (pc !== 3'd0) begin $display("ERROR: PC reset failed"); $finish; end
        rst_n = 1'b1;

        // Cycles 1-3: LDI R0=0, LDI R1=1, LDI R2=3
        repeat (3) @(negedge clk);

        // Loop Iterations 1 & 2: 3 cycles each (PC=3 ADD -> PC=4 BEQ -> PC=5 Jump -> PC=3)
        for (cycle = 1; cycle <= 2; cycle = cycle + 1) begin
            if (pc !== 3'd3 || alu_result !== cycle[3:0]) begin
                $display("ERROR Loop iter %0d: pc=%d alu_result=%d", cycle, pc, alu_result);
                $finish;
            end
            repeat (3) @(negedge clk);
        end

        // Loop Iteration 3 (Exit): 2 cycles (PC=3 ADD R0=3 -> PC=4 BEQ taken -> PC=6)
        if (pc !== 3'd3 || alu_result !== 4'd3) begin
            $display("ERROR Loop iter 3: pc=%d alu_result=%d", pc, alu_result);
            $finish;
        end
        repeat (2) @(negedge clk);

        // Verify loop exited via BEQ to PC=6 and computed R3 = 3 + 3 = 6
        if (pc !== 3'd6 || alu_result !== 4'd6) begin
            $display("ERROR Post-loop: pc=%d alu_result=%d expected pc=6 res=6", pc, alu_result);
            $finish;
        end
        @(negedge clk); // Advance to PC=7 (HALT)

        // Verify HALT state and PC freeze
        if (pc !== 3'd7 || halted !== 1'b1) begin
            $display("ERROR HALT: pc=%d halted=%b", pc, halted);
            $finish;
        end
        @(negedge clk); // Extra cycle to confirm PC stays frozen at 7
        if (pc !== 3'd7 || halted !== 1'b1) begin
            $display("ERROR PC not frozen after HALT: pc=%d", pc);
            $finish;
        end

        $display("SUCCESS: Autonomous 4-bit RISC CPU executed loop, branch, arithmetic, and HALT!");
        $finish;
    end

endmodule
