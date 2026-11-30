`timescale 1ns / 1ps

module tb_dec_enc;

    // Signals for 2:4 Decoder
    reg  [1:0] dec_in;
    reg        dec_en;
    wire [3:0] dec_out;

    // Signals for 4:2 Priority Encoder
    reg  [3:0] enc_in;
    wire [1:0] enc_out;
    wire       enc_valid;

    // Instantiate 2:4 Decoder
    decoder2to4 uut_dec (
        .in  (dec_in),
        .en  (dec_en),
        .out (dec_out)
    );

    // Instantiate 4:2 Priority Encoder
    priority_encoder4to2 uut_enc (
        .in    (enc_in),
        .out   (enc_out),
        .valid (enc_valid)
    );

    integer i, j;
    reg [3:0] expected_dec;
    reg [1:0] expected_enc;
    reg       expected_valid;

    initial begin
        $dumpfile("dec_enc.vcd");
        $dumpvars(0, tb_dec_enc);

        // Initialize encoder inputs while testing decoder
        enc_in = 4'b0000;

        // 1. Exhaustive test for 2:4 Decoder (8 combinations: en=0..1, in=00..11)
        for (i = 0; i < 8; i = i + 1) begin
            {dec_en, dec_in} = i[2:0];
            #5;

            expected_dec = dec_en ? (4'b0001 << dec_in) : 4'b0000;

            if (dec_out !== expected_dec) begin
                $display("ERROR in Decoder at %0t: en=%b in=%b | got=%b expected=%b",
                         $time, dec_en, dec_in, dec_out, expected_dec);
                $finish;
            end
        end

        // 2. Exhaustive test for 4:2 Priority Encoder (16 combinations: 0000..1111)
        for (j = 0; j < 16; j = j + 1) begin
            enc_in = j[3:0];
            #5;

            if (enc_in[3]) begin
                expected_enc   = 2'b11;
                expected_valid = 1'b1;
            end else if (enc_in[2]) begin
                expected_enc   = 2'b10;
                expected_valid = 1'b1;
            end else if (enc_in[1]) begin
                expected_enc   = 2'b01;
                expected_valid = 1'b1;
            end else if (enc_in[0]) begin
                expected_enc   = 2'b00;
                expected_valid = 1'b1;
            end else begin
                expected_enc   = 2'b00;
                expected_valid = 1'b0;
            end

            if ({enc_valid, enc_out} !== {expected_valid, expected_enc}) begin
                $display("ERROR in Encoder at %0t: in=%b | got valid=%b out=%b expected valid=%b out=%b",
                         $time, enc_in, enc_valid, enc_out, expected_valid, expected_enc);
                $finish;
            end
        end

        $display("SUCCESS: All 8 (2:4 Decoder) and 16 (4:2 Priority Encoder) combinations passed!");
        $finish;
    end

endmodule
