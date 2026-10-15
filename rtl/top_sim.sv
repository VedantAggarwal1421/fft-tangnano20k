module top_sim;

    logic clk;
    logic rst;
    logic led;
    logic tx_pin;
    logic rx_pin;

    top dut (
        .clk(clk),
        .rst(rst),
        .led(led),
        .tx_pin(tx_pin),
        .rx_pin(rx_pin)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("obj_dir/wave.vcd");
        $dumpvars(0, top_sim);
        rst = 1;
        #17;
        rst = 0;
        #1000;
        $finish;
    end

endmodule
