module top (
    input  logic clk,
    input  logic rst,
    output logic led,

    output logic tx_pin,
    input  logic rx_pin
);

    logic       req;
    logic [2:0] addr;
    logic       we;
    logic [7:0] wdata;
    logic [7:0] rdata;
    logic       ready;

    logic       irq;

    logic [7:0] recieved;
    logic       send;

    //Return to sender
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            req <= 1'b0;
            we <= 1'b0;
            recieved <= 8'b0;
            send <= 1'b0;

        end else begin
            req <= 1'b0;  //By default no req
            we  <= 1'b0;

            if (send) begin
                if (req && ready) begin  //Write done
                    send <= 1'b0;
                end else begin
                    req <= 1'b1;
                    we <= 1'b1;
                    addr <= 3'd0;
                    wdata <= recieved;
                end
            end else if (irq) begin  //Data available
                if (req && ready) begin
                    recieved <= rdata;
                    send <= 1'b1;
                end else begin
                    req  <= 1'b1;
                    addr <= 3'd0;
                end
            end
        end
    end

    assign led = ~irq;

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
