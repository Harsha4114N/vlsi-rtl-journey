`timescale 1ns / 1ps

module tb_cpu_top_pipe;

    reg         clk;
    reg         rst_n;
    wire [3:0]  pc;
    wire [15:0] if_instr;
    wire [3:0]  ex_alu_result;
    wire [3:0]  wb_data;
    wire        halted;

    cpu_top_pipe uut (
        .clk           (clk),
        .rst_n         (rst_n),
        .pc            (pc),
        .if_instr      (if_instr),
        .ex_alu_result (ex_alu_result),
        .wb_data       (wb_data),
        .halted        (halted)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    integer cycles;

    initial begin
        $dumpfile("cpu_pipe.vcd");
        $dumpvars(0, tb_cpu_top_pipe);

        // Reset pipeline
        rst_n = 1'b0;
        @(negedge clk);
        if (pc !== 4'd0) begin $display("ERROR: PC reset failed"); $finish; end
        rst_n = 1'b1;

        // Run pipeline until HALT asserts in ID/EX stage (with timeout guard)
        cycles = 0;
        while (!halted && cycles < 30) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (!halted) begin
            $display("ERROR: Pipelined CPU failed to reach HALT within 30 cycles");
            $finish;
        end

        // In a 3-stage pipeline, IF is 1 word ahead of EX: HALT at PC=13 leaves PC_IF=14
        if (pc !== 4'd14) begin
            $display("ERROR: Expected PC=14 (HALT+1), got PC=%0d", pc);
            $finish;
        end

        // Advance extra cycles to verify HALT freezes pipeline at PC=14
        repeat (2) @(negedge clk);
        if (pc !== 4'd14 || halted !== 1'b1) begin
            $display("ERROR: Pipeline not frozen after HALT (pc=%0d)", pc);
            $finish;
        end

        // Check final register file contents via hierarchical peek (RTL sim)
        `ifndef GATE_LEVEL
        if (uut.u_regfile.regs[0] !== 4'd14 ||
            uut.u_regfile.regs[1] !== 4'd9  ||
            uut.u_regfile.regs[2] !== 4'd14 ||
            uut.u_regfile.regs[3] !== 4'd5) begin
            $display("ERROR RegFile mismatch: R0=%0d R1=%0d R2=%0d R3=%0d (expected 14,9,14,5)",
                     uut.u_regfile.regs[0], uut.u_regfile.regs[1],
                     uut.u_regfile.regs[2], uut.u_regfile.regs[3]);
            $finish;
        end
        `endif

        $display("SUCCESS: 3-Stage Pipelined RISC CPU passed Forwarding, Branch Flush, Load-Store, and HALT in %0d cycles!", cycles);
        $finish;
    end

endmodule
