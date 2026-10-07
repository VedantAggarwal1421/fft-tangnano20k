import configs::*;

module top (
    input  logic clk,
    input  logic rst,
    output logic led,

    output logic tx_pin,
    input  logic rx_pin
);

    // Main Test FIFO , contains all the test vectors
    // Frame fifo signals
    logic                       ff_wr_valid;
    logic                       ff_wr_ready;
    logic [CFG_FRAME_WIDTH-1:0] ff_wr_data;

    logic                       ff_rd_valid;
    logic                       ff_rd_ready;
    logic [CFG_FRAME_WIDTH-1:0] ff_rd_data;


    fifo #(
        .WIDTH(CFG_FRAME_WIDTH),
        .DEPTH(CFG_BATCH_SIZE)
    ) frame_fifo (
        .clk(clk),
        .rst(rst),

        .wr_valid(ff_wr_valid),
        .wr_ready(ff_wr_ready),
        .wr_data (ff_wr_data),

        .rd_valid(ff_rd_valid),
        .rd_ready(ff_rd_ready),
        .rd_data (ff_rd_data)
    );


    logic                                 req;
    logic [                          2:0] addr;
    logic                                 we;
    logic [                          7:0] wdata;
    logic [                          7:0] rdata;
    logic                                 ready;

    logic                                 irq;

    //CFG_FRAME_WIDTH/8 No of bytes required -> No of interrupts. $clog2(No) -> bits for counter.
    logic [          CFG_FRAME_WIDTH-1:0] frame_latch;
    logic [$clog2(CFG_FRAME_WIDTH/8)-1:0] byte_count;

    assign ff_wr_data = frame_latch;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            frame_latch <= '0;
            byte_count <= '0;
            ff_wr_valid <= 1'b0;
            req <= 1'b0;
            addr <= 3'b0;
        end else begin

            req <= 1'b0;
            ff_wr_valid <= 1'b0;

            if (irq) begin  //Data Available

                if (req && ready) begin
                    frame_latch[byte_count*8+:8] <= rdata - "0";
                    byte_count <= byte_count + 1'b1;
                    if (&byte_count == 1'b1) begin
                        //Store frame latch to fifo
                        ff_wr_valid <= 1'b1;
                    end
                end else begin
                    req  <= 1'b1;
                    addr <= 3'b0;
                end

            end
        end
    end


    assign led = ~ff_wr_ready;

    uart16550(
        .clk(clk),
        .rst(rst),
        //.led(led),

        .req(req),
        .we(we),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .ready(ready),

        .irq(irq),
        .rx_pin(rx_pin),
        .tx_pin(tx_pin)
    );
endmodule
