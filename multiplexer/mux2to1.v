module mux2to1 (
    input  wire in0,
    input  wire in1,
    input  wire sel,
    output reg  y
);

    always @(*) begin
        if (sel == 1'b0)
            y = in0;
        else
            y = in1;
    end

endmodule
