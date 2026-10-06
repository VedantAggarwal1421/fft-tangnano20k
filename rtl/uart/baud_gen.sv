module baud_gen (
    input logic clk,
    input logic rst,

    input logic [15:0] baud_divisor,

    input  logic tx_start,
    output logic tx_bit_tick,

    input  logic rx_start,
    output logic rx_bit_tick,
    output logic rx_half_bit_tick
);

    logic [15:0] effective_divisor;
    assign effective_divisor = (baud_divisor == 16'd0) ? 16'd1 : baud_divisor;

    logic [19:0] bit_period;
    logic [19:0] tx_cycle_cnt;
    logic [19:0] rx_cycle_cnt;

    assign bit_period = effective_divisor << 4;

    //Transmitter Bit Tick Generator
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx_cycle_cnt <= 20'd0;
            tx_bit_tick  <= 1'b0;
        end else begin
            if (tx_start) begin
                tx_cycle_cnt <= 20'd0;
                tx_bit_tick  <= 1'b0;
            end else begin
                if (tx_cycle_cnt >= bit_period - 1) begin
                    tx_cycle_cnt <= 20'd0;
                    tx_bit_tick  <= 1'b1;
                end else begin
                    tx_cycle_cnt <= tx_cycle_cnt + 20'd1;
                    tx_bit_tick  <= 1'b0;
                end
            end
        end
    end

    //Receiver Bit Tick Generator
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_cycle_cnt <= 20'd0;
            rx_half_bit_tick <= 1'b0;
            rx_bit_tick <= 1'b0;
        end else begin
            if (rx_start) begin
                rx_cycle_cnt <= 20'd0;
                rx_half_bit_tick <= 1'b0;
                rx_bit_tick <= 1'b0;
            end else begin
                if (rx_cycle_cnt >= bit_period - 1) begin
                    rx_cycle_cnt <= 20'd0;
                    rx_half_bit_tick <= 1'b0;
                    rx_bit_tick <= 1'b1;
                end else if (rx_cycle_cnt == (effective_divisor << 3) - 1) begin
                    rx_cycle_cnt <= rx_cycle_cnt + 20'd1;
                    rx_half_bit_tick <= 1'b1;
                    rx_bit_tick <= 1'b0;
                end else begin
                    rx_cycle_cnt <= rx_cycle_cnt + 20'd1;
                    rx_half_bit_tick <= 1'b0;
                    rx_bit_tick <= 1'b0;
                end
            end
        end
    end

endmodule
