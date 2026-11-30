module regfile_4x4 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       write_en,
    input  wire [1:0] write_addr,
    input  wire [3:0] write_data,
    input  wire [1:0] read_addr_1,
    input  wire [1:0] read_addr_2,
    output wire [3:0] read_data_1,
    output wire [3:0] read_data_2
);

    reg [3:0] regs [0:3];
    integer k;

    // Synchronous write & reset (4 registers x 4 bits = 16 DFFs)
    always @(posedge clk) begin
        if (!rst_n) begin
            for (k = 0; k < 4; k = k + 1)
                regs[k] <= 4'b0000;
        end else if (write_en) begin
            regs[write_addr] <= write_data;
        end
    end

    // Dual independent combinational read ports
    assign read_data_1 = regs[read_addr_1];
    assign read_data_2 = regs[read_addr_2];

endmodule
