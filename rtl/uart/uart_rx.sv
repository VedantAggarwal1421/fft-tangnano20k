module uart_rx (
    input logic clk,
    input logic rst,

    output logic gen_tick,
    input  logic bit_tick,
    input  logic half_bit_tick,

    output logic valid,
    output logic [7:0] data,

    input logic rx_pin
);

    logic [7:0] data_buff;
    logic [2:0] bit_cnt;
    assign data = data_buff;

    typedef enum logic [1:0] {
        RX_IDLE,
        RX_START,
        RX_REC,
        RX_STOP
    } rx_state_t;

    rx_state_t state;

    logic start;
    logic sync0, sync1;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            start <= 1'b0;
            sync0 <= 1'b1;
            sync1 <= 1'b1;
        end else begin
            sync0 <= rx_pin;
            sync1 <= sync0;
            if (~sync0 && sync1) start <= 1'b1;
            else start <= 1'b0;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid <= 1'b0;
            gen_tick <= 1'b0;
            data_buff <= 8'b0;
            bit_cnt <= 3'b0;
            state <= RX_IDLE;
        end else begin
            case (state)
                RX_IDLE: begin
                    valid <= 1'b0;
                    if (start) begin
                        data_buff <= 8'b0;
                        bit_cnt <= 3'b0;
                        state <= RX_START;
                        gen_tick <= 1'b1;
                    end
                end
                RX_START: begin
                    gen_tick <= 1'b0;
                    if (half_bit_tick) begin
                        if (sync1 == 1'b1) state <= RX_IDLE;  //False Start
                    end else if (bit_tick) begin
                        state <= RX_REC;
                    end
                end
                RX_REC: begin
                    if (half_bit_tick) begin
                        data_buff[bit_cnt] <= sync1;  //Sample data in the middle
                    end
                    if (bit_tick) begin
                        if (bit_cnt == 3'd7) state <= RX_STOP;
                        else bit_cnt <= bit_cnt + 3'd1;
                    end
                end
                RX_STOP: begin
                    if (half_bit_tick) begin
                        if (sync1 == 1'b1) begin  //Valid Stop
                            valid <= 1'b1;
                            state <= RX_IDLE;
                        end
                    end
                end
            endcase
        end
    end


endmodule
