module rv32_soc_top (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        ext_irq,
    output reg  [31:0] pc,
    output wire [31:0] wb_data,
    output wire        uart_tx,
    output wire        uart_busy,
    output wire        spi_sclk,
    output wire        spi_mosi,
    input  wire        spi_miso,
    output wire        spi_cs_n,
    output wire        halted
);

    // =========================================================================
    // MACHINE-MODE CSR & INTERRUPT CONTROLLER STATE
    // =========================================================================
    reg         mstatus_mie;
    reg         mstatus_mpie;
    reg         mie_meie;
    reg         mie_mtie;
    reg  [31:0] mtvec;
    reg  [31:0] mepc;
    reg  [31:0] mcause;

    // Memory-Mapped Hardware Timer
    reg  [31:0] timer_cnt;
    reg  [31:0] timer_cmp;
    wire        timer_irq = (timer_cmp != 32'd0) && (timer_cnt >= timer_cmp);

    wire        irq_pending = mstatus_mie && ((mie_meie && ext_irq) || (mie_mtie && timer_irq));

    // =========================================================================
    // STAGE 1: INSTRUCTION FETCH (IF)
    // =========================================================================
    wire [31:0] if_instr;
    wire        ex_pc_redirect;
    wire [31:0] ex_redirect_target;
    wire        ex_halted;
    wire        ex_is_csr;
    wire        ex_is_mret;
    reg         id_ex_valid;

    // Sample interrupts cleanly on any valid non-CSR, non-redirect, non-halted instruction
    wire        take_trap = irq_pending && id_ex_valid && !ex_halted && !ex_is_csr && !ex_is_mret;

    assign halted = ex_halted;

    always @(posedge clk) begin
        if (!rst_n)
            pc <= 32'h0000_0000;
        else if (!ex_halted) begin
            if (take_trap)
                pc <= {mtvec[31:2], 2'b00};
            else if (ex_is_mret)
                pc <= mepc;
            else if (ex_pc_redirect)
                pc <= ex_redirect_target;
            else
                pc <= pc + 32'd4;
        end
    end

    rv32_imem u_imem (
        .word_addr (pc[7:2]),
        .instr     (if_instr)
    );

    // =========================================================================
    // IF / ID-EX PIPELINE REGISTER
    // =========================================================================
    reg [31:0] id_ex_instr;
    reg [31:0] id_ex_pc;

    always @(posedge clk) begin
        if (!rst_n) begin
            id_ex_instr <= 32'h0000_0013;
            id_ex_pc    <= 32'h0000_0000;
            id_ex_valid <= 1'b0;
        end else if (!ex_halted) begin
            if (take_trap || ex_is_mret || ex_pc_redirect) begin
                id_ex_instr <= 32'h0000_0013;
                id_ex_pc    <= 32'h0000_0000;
                id_ex_valid <= 1'b0;
            end else begin
                id_ex_instr <= if_instr;
                id_ex_pc    <= pc;
                id_ex_valid <= 1'b1;
            end
        end
    end

    // =========================================================================
    // STAGE 2: RV32I DECODE, FORWARDING, ALU, CSR & MMIO BUS (ID/EX)
    // =========================================================================
    wire        raw_reg_write_en;
    wire        raw_mem_write_en;
    wire        ex_alu_a_sel;
    wire        ex_alu_b_sel;
    wire [1:0]  ex_wb_sel;
    wire [2:0]  ex_imm_sel;
    wire [3:0]  ex_alu_op;
    wire        raw_is_branch;
    wire        raw_is_jal;
    wire        raw_is_jalr;
    wire        raw_is_csr;
    wire        raw_is_mret;
    wire        raw_halted;

    rv32_control u_ctrl (
        .instr        (id_ex_instr),
        .reg_write_en (raw_reg_write_en),
        .mem_write_en (raw_mem_write_en),
        .alu_a_sel    (ex_alu_a_sel),
        .alu_b_sel    (ex_alu_b_sel),
        .wb_sel       (ex_wb_sel),
        .imm_sel      (ex_imm_sel),
        .alu_op       (ex_alu_op),
        .is_branch    (raw_is_branch),
        .is_jal       (raw_is_jal),
        .is_jalr      (raw_is_jalr),
        .is_csr       (raw_is_csr),
        .is_mret      (raw_is_mret),
        .halted       (raw_halted)
    );

    wire [4:0]  ex_rs1        = id_ex_instr[19:15];
    wire [4:0]  ex_rs2        = id_ex_instr[24:20];
    wire [4:0]  ex_write_addr = id_ex_instr[11:7];
    wire [2:0]  ex_funct3     = id_ex_instr[14:12];
    wire [11:0] ex_csr_addr   = id_ex_instr[31:20];

    wire ex_reg_write_en = id_ex_valid && raw_reg_write_en && !take_trap;
    wire ex_mem_write_en = id_ex_valid && raw_mem_write_en && !take_trap;
    wire ex_is_branch    = id_ex_valid && raw_is_branch;
    wire ex_is_jal       = id_ex_valid && raw_is_jal;
    wire ex_is_jalr      = id_ex_valid && raw_is_jalr;
    assign ex_is_csr     = id_ex_valid && raw_is_csr;
    assign ex_is_mret    = id_ex_valid && raw_is_mret;
    assign ex_halted     = id_ex_valid && raw_halted;

    wire [31:0] ex_imm;
    rv32_imm_gen u_imm_gen (
        .instr   (id_ex_instr),
        .imm_sel (ex_imm_sel),
        .imm_out (ex_imm)
    );

    wire [31:0] rf_data_1;
    wire [31:0] rf_data_2;
    reg         wb_reg_write_en;
    reg  [4:0]  wb_write_addr;
    reg  [31:0] wb_data_reg;

    assign wb_data = wb_data_reg;

    rv32_regfile u_regfile (
        .clk         (clk),
        .rst_n       (rst_n),
        .write_en    (wb_reg_write_en),
        .write_addr  (wb_write_addr),
        .write_data  (wb_data_reg),
        .read_addr_1 (ex_rs1),
        .read_addr_2 (ex_rs2),
        .read_data_1 (rf_data_1),
        .read_data_2 (rf_data_2)
    );

    // EX/WB Forwarding Unit
    wire fwd_a_sel = wb_reg_write_en && (wb_write_addr != 5'd0) && (wb_write_addr == ex_rs1);
    wire fwd_b_sel = wb_reg_write_en && (wb_write_addr != 5'd0) && (wb_write_addr == ex_rs2);

    wire [31:0] op_a_fwd = fwd_a_sel ? wb_data_reg : rf_data_1;
    wire [31:0] op_b_fwd = fwd_b_sel ? wb_data_reg : rf_data_2;

    wire [31:0] alu_in_a = ex_alu_a_sel ? id_ex_pc : op_a_fwd;
    wire [31:0] alu_in_b = ex_alu_b_sel ? ex_imm   : op_b_fwd;

    wire [31:0] ex_alu_result;

    rv32_alu u_alu (
        .a      (alu_in_a),
        .b      (alu_in_b),
        .alu_op (ex_alu_op),
        .result (ex_alu_result),
        .zero   ()
    );

    // CSR Read & Update Logic
    reg [31:0] csr_read_data;
    always @(*) begin
        case (ex_csr_addr)
            12'h300: csr_read_data = {24'd0, mstatus_mpie, 3'd0, mstatus_mie, 3'd0};
            12'h304: csr_read_data = {20'd0, mie_meie, 3'd0, mie_mtie, 7'd0};
            12'h305: csr_read_data = mtvec;
            12'h341: csr_read_data = mepc;
            12'h342: csr_read_data = mcause;
            12'h344: csr_read_data = {20'd0, ext_irq, 3'd0, timer_irq, 7'd0};
            default: csr_read_data = 32'h0000_0000;
        endcase
    end

    wire [31:0] csr_operand   = ex_funct3[2] ? {27'd0, ex_rs1} : op_a_fwd;
    wire [31:0] csr_write_val = (ex_funct3[1:0] == 2'b01) ? csr_operand :
                                (ex_funct3[1:0] == 2'b10) ? (csr_read_data | csr_operand) :
                                                            (csr_read_data & ~csr_operand);

    // Memory-Mapped I/O Decoder
    wire        is_mmio_space   = (ex_alu_result[31:28] == 4'h1);
    wire [7:0]  mmio_offset     = ex_alu_result[7:0];
    wire        ram_write_en    = ex_mem_write_en && !is_mmio_space;
    wire        uart_tx_start   = ex_mem_write_en && is_mmio_space && (mmio_offset == 8'h00);
    wire        spi_tx_start    = ex_mem_write_en && is_mmio_space && (mmio_offset == 8'h10);
    wire        timer_cmp_write = ex_mem_write_en && is_mmio_space && (mmio_offset == 8'h20);
    wire        timer_cnt_write = ex_mem_write_en && is_mmio_space && (mmio_offset == 8'h24);

    // Sequential CSR, Trap, and Timer Updates
    always @(posedge clk) begin
        if (!rst_n) begin
            mstatus_mie  <= 1'b0;
            mstatus_mpie <= 1'b0;
            mie_meie     <= 1'b0;
            mie_mtie     <= 1'b0;
            mtvec        <= 32'h0000_0000;
            mepc         <= 32'h0000_0000;
            mcause       <= 32'h0000_0000;
            timer_cnt    <= 32'd0;
            timer_cmp    <= 32'd0;
        end else begin
            // Hardware Timer Counter
            if (timer_cnt_write)
                timer_cnt <= op_b_fwd;
            else
                timer_cnt <= timer_cnt + 32'd1;

            if (timer_cmp_write)
                timer_cmp <= op_b_fwd;

            // Trap Entry / MRET / CSR Write
            if (take_trap) begin
                mepc         <= id_ex_pc;
                mcause       <= (mie_meie && ext_irq) ? 32'h8000_000B : 32'h8000_0007;
                mstatus_mpie <= mstatus_mie;
                mstatus_mie  <= 1'b0;
            end else if (ex_is_mret) begin
                mstatus_mie  <= mstatus_mpie;
                mstatus_mpie <= 1'b1;
            end else if (ex_is_csr) begin
                case (ex_csr_addr)
                    12'h300: begin
                        mstatus_mie  <= csr_write_val[3];
                        mstatus_mpie <= csr_write_val[7];
                    end
                    12'h304: begin
                        mie_meie <= csr_write_val[11];
                        mie_mtie <= csr_write_val[7];
                    end
                    12'h305: mtvec  <= {csr_write_val[31:2], 2'b00};
                    12'h341: mepc   <= {csr_write_val[31:2], 2'b00};
                    12'h342: mcause <= csr_write_val;
                    default: ;
                endcase
            end
        end
    end

    // Branch & Jump Resolution
    reg ex_branch_taken;
    always @(*) begin
        case (ex_funct3)
            3'b000:  ex_branch_taken = (op_a_fwd == op_b_fwd);
            3'b001:  ex_branch_taken = (op_a_fwd != op_b_fwd);
            3'b100:  ex_branch_taken = ($signed(op_a_fwd) <  $signed(op_b_fwd));
            3'b101:  ex_branch_taken = ($signed(op_a_fwd) >= $signed(op_b_fwd));
            3'b110:  ex_branch_taken = (op_a_fwd <  op_b_fwd);
            3'b111:  ex_branch_taken = (op_a_fwd >= op_b_fwd);
            default: ex_branch_taken = 1'b0;
        endcase
    end

    assign ex_pc_redirect = (ex_is_branch && ex_branch_taken) || ex_is_jal || ex_is_jalr;
    assign ex_redirect_target = ex_is_jalr ? ((op_a_fwd + ex_imm) & 32'hFFFF_FFFE)
                                           : (id_ex_pc + ex_imm);

    // Data RAM & Peripherals
    wire [31:0] dmem_read_data;
    rv32_dmem u_dmem (
        .clk          (clk),
        .rst_n        (rst_n),
        .mem_write_en (ram_write_en),
        .word_addr    (ex_alu_result[5:2]),
        .write_data   (op_b_fwd),
        .read_data    (dmem_read_data)
    );

    rv32_uart_tx #(.CLKS_PER_BIT(16)) u_uart (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (uart_tx_start),
        .tx_data  (op_b_fwd[7:0]),
        .tx       (uart_tx),
        .busy     (uart_busy)
    );

    wire [7:0] spi_rx_data;
    wire       spi_busy;
    rv32_spi_master #(.HALF_PERIOD(4)) u_spi (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (spi_tx_start),
        .tx_data  (op_b_fwd[7:0]),
        .rx_data  (spi_rx_data),
        .busy     (spi_busy),
        .spi_sclk (spi_sclk),
        .spi_mosi (spi_mosi),
        .spi_miso (spi_miso),
        .spi_cs_n (spi_cs_n)
    );

    reg [31:0] mmio_read_data;
    always @(*) begin
        if (!is_mmio_space)
            mmio_read_data = dmem_read_data;
        else begin
            case (mmio_offset)
                8'h04:   mmio_read_data = {31'd0, uart_busy};
                8'h14:   mmio_read_data = {31'd0, spi_busy};
                8'h18:   mmio_read_data = {24'd0, spi_rx_data};
                8'h20:   mmio_read_data = timer_cmp;
                8'h24:   mmio_read_data = timer_cnt;
                default: mmio_read_data = 32'h0000_0000;
            endcase
        end
    end

    wire [31:0] ex_pc_plus_4   = id_ex_pc + 32'd4;
    wire [31:0] ex_wb_mux_out  = (ex_wb_sel == 2'b01) ? mmio_read_data :
                                 (ex_wb_sel == 2'b10) ? ex_pc_plus_4   :
                                 (ex_wb_sel == 2'b11) ? csr_read_data  :
                                                        ex_alu_result;

    // =========================================================================
    // EX / WB PIPELINE REGISTER & STAGE 3: WRITE-BACK (WB)
    // =========================================================================
    always @(posedge clk) begin
        if (!rst_n) begin
            wb_reg_write_en <= 1'b0;
            wb_write_addr   <= 5'd0;
            wb_data_reg     <= 32'h0000_0000;
        end else if (!ex_halted) begin
            wb_reg_write_en <= ex_reg_write_en;
            wb_write_addr   <= ex_write_addr;
            wb_data_reg     <= ex_wb_mux_out;
        end else begin
            wb_reg_write_en <= 1'b0;
        end
    end

endmodule
