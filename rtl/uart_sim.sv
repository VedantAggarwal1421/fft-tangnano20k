module uart16550 (
    input logic clk,
    input logic rst,

    input logic req,
    input logic we,
    input logic [2:0] addr,
    input logic [7:0] wdata,
    output logic [7:0] rdata,
    output logic ready,

    output logic irq,
    input  logic rx_pin,
    output logic tx_pin
);

    logic [7:0] test_dat[0:15];
    logic [3:0] count;

    initial begin
        test_dat[0] = 8'd49;
        test_dat[1] = 8'd50;
        test_dat[2] = 8'd51;
        test_dat[3] = 8'd52;
        count = 4'b0;
    end

    assign ready = req;
    assign rdata = test_dat[count];
    always @(posedge clk) begin
        if (ready) begin
            count <= (count == 4'd15) ? 4'd0 : count + 4'd1;
        end

        if (req && we) begin
            $display("UART: %h", wdata);
        end
    end

    assign irq = count < 4;
    assign tx_pin = 1'b0;

endmodule
