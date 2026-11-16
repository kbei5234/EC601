`include "image_params.v"

// Canny stage 1: 3x3 Gaussian blur to suppress noise before taking gradients.
//
//            [ 1 2 1 ]
//   1/16  *  [ 2 4 2 ]
//            [ 1 2 1 ]
//
// All weights are powers of two, so this is only shifts and adds.
// Latency: 1 clock cycle.

module canny_gaussian (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] blur_out = 0
);

    // max sum = 16 * 255 = 4080 -> 12 bits
    wire [11:0] sum = w00 + (w01 << 1) + w02
                    + (w10 << 1) + (w11 << 2) + (w12 << 1)
                    + w20 + (w21 << 1) + w22;

    always @(posedge clk) begin
        if (rst)
            blur_out <= 0;
        else
            blur_out <= sum[11:4];   // divide by 16
    end

endmodule
