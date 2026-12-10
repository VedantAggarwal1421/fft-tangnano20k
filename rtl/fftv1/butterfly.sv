import configs::*;

module butterfly (
    input logic signed [CFG_DATA_WIDTH-1:0] in_real_a,
    input logic signed [CFG_DATA_WIDTH-1:0] in_img_a,
    input logic signed [CFG_DATA_WIDTH-1:0] in_real_b,
    input logic signed [CFG_DATA_WIDTH-1:0] in_img_b,

    input logic signed [CFG_DATA_WIDTH-1:0] twiddle_real,
    input logic signed [CFG_DATA_WIDTH-1:0] twiddle_img,

    output logic signed [CFG_DATA_WIDTH-1:0] out_real_a,
    output logic signed [CFG_DATA_WIDTH-1:0] out_img_a,
    output logic signed [CFG_DATA_WIDTH-1:0] out_real_b,
    output logic signed [CFG_DATA_WIDTH-1:0] out_img_b
);

    //A+BW A-BW

    logic signed [2*CFG_DATA_WIDTH:0] mul_out_real, mul_out_img;

    cmplx_mul mul_inst (
        .a_real(in_real_b),
        .a_img(in_img_b),
        .b_real(twiddle_real),
        .b_img(twiddle_img),
        .out_real(mul_out_real),
        .out_img(mul_out_img)
    );




endmodule
