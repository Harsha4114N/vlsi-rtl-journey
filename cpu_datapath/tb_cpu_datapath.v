`timescale 1ns / 1ps

module tb_cpu_datapath;

    reg        clk;
    reg        rst_n;
    reg        write_en;
    reg        src_sel;
    reg  [3:0] ext_data;
    reg  [1:0] write_addr;
    reg  [1:0] read_addr_1;
    reg  [1:0] read_addr_2;
    reg  [2:0] alu_op;
    wire [3:0] alu_result;
    wire       carry;
    wire       overflow;
    wire       zero;
    wire       negative;

    cpu_datapath uut (
        .clk         (clk),
        .rst_n       (rst_n),
        .write_en    (write_en),
        .src_sel     (src_sel),
        .ext_data    (ext_data),
        .write_addr  (write_addr),
        .read_addr_1 (read_addr_1),
        .read_addr_2 (read_addr_2),
        .alu_op      (alu_op),
        .alu_result  (alu_result),
        .carry       (carry),
        .overflow    (overflow),
        .zero        (zero),
        .negative    (negative)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("cpu_datapath.vcd");
        $dumpvars(0, tb_cpu_datapath);

        // 1. Reset all registers
        rst_n       = 1'b0;
        write_en    = 1'b0;
        src_sel     = 1'b0;
        ext_data    = 4'd0;
        write_addr  = 2'd0;
        read_addr_1 = 2'd0;
        read_addr_2 = 2'd0;
        alu_op      = 3'b000;
        @(negedge clk);
        rst_n = 1'b1;

        // 2. Load R0 = 4'd6
        write_en   = 1'b1;
        src_sel    = 1'b0;
        ext_data   = 4'd6;
        write_addr = 2'd0;
        @(negedge clk);

        // 3. Load R1 = 4'd3
        ext_data   = 4'd3;
        write_addr = 2'd1;
        @(negedge clk);

        // 4. ADD R2, R0, R1 -> 6 + 3 = 9 (4'h9)
        src_sel     = 1'b1;
        write_en    = 1'b1;
        write_addr  = 2'd2;
        read_addr_1 = 2'd0;
        read_addr_2 = 2'd1;
        alu_op      = 3'b000; // ADD
        #1;
        if (alu_result !== 4'd9) begin
            $display("ERROR ADD: got=%d expected=9", alu_result);
            $finish;
        end
        @(negedge clk); // R2 <= 9

        // 5. SUB R3, R2, R1 -> 9 - 3 = 6 (4'h6)
        write_addr  = 2'd3;
        read_addr_1 = 2'd2;
        read_addr_2 = 2'd1;
        alu_op      = 3'b001; // SUB
        #1;
        if (alu_result !== 4'd6) begin
            $display("ERROR SUB: got=%d expected=6", alu_result);
            $finish;
        end
        @(negedge clk); // R3 <= 6

        // 6. XOR R0, R2, R3 -> 4'b1001 ^ 4'b0110 = 4'b1111 (negative=1)
        write_addr  = 2'd0;
        read_addr_1 = 2'd2;
        read_addr_2 = 2'd3;
        alu_op      = 3'b100; // XOR
        #1;
        if (alu_result !== 4'b1111 || negative !== 1'b1) begin
            $display("ERROR XOR: got res=%b neg=%b expected 1111 / 1", alu_result, negative);
            $finish;
        end
        @(negedge clk); // R0 <= 4'b1111

        // 7. Read back R0 (4'b1111) and R2 (4'd9) with write disabled
        write_en    = 1'b0;
        read_addr_1 = 2'd0;
        read_addr_2 = 2'd2;
        alu_op      = 3'b010; // AND: 1111 & 1001 = 1001 (9)
        #1;
        if (alu_result !== 4'd9) begin
            $display("ERROR AND readback: got=%d expected=9", alu_result);
            $finish;
        end

        $display("SUCCESS: All single-cycle datapath load, arithmetic, logic, and readback checks passed!");
        $finish;
    end

endmodule
