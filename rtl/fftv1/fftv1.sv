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


endmodule
