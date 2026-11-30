`timescale 1ns / 1ps

module tb_soc_top;

    reg        clk;
    reg        rst_n;
    wire [4:0] pc;
    wire [7:0] wb_data;
    wire       uart_tx;
    wire       uart_busy;
    wire       halted;

    soc_top uut (
        .clk       (clk),
        .rst_n     (rst_n),
        .pc        (pc),
        .wb_data   (wb_data),
        .uart_tx   (uart_tx),
        .uart_busy (uart_busy),
        .halted    (halted)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Behavioral 8N1 UART Serial Monitor (16 clocks per bit = 160 ns/bit)
    reg [7:0] rx_msg [0:15];
    integer   rx_count;
    integer   bit_i;
    reg [7:0] rx_byte;

    initial begin
        rx_count = 0;
        @(posedge rst_n);
        forever begin
            @(negedge uart_tx); // Detect Start Bit falling edge
            repeat (8) @(posedge clk); // Center of Start Bit
            if (uart_tx === 1'b0) begin
                for (bit_i = 0; bit_i < 8; bit_i = bit_i + 1) begin
                    repeat (16) @(posedge clk);
                    rx_byte[bit_i] = uart_tx;
                end
                repeat (16) @(posedge clk); // Center of Stop Bit
                if (uart_tx === 1'b1) begin
                    rx_msg[rx_count] = rx_byte;
                    $display("[UART RX @ %0t ns] Byte %0d: 0x%02h ('%c')",
                             $time, rx_count, rx_byte, (rx_byte >= 8'h20) ? rx_byte : 8'h2E);
                    rx_count = rx_count + 1;
                end
            end
        end
    end

    integer cycles;

    initial begin
        $dumpfile("soc_uart.vcd");
        $dumpvars(0, tb_soc_top);

        rst_n = 1'b0;
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        cycles = 0;
        while ((rx_count < 4 || !halted) && cycles < 2000) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (!halted) begin
            $display("ERROR: SoC failed to reach HALT within 2000 cycles");
            $finish;
        end

        if (rx_count !== 4 ||
            rx_msg[0] !== "O" ||
            rx_msg[1] !== "K" ||
            rx_msg[2] !== "!" ||
            rx_msg[3] !== 8'h0A) begin
            $display("ERROR: Expected UART message 'OK!\\n' (4 bytes), got %0d bytes", rx_count);
            $finish;
        end

        $display("SUCCESS: 8-Bit UART RISC SoC transmitted \"OK!\\n\" over physical UART and halted in %0d cycles!", cycles);
        $finish;
    end

endmodule
