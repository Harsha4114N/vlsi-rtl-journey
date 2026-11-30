module control_unit (
    input  wire [11:0] instr,
    input  wire        alu_zero,
    output reg         write_en,
    output reg         src_sel,
    output wire [3:0]  ext_data,
    output wire [1:0]  write_addr,
    output wire [1:0]  read_addr_1,
    output wire [1:0]  read_addr_2,
    output reg  [2:0]  alu_op,
    output wire        pc_branch,
    output wire [2:0]  branch_target,
    output wire        halted
);

    wire [2:0] opcode = instr[11:9];

    // Fixed bit-field slicing (standard RISC regular instruction format)
    assign write_addr    = instr[8:7];
    assign read_addr_1   = instr[6:5];
    assign read_addr_2   = instr[4:3];
    assign ext_data      = instr[3:0];
    assign branch_target = instr[2:0];

    assign halted    = (opcode == 3'b111);
    assign pc_branch = (opcode == 3'b110) && alu_zero;

    always @(*) begin
        write_en = 1'b0;
        src_sel  = 1'b1; // Default: ALU result
        alu_op   = 3'b000;

        case (opcode)
            3'b000: begin // LDI: R[rd] <= imm
                write_en = 1'b1;
                src_sel  = 1'b0; // Select immediate ext_data
            end
            3'b001: begin // ADD
                write_en = 1'b1;
                alu_op   = 3'b000;
            end
            3'b010: begin // SUB
                write_en = 1'b1;
                alu_op   = 3'b001;
            end
            3'b011: begin // AND
                write_en = 1'b1;
                alu_op   = 3'b010;
            end
            3'b100: begin // XOR
                write_en = 1'b1;
                alu_op   = 3'b100;
            end
            3'b101: begin // SLT
                write_en = 1'b1;
                alu_op   = 3'b101;
            end
            3'b110: begin // BEQ: compute R[rs1] - R[rs2] without writing register
                write_en = 1'b0;
                alu_op   = 3'b001; // SUB sets alu_zero when R[rs1] == R[rs2]
            end
            3'b111: begin // HALT
                write_en = 1'b0;
            end
            default: write_en = 1'b0;
        endcase
    end

endmodule
