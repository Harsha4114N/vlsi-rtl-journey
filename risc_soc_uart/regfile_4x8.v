module regfile_4x8 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       write_en,
    input  wire [1:0] write_addr,
    input  wire [7:0] write_data,
    input  wire [1:0] read_addr_1,
    input  wire [1:0] read_addr_2,
    output wire [7:0] read_data_1,
    output wire [7:0] read_data_2
);

    reg [7:0] regs [0:3];
    integer i;

    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < 4; i = i + 1)
                regs[i] <= 8'h00;
        end else if (write_en) begin
            regs[write_addr] <= write_data;
        end
    end

    assign read_data_1 = regs[read_addr_1];
    assign read_data_2 = regs[read_addr_2];

endmodule
