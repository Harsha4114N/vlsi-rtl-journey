module counter4bit (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire       load,
    input  wire       up_down, // 1 = count up, 0 = count down
    input  wire [3:0] data_in,
    output reg  [3:0] count,
    output wire       tc       // Terminal count (15 when up, 0 when down)
);

    always @(posedge clk) begin
        if (!rst_n)
            count <= 4'b0000;
        else if (load)
            count <= data_in;
        else if (en) begin
            if (up_down)
                count <= count + 4'd1;
            else
                count <= count - 4'd1;
        end
    end

    assign tc = up_down ? (count == 4'hF) : (count == 4'h0);

endmodule
