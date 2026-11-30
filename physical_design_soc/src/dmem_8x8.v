module dmem_8x8 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       mem_write_en,
    input  wire [2:0] addr,
    input  wire [7:0] write_data,
    output wire [7:0] read_data
);

    reg [7:0] mem [0:7];
    integer i;

    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1)
                mem[i] <= 8'h00;
        end else if (mem_write_en) begin
            mem[addr] <= write_data;
        end
    end

    assign read_data = mem[addr];

endmodule
