`include "image_params.v"

// Scharr edge detection on a 3x3 window.
//
// Same structure as Sobel, but with weights 3-10-3 instead of 1-2-1, which
// makes the gradient magnitude much less dependent on the edge angle
// (better for curved boundaries like tumor outlines).
//
//        Gx                    Gy
//   [ -3   0   3 ]       [ -3 -10  -3 ]
//   [-10   0  10 ]       [  0   0   0 ]
//   [ -3   0   3 ]       [  3  10   3 ]
//
// Window layout (see window3x3.v): w00 = top-left, w22 = bottom-right.
// Ports match sobel_edge_detection.v so the two modules are interchangeable.
//
// Latency: 1 clock cycle.

module scharr_edge_detection (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] scharr_out = 0
);

    // weights add up to 16 per side, so |Gx| and |Gy| can reach 16*255 = 4080
    // -> 13-bit signed values
    wire signed [12:0] p00 = {5'b0, w00}, p01 = {5'b0, w01}, p02 = {5'b0, w02};
    wire signed [12:0] p10 = {5'b0, w10},                    p12 = {5'b0, w12};
    wire signed [12:0] p20 = {5'b0, w20}, p21 = {5'b0, w21}, p22 = {5'b0, w22};

    // multiplying by a constant: 3x = 2x + x and 10x = 8x + 2x, so the
    // synthesizer builds these from shifts and adds (no DSP multipliers)
    wire signed [12:0] Gx = 3 * (p02 - p00) + 10 * (p12 - p10) + 3 * (p22 - p20);
    wire signed [12:0] Gy = 3 * (p20 - p00) + 10 * (p21 - p01) + 3 * (p22 - p02);

    wire [12:0] abs_Gx = Gx[12] ? -Gx : Gx;
    wire [12:0] abs_Gy = Gy[12] ? -Gy : Gy;

    // |G| ~= |Gx| + |Gy|, up to 8160
    wire [13:0] gradient = abs_Gx + abs_Gy;

    // Scharr weights add up to 16 vs 4 for Sobel, so divide by 4 to put the
    // result on the same scale as Sobel, then clamp to 0-255
    wire [13:0] scaled = gradient >> 2;

    always @(posedge clk) begin
        if (rst)
            scharr_out <= 0;
        else
            scharr_out <= (scaled > 255) ? 8'hFF : scaled[7:0];
    end

endmodule
