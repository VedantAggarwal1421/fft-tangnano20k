module uart_engine #(
    parameter FREQ       = 27_000_000,
    parameter FIFO_DEPTH = 16
) (
    // System
    input logic clk,
    input logic rst,
    //output logic [5:0] debug_led,

    // Configuration
    input logic [15:0] baud_divisor,

    input logic [1:0] data_bits,
    input logic       stop_bits,
    input logic       parity_enable,
    input logic       parity_even,
    input logic       parity_stick,

    input logic break_enable,
    input logic loopback_enable,

    input logic       fifo_enable,
    input logic [1:0] rx_trigger,

    // TX interface
    input  logic       tx_fifo_valid,
    output logic       tx_fifo_ready,
    input  logic [7:0] tx_fifo_data,

    // RX interface
    output logic       rx_fifo_valid,
    output logic [7:0] rx_fifo_data,
    input  logic       rx_fifo_ready,

    // FIFO commands
    input logic rx_fifo_reset,
    input logic tx_fifo_reset,

    // Status
    output logic tx_full,
    output logic tx_empty,
    output logic tx_holding_empty,

    output logic rx_empty,
    output logic rx_overrun,
    output logic rx_parity_error,
    output logic rx_framing_error,
    output logic rx_break,
    output logic rx_fifo_error,

    // Events
    output logic rx_data_available,
    output logic rx_timeout,
    input  logic lsr_read,

    // Serial
    input  logic rx_pin,
    output logic tx_pin
);

    //Baud Generator
    logic tx_start;
    logic tx_bit_tick;
    logic rx_start;
    logic rx_bit_tick;
    logic rx_half_bit_tick;

    baud_gen baud_gen_inst (
        .clk(clk),
        .rst(rst),
        .baud_divisor(baud_divisor),
        .tx_start(tx_start),
        .tx_bit_tick(tx_bit_tick),
        .rx_start(rx_start),
        .rx_bit_tick(rx_bit_tick),
        .rx_half_bit_tick(rx_half_bit_tick)
    );

    //Transmitter Section
    //Signals going to serial transmitter
    logic tx_valid;
    logic tx_ready;
    logic [7:0] tx_data;

    fifo tx_fifo (
        .clk(clk),
        .rst(rst || tx_fifo_reset),
        //Writes to tx_fifo come from outside
        .wr_valid(tx_fifo_valid),
        .wr_ready(tx_fifo_ready),
        .wr_data(tx_fifo_data),
        //Data being read from tx_fifo going to serial transmitter
        .rd_valid(tx_valid),
        .rd_ready(tx_ready),
        .rd_data(tx_data),
        //Status
        .empty(tx_holding_empty),
        .full(tx_full)
    );
    assign tx_empty = tx_holding_empty && tx_ready;

    uart_tx uart_tx_inst (
        .clk(clk),
        .rst(rst),
        .valid(tx_valid),
        .data(tx_data),
        .ready(tx_ready),
        .gen_tick(tx_start),
        .bit_tick(tx_bit_tick),
        .tx_pin(tx_pin)
    );

    //Reciever Section
    logic rx_valid;
    logic rx_ready;     //Not used by serial receiver , dosent care if fifo is ready to recieve or not. Panic on overflow.
    logic [7:0] rx_data;
    logic rx_full;
    logic [$clog2(FIFO_DEPTH):0] rx_count;

    fifo rx_fifo (
        .clk(clk),
        .rst(rst || rx_fifo_reset),
        //.debug_led(debug_led),
        //Writes to receiver fifo from serial receiver
        .wr_valid(rx_valid),
        .wr_ready(rx_ready),
        .wr_data(rx_data),
        //Reads to reciever fifo come from outside
        .rd_valid(rx_fifo_valid),
        .rd_ready(rx_fifo_ready),
        .rd_data(rx_fifo_data),
        //Status
        .empty(rx_empty),
        .full(rx_full),
        .count_out(rx_count)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_overrun <= 1'b0;
        end else begin
            if (lsr_read) begin
                if (!(rx_full && rx_valid)) rx_overrun <= 1'b0;
                else rx_overrun <= 1'b1;
            end else begin
                if (rx_full && rx_valid) rx_overrun <= 1'b1;
            end
        end
    end

    logic [5:0] rx_timeout_counter;
    // logic debug_once;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_timeout_counter <= 6'd0;
        end else begin
            if (rx_valid || rx_empty) begin  //Data Received Or FIFO Empty
                rx_timeout_counter <= 6'd0;
            end else if (rx_bit_tick && rx_timeout_counter < 6'd40) begin
                rx_timeout_counter <= rx_timeout_counter + 6'd1;
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_timeout <= 1'b0;
        end else begin
            if (rx_valid || rx_empty) begin
                rx_timeout <= 1'b0;
            end else if (rx_timeout_counter >= 6'd40) begin
                rx_timeout <= 1'b1;
            end
        end
    end

    // assign debug_led[5]     = ~rx_overrun;
    // assign debug_led[4]     = ~rx_timeout;

    //Temporary - Not yet implemented
    assign rx_parity_error  = 1'b0;
    assign rx_framing_error = 1'b0;
    assign rx_break         = 1'b0;
    assign rx_fifo_error    = 1'b0;

    always_comb begin
        case (rx_trigger)
            2'b00: rx_data_available = rx_count >= 5'd1;
            2'b01: rx_data_available = rx_count >= 5'd4;
            2'b10: rx_data_available = rx_count >= 5'd8;
            2'b11: rx_data_available = rx_count >= 5'd14;
        endcase
    end

    logic rx_serial;
    assign rx_serial = loopback_enable ? tx_pin : rx_pin;

    uart_rx uart_rx_inst (
        .clk(clk),
        .rst(rst),
        .gen_tick(rx_start),
        .bit_tick(rx_bit_tick),
        .half_bit_tick(rx_half_bit_tick),
        .valid(rx_valid),
        .data(rx_data),
        .rx_pin(rx_serial)
    );


endmodule
