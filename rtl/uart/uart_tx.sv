module uart_tx (
    input logic clk,
    input logic rst,

    input  logic       valid,
    input  logic [7:0] data,
    output logic       ready,

    output logic gen_tick,
    input  logic bit_tick,
    output logic tx_pin
);

    logic [7:0] data_latch;
    logic [2:0] bit_cnt;
    logic       tx_reg;

    typedef enum logic [1:0] {
        TX_IDLE,
        TX_START,
        TX_SEND,
        TX_STOP
    } tx_state_t;

    tx_state_t state;

    assign ready  = (state == TX_IDLE);
    assign tx_pin = tx_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state      <= TX_IDLE;
            data_latch <= 8'd0;
            bit_cnt    <= 3'd0;
            tx_reg     <= 1'b1;
            gen_tick   <= 1'b0;
        end else begin
            case (state)
                TX_IDLE: begin
                    tx_reg <= 1'b1;
                    if (valid) begin
                        data_latch <= data;
                        bit_cnt    <= 3'd0;
                        state      <= TX_START;
                        gen_tick   <= 1'b1;
                    end
                end

                TX_START: begin
                    tx_reg   <= 1'b0;
                    gen_tick <= 1'b0;
                    if (bit_tick) begin
                        state <= TX_SEND;
                    end
                end

                TX_SEND: begin
                    tx_reg <= data_latch[bit_cnt];
                    if (bit_tick) begin
                        if (bit_cnt == 3'd7) state <= TX_STOP;
                        else bit_cnt <= bit_cnt + 3'd1;
                    end
                end

                TX_STOP: begin
                    tx_reg <= 1'b1;
                    if (bit_tick) begin
                        state <= TX_IDLE;
                    end
                end
            endcase
        end
    end
endmodule
