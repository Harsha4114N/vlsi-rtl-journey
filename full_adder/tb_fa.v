`timescale 1ns / 1ps

module tb_full_adder;
    reg  a, b, cin;
    wire sum, cout;

    // Instantiate the Unit Under Test (UUT)
    full_adder_dataflow uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer i;

    initial begin
        
	$dumpfile("fa.vcd");
	$dumpvars(0, tb_full_adder);
	
	$monitor("Time=%0t | a=%b b=%b cin=%b | sum=%b cout=%b", $time, a, b, cin, sum, cout);

        // Cycle through all 8 input states (000 to 111)
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            #10;
        end

        $finish;
    end
endmodule
