package configs;

    // 1 Frame = Array of N samples , each sample having DATA_WIDTH bits of real and imaginary part

    localparam int CFG_N = 1;  //Sample points for FFT, Must be power of 2
    localparam int CFG_DATA_WIDTH = 8;  //Sample bit width, Must be power of 2
    localparam int CFG_FRAC_BITS = 7;   //Must be less than data width. How many bits are used for fractional point.
                                        //For frac bits = data  bits - 1 , we assume fft input is normalized -1 to 1
    localparam int CFG_BATCH_SIZE = 2;  //No of frames to calculate FFT for, Must be power of 2 , must be atleast 2

    //Derived Parameters
    localparam int CFG_FRAME_WIDTH = 2 * CFG_DATA_WIDTH * CFG_N;  //No of bits taken up by a single frame

endpackage
