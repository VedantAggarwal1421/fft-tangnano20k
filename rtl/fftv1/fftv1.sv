import configs::*;

module fft (
    input logic clk,
    input logic rst,

    input  logic in_valid,
    output logic in_ready,

    input logic [CFG_N-1:0][CFG_DATA_WIDTH-1:0] in_real,
    input logic [CFG_N-1:0][CFG_DATA_WIDTH-1:0] in_img,

    output logic out_valid,
    input  logic out_ready,

    output logic signed [CFG_N-1:0][CFG_DATA_WIDTH-1:0] out_real,
    output logic signed [CFG_N-1:0][CFG_DATA_WIDTH-1:0] out_img
);

    logic busy;
    assign in_ready = ~busy;
    logic [CFG_N-1:0][CFG_DATA_WIDTH-1:0] in_real_latch;
    logic [CFG_N-1:0][CFG_DATA_WIDTH-1:0] out_real_latch;
    assign out_real = out_real_latch;
    assign out_img  = '0;


    always @(posedge clk or posedge rst) begin
        if (rst) begin
            busy <= 1'b0;
            in_real_latch <= '0;
            out_valid <= 1'b0;
        end else begin
            if (in_valid && in_ready) begin
                in_real_latch <= in_real;
                out_real_latch[0] <= in_real[0] + 1'b1;
                busy <= 1'b1;
                out_valid <= 1'b1;
            end
            if (busy && out_valid && out_ready) begin
                out_valid <= 1'b0;
                busy <= 1'b0;
            end
        end
    end


endmodule
