module cpu_top (
    input  wire        clk,
    input  wire        rst_n,
    output reg  [2:0]  pc,
    output wire [11:0] instr,
    output wire [3:0]  alu_result,
    output wire        halted
);

    wire        write_en;
    wire        src_sel;
    wire [3:0]  ext_data;
    wire [1:0]  write_addr;
    wire [1:0]  read_addr_1;
    wire [1:0]  read_addr_2;
    wire [2:0]  alu_op;
    wire        pc_branch;
    wire [2:0]  branch_target;
    wire        alu_zero;

    // 1. Program Counter (3-bit register)
    always @(posedge clk) begin
        if (!rst_n)
            pc <= 3'd0;
        else if (!halted) begin
            if (pc_branch)
                pc <= branch_target;
            else
                pc <= pc + 3'd1;
        end
    end

    // 2. Instruction Memory (8 x 12-bit ROM)
    imem_8x12 u_imem (
        .addr  (pc),
        .instr (instr)
    );

    // 3. Control Unit & Instruction Decoder
    control_unit u_ctrl (
        .instr         (instr),
        .alu_zero      (alu_zero),
        .write_en      (write_en),
        .src_sel       (src_sel),
        .ext_data      (ext_data),
        .write_addr    (write_addr),
        .read_addr_1   (read_addr_1),
        .read_addr_2   (read_addr_2),
        .alu_op        (alu_op),
        .pc_branch     (pc_branch),
        .branch_target (branch_target),
        .halted        (halted)
    );

    // 4. Execution Datapath (Register File + Write-Back Mux + ALU)
    cpu_datapath u_dp (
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
        .carry       (),
        .overflow    (),
        .zero        (alu_zero),
        .negative    ()
    );

endmodule
