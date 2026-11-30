module mealy_detector_1011 (
    input  wire clk,
    input  wire rst_n,
    input  wire din,
    output wire detected
);

    // 4 states (no dedicated S_1011 state needed)
    localparam [1:0] S_IDLE = 2'd0,
                     S_1    = 2'd1,
                     S_10   = 2'd2,
                     S_101  = 2'd3;

    reg [1:0] state, next_state;

    // 1. Sequential State Register
    always @(posedge clk) begin
        if (!rst_n)
            state <= S_IDLE;
        else
            state <= next_state;
    end

    // 2. Combinational Next-State Logic
    always @(*) begin
        next_state = S_IDLE;
        case (state)
            S_IDLE: next_state = din ? S_1   : S_IDLE;
            S_1:    next_state = din ? S_1   : S_10;
            S_10:   next_state = din ? S_101 : S_IDLE;
            S_101:  next_state = din ? S_1   : S_10;
            default: next_state = S_IDLE;
        endcase
    end

    // 3. Mealy Output Logic (depends on BOTH current state AND current input din)
    assign detected = (state == S_101) && (din == 1'b1);

endmodule
