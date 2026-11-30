module dmem_8x4 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       mem_write_en,
    input  wire [2:0] addr,
    input  wire [3:0] write_data,
    output wire [3:0] read_data
);

    reg [3:0] mem [0:7];
    integer i;

    // Synchronous reset & write (8 words x 4 bits = 32 DFFs)
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1)
                mem[i] <= 4'b0000;
        end else if (mem_write_en) begin
            mem[addr] <= write_data;
        end
    end

    // Combinational read port for single-cycle LW execution
    assign read_data = mem[addr];

endmodule
