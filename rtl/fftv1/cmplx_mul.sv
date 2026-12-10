module cmplx_mul #(
    parameter WIDTH = 16
) (
    input signed [WIDTH-1:0] a_real,
    input signed [WIDTH-1:0] a_img,
    input signed [WIDTH-1:0] b_real,
    input signed [WIDTH-1:0] b_img,

    output signed [2*WIDTH:0] out_real,
    output signed [2*WIDTH:0] out_img
);

    logic signed [WIDTH*2-1:0] rr, ri, ir, ii;

    assign rr = a_real * b_real;
    assign ri = a_real * b_img;
    assign ir = a_img * b_real;
    assign ii = a_img * b_img;

    assign out_real = rr - ii;
    assign out_img = ri + ir;

endmodule
