`timescale 1ns / 1ps

module tb_post_route_sdf;

    supply1     VPWR;
    supply0     VGND;
    reg         clk;
    reg         rst_n;
    wire [3:0]  pc;
    wire [15:0] if_instr;
    wire [3:0]  ex_alu_result;
    wire [3:0]  wb_data;
    wire        halted;

    cpu_top_pipe uut (
        .VPWR          (VPWR),
        .VGND          (VGND),
        .clk           (clk),
        .rst_n         (rst_n),
        .pc            (pc),
        .if_instr      (if_instr),
        .ex_alu_result (ex_alu_result),
        .wb_data       (wb_data),
        .halted        (halted)
    );

    initial begin
        `ifdef SDF_FILE
            $sdf_annotate(`SDF_FILE, uut, , "sdf_annotate.log", "TYPICAL");
        `endif
    end

    // 100 MHz Clock (10.0 ns period)
    initial clk = 1'b0;
    always #5.0 clk = ~clk;

    integer cycles;
    reg     saw_14;

    initial begin
        $dumpfile("post_route_sdf.vcd");
        $dumpvars(0, tb_post_route_sdf);

        saw_14 = 1'b0;
        rst_n  = 1'b0;
        repeat (2) @(negedge clk);
        rst_n  = 1'b1;

        cycles = 0;
        while (!halted && cycles < 30) begin
            @(posedge clk);
            #9.0; // Sample 1.0 ns before next clock edge
            if (wb_data === 4'd14)
                saw_14 = 1'b1;
            cycles = cycles + 1;
        end

        if (!halted) begin
            $display("ERROR: Post-route netlist failed to reach HALT within 30 cycles");
            $finish;
        end

        if (!saw_14) begin
            $display("ERROR: Forwarded/loaded result 14 never settled on wb_data");
            $finish;
        end

        @(posedge clk);
        #9.0;
        if (pc !== 4'd14 || halted !== 1'b1) begin
            $display("ERROR: Expected frozen PC=14 at HALT, got PC=%0d halted=%b", pc, halted);
            $finish;
        end

        $display("SUCCESS: SkyWater 130nm Post-Route SDF Timing Sim passed at 100 MHz in %0d cycles (t=%0.3f ns)!",
                 cycles, $realtime);
        $finish;
    end

endmodule
