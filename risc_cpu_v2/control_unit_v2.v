module control_unit_v2 (
    input  wire [15:0] instr,
    input  wire        alu_zero,
    output reg         reg_write_en,
    output reg         mem_write_en,
    output reg         alu_b_sel,     // 0 = R[rs2], 1 = imm_off
    output reg  [1:0]  wb_sel,        // 00 = ALU, 01 = imm_off, 10 = DMEM
    output wire [3:0]  imm_off,
    output wire [1:0]  write_addr,
    output wire [1:0]  read_addr_1,
    output wire [1:0]  read_addr_2,
    output reg  [2:0]  alu_op,
    output wire        pc_branch,
    output wire [3:0]  branch_target,
    output wire        halted
);

    wire [3:0] opcode = instr[15:12];

    assign write_addr    = instr[11:10];
    assign read_addr_1   = instr[9:8];
    assign read_addr_2   = instr[7:6];
    assign imm_off       = instr[3:0];
    assign branch_target = instr[3:0];

    assign halted    = (opcode == 4'hF);
    assign pc_branch = (opcode == 4'hE) && alu_zero;

    always @(*) begin
        reg_write_en = 1'b0;
        mem_write_en = 1'b0;
        alu_b_sel    = 1'b0;
        wb_sel       = 2'b00;
        alu_op       = 3'b000;

        case (opcode)
            4'h0: begin // LDI: R[rd] <= imm
                reg_write_en = 1'b1;
                wb_sel       = 2'b01;
            end
            4'h1: begin // ADD
                reg_write_en = 1'b1;
                alu_op       = 3'b000;
            end
            4'h2: begin // SUB
                reg_write_en = 1'b1;
                alu_op       = 3'b001;
            end
            4'h3: begin // AND
                reg_write_en = 1'b1;
                alu_op       = 3'b010;
            end
            4'h4: begin // OR
                reg_write_en = 1'b1;
                alu_op       = 3'b011;
            end
            4'h5: begin // XOR
                reg_write_en = 1'b1;
                alu_op       = 3'b100;
            end
            4'h6: begin // SLT
                reg_write_en = 1'b1;
                alu_op       = 3'b101;
            end
            4'h8: begin // LW: R[rd] <= DMEM[(R[rs1] + off)[2:0]]
                reg_write_en = 1'b1;
                alu_b_sel    = 1'b1;
                wb_sel       = 2'b10;
                alu_op       = 3'b000; // ADD for address calculation
            end
            4'h9: begin // SW: DMEM[(R[rs1] + off)[2:0]] <= R[rs2]
                mem_write_en = 1'b1;
                alu_b_sel    = 1'b1;
                alu_op       = 3'b000; // ADD for address calculation
            end
            4'hE: begin // BEQ: if (R[rs1] == R[rs2]) PC <= tgt
                alu_op       = 3'b001; // SUB sets alu_zero
            end
            4'hF: begin // HALT
                reg_write_en = 1'b0;
            end
            default: reg_write_en = 1'b0;
        endcase
    end

endmodule
