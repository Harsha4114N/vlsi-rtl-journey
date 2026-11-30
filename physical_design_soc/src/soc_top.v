module soc_top (
    input  wire        clk,
    input  wire        rst_n,
    output reg  [4:0]  pc,
    output wire [7:0]  wb_data,
    output wire        uart_tx,
    output wire        uart_busy,
    output wire        halted
);

    // =========================================================================
    // STAGE 1: INSTRUCTION FETCH (IF)
    // =========================================================================
    wire [19:0] if_instr;
    wire        ex_pc_branch;
    wire [4:0]  ex_branch_target;
    wire        ex_halted;

    assign halted = ex_halted;

    always @(posedge clk) begin
        if (!rst_n)
            pc <= 5'd0;
        else if (!ex_halted) begin
            if (ex_pc_branch)
                pc <= ex_branch_target;
            else
                pc <= pc + 5'd1;
        end
    end

    imem_32x20 u_imem (
        .addr  (pc),
        .instr (if_instr)
    );

    // =========================================================================
    // IF / ID-EX PIPELINE REGISTER
    // =========================================================================
    reg [19:0] id_ex_instr;
    reg        id_ex_valid;

    always @(posedge clk) begin
        if (!rst_n) begin
            id_ex_instr <= 20'h00000;
            id_ex_valid <= 1'b0;
        end else if (!ex_halted) begin
            if (ex_pc_branch) begin
                id_ex_instr <= 20'h00000;
                id_ex_valid <= 1'b0;
            end else begin
                id_ex_instr <= if_instr;
                id_ex_valid <= 1'b1;
            end
        end
    end

    // =========================================================================
    // STAGE 2: DECODE, EX/WB FORWARDING, ALU & MMIO BUS (ID/EX)
    // =========================================================================
    wire        raw_reg_write_en;
    wire        raw_mem_write_en;
    wire        ex_alu_b_sel;
    wire [1:0]  ex_wb_sel;
    wire [7:0]  ex_imm_off;
    wire [1:0]  ex_write_addr;
    wire [1:0]  ex_read_addr_1;
    wire [1:0]  ex_read_addr_2;
    wire [2:0]  ex_alu_op;
    wire        raw_pc_branch;
    wire        raw_halted;
    wire        ex_alu_zero;

    control_unit_8b u_ctrl (
        .instr         (id_ex_instr),
        .alu_zero      (ex_alu_zero),
        .reg_write_en  (raw_reg_write_en),
        .mem_write_en  (raw_mem_write_en),
        .alu_b_sel     (ex_alu_b_sel),
        .wb_sel        (ex_wb_sel),
        .imm_off       (ex_imm_off),
        .write_addr    (ex_write_addr),
        .read_addr_1   (ex_read_addr_1),
        .read_addr_2   (ex_read_addr_2),
        .alu_op        (ex_alu_op),
        .pc_branch     (raw_pc_branch),
        .branch_target (ex_branch_target),
        .halted        (raw_halted)
    );

    wire ex_reg_write_en = id_ex_valid && raw_reg_write_en;
    wire ex_mem_write_en = id_ex_valid && raw_mem_write_en;
    assign ex_pc_branch  = id_ex_valid && raw_pc_branch;
    assign ex_halted     = id_ex_valid && raw_halted;

    wire [7:0] rf_data_1;
    wire [7:0] rf_data_2;
    reg        wb_reg_write_en;
    reg  [1:0] wb_write_addr;
    reg  [7:0] wb_data_reg;

    assign wb_data = wb_data_reg;

    regfile_4x8 u_regfile (
        .clk         (clk),
        .rst_n       (rst_n),
        .write_en    (wb_reg_write_en),
        .write_addr  (wb_write_addr),
        .write_data  (wb_data_reg),
        .read_addr_1 (ex_read_addr_1),
        .read_addr_2 (ex_read_addr_2),
        .read_data_1 (rf_data_1),
        .read_data_2 (rf_data_2)
    );

    // EX/WB Forwarding Unit
    wire fwd_a_sel = wb_reg_write_en && (wb_write_addr == ex_read_addr_1);
    wire fwd_b_sel = wb_reg_write_en && (wb_write_addr == ex_read_addr_2);

    wire [7:0] op_a_fwd = fwd_a_sel ? wb_data_reg : rf_data_1;
    wire [7:0] op_b_fwd = fwd_b_sel ? wb_data_reg : rf_data_2;
    wire [7:0] alu_in_b = ex_alu_b_sel ? ex_imm_off : op_b_fwd;

    wire [7:0] ex_alu_result;

    alu #(.WIDTH(8)) u_alu (
        .a        (op_a_fwd),
        .b        (alu_in_b),
        .alu_op   (ex_alu_op),
        .result   (ex_alu_result),
        .carry    (),
        .overflow (),
        .zero     (ex_alu_zero),
        .negative ()
    );

    // Memory-Mapped I/O Address Decoder (0x0..0x7 = RAM, 0x8 = UART_TX, 0x9 = UART_STAT)
    wire [3:0] mmio_addr      = ex_alu_result[3:0];
    wire       ram_write_en   = ex_mem_write_en && (mmio_addr[3] == 1'b0);
    wire       uart_tx_start  = ex_mem_write_en && (mmio_addr == 4'h8);

    wire [7:0] dmem_read_data;

    dmem_8x8 u_dmem (
        .clk          (clk),
        .rst_n        (rst_n),
        .mem_write_en (ram_write_en),
        .addr         (mmio_addr[2:0]),
        .write_data   (op_b_fwd),
        .read_data    (dmem_read_data)
    );

    uart_tx #(.CLKS_PER_BIT(16)) u_uart (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (uart_tx_start),
        .tx_data  (op_b_fwd),
        .tx       (uart_tx),
        .busy     (uart_busy)
    );

    wire [7:0] mmio_read_data = (mmio_addr == 4'h9) ? {7'd0, uart_busy} : dmem_read_data;

    wire [7:0] ex_wb_mux_out = (ex_wb_sel == 2'b01) ? ex_imm_off :
                               (ex_wb_sel == 2'b10) ? mmio_read_data :
                                                      ex_alu_result;

    // =========================================================================
    // EX / WB PIPELINE REGISTER & STAGE 3: WRITE-BACK (WB)
    // =========================================================================
    always @(posedge clk) begin
        if (!rst_n) begin
            wb_reg_write_en <= 1'b0;
            wb_write_addr   <= 2'd0;
            wb_data_reg     <= 8'h00;
        end else if (!ex_halted) begin
            wb_reg_write_en <= ex_reg_write_en;
            wb_write_addr   <= ex_write_addr;
            wb_data_reg     <= ex_wb_mux_out;
        end else begin
            wb_reg_write_en <= 1'b0;
        end
    end

endmodule
