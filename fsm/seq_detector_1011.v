module seq_detector_1011 (
    input  wire clk,
    input  wire rst_n,
    input  wire din,
    output wire detected
);

    // State encoding (5 states -> requires 3 D Flip-Flops)
    localparam [2:0] S_IDLE = 3'd0,
                     S_1    = 3'd1,
                     S_10   = 3'd2,
                     S_101  = 3'd3,
                     S_1011 = 3'd4;

    reg [2:0] state, next_state;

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
            S_IDLE: next_state = din ? S_1    : S_IDLE;
            S_1:    next_state = din ? S_1    : S_10;
            S_10:   next_state = din ? S_101  : S_IDLE;
            S_101:  next_state = din ? S_1011 : S_10;
            S_1011: next_state = din ? S_1    : S_10;
            default: next_state = S_IDLE;
        endcase
    end

    // 3. Moore Output Logic (depends ONLY on current state)
    assign detected = (state == S_1011);

endmodule
