module cpu_datapath (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       write_en,
    input  wire       src_sel,     // 0 = load external data, 1 = write back ALU result
    input  wire [3:0] ext_data,
    input  wire [1:0] write_addr,
    input  wire [1:0] read_addr_1,
    input  wire [1:0] read_addr_2,
    input  wire [2:0] alu_op,
    output wire [3:0] alu_result,
    output wire       carry,
    output wire       overflow,
    output wire       zero,
    output wire       negative
);

    wire [3:0] op_a;
    wire [3:0] op_b;
    wire [3:0] wb_data;

    // Write-back multiplexer
    assign wb_data = src_sel ? alu_result : ext_data;

    // 4x4 Register File
    regfile_4x4 u_regfile (
        .clk         (clk),
        .rst_n       (rst_n),
        .write_en    (write_en),
        .write_addr  (write_addr),
        .write_data  (wb_data),
        .read_addr_1 (read_addr_1),
        .read_addr_2 (read_addr_2),
        .read_data_1 (op_a),
        .read_data_2 (op_b)
    );

    // 4-Bit Execution ALU (reused directly from ../alu/alu.v)
    alu #(.WIDTH(4)) u_alu (
        .a        (op_a),
        .b        (op_b),
        .alu_op   (alu_op),
        .result   (alu_result),
        .carry    (carry),
        .overflow (overflow),
        .zero     (zero),
        .negative (negative)
    );

endmodule
