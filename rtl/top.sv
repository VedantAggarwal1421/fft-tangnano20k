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

    //Output FIFO - Contains the outputs of a given batch
    //Output fifo signals
    logic                       of_wr_valid;
    logic                       of_wr_ready;
    logic [CFG_FRAME_WIDTH-1:0] of_wr_data;

    logic                       of_rd_valid;
    logic                       of_rd_ready;
    logic [CFG_FRAME_WIDTH-1:0] of_rd_data;

    fifo #(
        .WIDTH(CFG_FRAME_WIDTH),
        .DEPTH(CFG_BATCH_SIZE)
    ) output_fifo (
        .clk(clk),
        .rst(rst),

        .wr_valid(of_wr_valid),
        .wr_ready(of_wr_ready),
        .wr_data (of_wr_data),

        .rd_valid(of_rd_valid),
        .rd_ready(of_rd_ready),
        .rd_data (of_rd_data)
    );

    //FFT Module
    logic fft_in_valid;
    logic fft_in_ready;

    logic fft_out_valid;
    logic fft_out_ready;

    fft fft_inst (
        .clk(clk),
        .rst(rst),

        .in_valid(fft_in_valid),
        .in_ready(fft_in_ready),
        .in_real (ff_rd_data[CFG_DATA_WIDTH*CFG_N-1:0]),
        .in_img  (ff_rd_data[CFG_FRAME_WIDTH-1:CFG_DATA_WIDTH*CFG_N]),

        .out_valid(fft_out_valid),
        .out_ready(fft_out_ready),
        .out_real (of_wr_data[CFG_DATA_WIDTH*CFG_N-1:0]),
        .out_img  (of_wr_data[CFG_FRAME_WIDTH-1:CFG_DATA_WIDTH*CFG_N])
    );


    logic in_execution;

    assign fft_in_valid = in_execution && ff_rd_valid && ff_rd_ready && fft_in_ready;

    //Manage Executtion of tests
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            in_execution <= 1'b0;
            ff_rd_ready  <= 1'b0;
        end else if (ff_rd_valid) begin
            ff_rd_ready <= 1'b0;

            if (in_execution && fft_in_ready && ~fft_in_valid) begin //If in execution , and fft can accept , pop fifo
                ff_rd_ready <= 1'b1;
            end
            else if(ff_wr_ready == 1'b0 && ~in_execution) begin   //Frame fifo full , we can start tests for current batch
                in_execution <= 1'b1;
            end
        end else begin  //Frame fifo empty
            in_execution <= 1'b0;
        end
    end

    //Manage outputs
    assign fft_out_ready = of_wr_ready;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            of_wr_valid <= 1'b0;
        end else begin
            of_wr_valid <= 1'b0;
            if (fft_out_valid && fft_out_ready) begin
                of_wr_valid <= 1'b1;
            end
        end
    end


    //CFG_FRAME_WIDTH/8 No of bytes required -> No of interrupts. $clog2(No) -> bits for counter.
    logic [          CFG_FRAME_WIDTH-1:0] frame_latch;
    logic [$clog2(CFG_FRAME_WIDTH/8)-1:0] byte_count;

    logic [          CFG_FRAME_WIDTH-1:0] out_latch;
    logic                                 out_valid;

    assign ff_wr_data = frame_latch;


    logic       req;
    logic [2:0] addr;
    logic       we;
    logic [7:0] wdata;
    logic [7:0] rdata;
    logic       ready;

    logic       irq;

    logic       transferring_results;

    //Manage Communication With Uart
    assign wdata = out_latch[byte_count*8+:8];
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            frame_latch          <= '0;
            byte_count           <= '0;
            ff_wr_valid          <= 1'b0;
            req                  <= 1'b0;
            addr                 <= 3'b0;
            transferring_results <= 1'b0;
            of_rd_ready          <= 1'b0;
            we                   <= 1'b0;
            out_valid            <= 1'b0;
            out_latch            <= '0;
        end else begin

            req <= 1'b0;
            we <= 1'b0;
            ff_wr_valid <= 1'b0;
            of_rd_ready <= 1'b0;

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

            if (~of_wr_ready && ~transferring_results) begin  //Output fifo filled - Batch complete
                transferring_results <= 1'b1;
                byte_count <= '0;
                addr <= 3'b0;
            end

            if (transferring_results) begin

                if (req && ready) begin  //Update byte count only when request accepted
                    byte_count <= byte_count + 1'b1;
                    if (&byte_count == 1'b1) begin
                        of_rd_ready <= 1'b1;
                        out_valid   <= 1'b0;
                    end
                end else begin
                    if (of_rd_valid && ~out_valid) begin
                        out_latch   <= of_rd_data;
                        of_rd_ready <= 1'b1;
                        out_valid   <= 1'b1;
                    end else if (~of_rd_valid && ~out_valid) begin
                        transferring_results <= 1'b0;
                    end else begin
                        req  <= 1'b1;
                        we   <= 1'b1;
                        addr <= 3'b0;
                    end
                end

            end
        end
    end

    assign led = ~ff_wr_ready;

    uart16550 uart_inst (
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
