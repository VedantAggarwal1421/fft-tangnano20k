//Top level module for Uart 16550

module uart16550 #(
    parameter FREQ        = 27_000_000,
    parameter MODEM_FIXED = 1,
    parameter FIFO_DEPTH  = 16
) (
    //System
    input logic clk,
    input logic rst,
    //output logic led,

    //Interface
    input  logic       req,
    input  logic       we,
    input  logic [2:0] addr,
    input  logic [7:0] wdata,
    output logic [7:0] rdata,
    output logic       ready,

    //Interrupt
    output logic irq,

    output logic dma_mode,

    //Pins
    input  logic rx_pin,
    output logic tx_pin,

    //Modem (Optional)
    input logic cts,
    input logic dsr,
    input logic ri,
    input logic dcd,

    output logic dtr,
    output logic rts
);

    logic [15:0] baud_divisor;
    logic [ 1:0] data_bits;
    logic        stop_bits;
    logic        parity_enable;
    logic        parity_even;
    logic        parity_stick;

    logic        break_enable;
    logic        loopback_enable;

    logic        fifo_enable;
    logic [ 1:0] rx_trigger;

    logic        tx_fifo_valid;
    logic [ 7:0] tx_fifo_data;
    logic        tx_fifo_ready;

    logic        rx_fifo_valid;
    logic [ 7:0] rx_fifo_data;
    logic        rx_fifo_ready;

    logic        tx_fifo_reset;
    logic        rx_fifo_reset;

    logic        tx_full;
    logic        tx_empty;
    logic        tx_holding_empty;
    logic        rx_empty;
    logic        rx_overrun;

    logic        rx_parity_error;
    logic        rx_framing_error;
    logic        rx_break;
    logic        rx_fifo_error;

    logic        rx_data_available;
    logic        rx_timeout;
    logic        lsr_read;

    //assign led = ~rx_data_available;

    uart_regs uart_regs_inst (
        //System
        .clk(clk),
        .rst(rst),
        //Register Interface
        .req(req),
        .we(we),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .ready(ready),
        //Config
        .irq(irq),
        .dma_mode(dma_mode),
        .baud_divisor(baud_divisor),
        .data_bits(data_bits),
        .stop_bits(stop_bits),
        .parity_enable(parity_enable),
        .parity_even(parity_even),
        .parity_stick(parity_stick),

        .break_enable(break_enable),
        .loopback_enable(loopback_enable),
        //Fifo config
        .fifo_enable(fifo_enable),
        .rx_trigger(rx_trigger),
        //Tx Interface
        .tx_fifo_valid(tx_fifo_valid),
        .tx_fifo_data(tx_fifo_data),
        .tx_fifo_ready(tx_fifo_ready),
        //Rx Interface
        .rx_fifo_valid(rx_fifo_valid),
        .rx_fifo_data(rx_fifo_data),
        .rx_fifo_ready(rx_fifo_ready),
        //Fifo Commands
        .tx_fifo_reset(tx_fifo_reset),
        .rx_fifo_reset(rx_fifo_reset),
        //Status
        .tx_full(tx_full),
        .tx_empty(tx_empty),
        .tx_holding_empty(tx_holding_empty),
        .rx_empty(rx_empty),
        .rx_overrun(rx_overrun),
        .rx_parity_error(rx_parity_error),
        .rx_framing_error(rx_framing_error),
        .rx_break(rx_break),
        .rx_fifo_error(rx_fifo_error),

        //Events
        .rx_data_available(rx_data_available),
        .rx_timeout(rx_timeout),
        .lsr_read(lsr_read),

        //Modem
        .cts(cts),
        .dsr(dsr),
        .ri (ri),
        .dcd(dcd),
        .dtr(dtr),
        .rts(rts)
    );

    uart_engine uart_engine_inst (
        //System
        .clk(clk),
        .rst(rst),
        // .debug_led(debug_led),
        //Config
        .baud_divisor(baud_divisor),
        .data_bits(data_bits),
        .stop_bits(stop_bits),
        .parity_enable(parity_enable),
        .parity_even(parity_even),
        .parity_stick(parity_stick),

        .break_enable(break_enable),
        .loopback_enable(loopback_enable),
        //Fifo Config
        .fifo_enable(fifo_enable),
        .rx_trigger(rx_trigger),
        //Tx Interfacce
        .tx_fifo_valid(tx_fifo_valid),
        .tx_fifo_data(tx_fifo_data),
        .tx_fifo_ready(tx_fifo_ready),
        //Rx Interface
        .rx_fifo_valid(rx_fifo_valid),
        .rx_fifo_data(rx_fifo_data),
        .rx_fifo_ready(rx_fifo_ready),
        //FIFO Commands
        .tx_fifo_reset(tx_fifo_reset),
        .rx_fifo_reset(rx_fifo_reset),
        //Status
        .tx_full(tx_full),
        .tx_empty(tx_empty),
        .tx_holding_empty(tx_holding_empty),
        .rx_empty(rx_empty),
        .rx_overrun(rx_overrun),
        .rx_parity_error(rx_parity_error),
        .rx_framing_error(rx_framing_error),
        .rx_break(rx_break),
        .rx_fifo_error(rx_fifo_error),
        //Events
        .rx_data_available(rx_data_available),
        .rx_timeout(rx_timeout),
        .lsr_read(lsr_read),
        //Pins
        .rx_pin(rx_pin),
        .tx_pin(tx_pin)
    );

endmodule
