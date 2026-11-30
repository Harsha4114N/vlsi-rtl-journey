module cpu_top_v2 (
    input  wire        clk,
    input  wire        rst_n,
    output reg  [3:0]  pc,
    output wire [15:0] instr,
    output wire [3:0]  alu_result,
    output wire [3:0]  wb_data,
    output wire        halted
);

    wire        reg_write_en;
    wire        mem_write_en;
    wire        alu_b_sel;
    wire [1:0]  wb_sel;
    wire [3:0]  imm_off;
    wire [1:0]  write_addr;
    wire [1:0]  read_addr_1;
    wire [1:0]  read_addr_2;
    wire [2:0]  alu_op;
    wire        pc_branch;
    wire [3:0]  branch_target;
    wire        alu_zero;

    wire [3:0]  reg_data_1;
    wire [3:0]  reg_data_2;
    wire [3:0]  alu_in_b;
    wire [3:0]  dmem_read_data;

    // 1. 4-Bit Program Counter
    always @(posedge clk) begin
        if (!rst_n)
            pc <= 4'd0;
        else if (!halted) begin
            if (pc_branch)
                pc <= branch_target;
            else
                pc <= pc + 4'd1;
        end
    end

    // 2. 16x16 Instruction Memory
    imem_16x16 u_imem (
        .addr  (pc),
        .instr (instr)
    );

    // 3. Control Unit v2
    control_unit_v2 u_ctrl (
        .instr         (instr),
        .alu_zero      (alu_zero),
        .reg_write_en  (reg_write_en),
        .mem_write_en  (mem_write_en),
        .alu_b_sel     (alu_b_sel),
        .wb_sel        (wb_sel),
        .imm_off       (imm_off),
        .write_addr    (write_addr),
        .read_addr_1   (read_addr_1),
        .read_addr_2   (read_addr_2),
        .alu_op        (alu_op),
        .pc_branch     (pc_branch),
        .branch_target (branch_target),
        .halted        (halted)
    );

    // 4. Write-Back Multiplexer (00=ALU, 01=Immediate, 10=Data Memory)
    assign wb_data = (wb_sel == 2'b01) ? imm_off :
                     (wb_sel == 2'b10) ? dmem_read_data :
                                         alu_result;

    // 5. 4x4 Register File
    regfile_4x4 u_regfile (
        .clk         (clk),
        .rst_n       (rst_n),
        .write_en    (reg_write_en),
        .write_addr  (write_addr),
        .write_data  (wb_data),
        .read_addr_1 (read_addr_1),
        .read_addr_2 (read_addr_2),
        .read_data_1 (reg_data_1),
        .read_data_2 (reg_data_2)
    );

    // 6. ALU Operand-B Mux & 4-Bit ALU
    assign alu_in_b = alu_b_sel ? imm_off : reg_data_2;

    alu #(.WIDTH(4)) u_alu (
        .a        (reg_data_1),
        .b        (alu_in_b),
        .alu_op   (alu_op),
        .result   (alu_result),
        .carry    (),
        .overflow (),
        .zero     (alu_zero),
        .negative ()
    );

    // 7. 8x4 Data Memory (RAM)
    dmem_8x4 u_dmem (
        .clk          (clk),
        .rst_n        (rst_n),
        .mem_write_en (mem_write_en),
        .addr         (alu_result[2:0]),
        .write_data   (reg_data_2),
        .read_data    (dmem_read_data)
    );

endmodule
