`include "image_params.v"

// Prewitt edge detection on a 3x3 window.
//
// Same as Sobel but every weight is 1, so the center row/column is not
// weighted more than the others. Slightly cheaper, slightly more sensitive
// to noise. Comparing it with Sobel shows how much that center weighting helps.
//
//        Gx                 Gy
//   [ -1  0  1 ]      [ -1 -1 -1 ]
//   [ -1  0  1 ]      [  0  0  0 ]
//   [ -1  0  1 ]      [  1  1  1 ]
//
// Window layout (see window3x3.v): w00 = top-left, w22 = bottom-right.
// Ports match sobel_edge_detection.v / scharr_edge_detection.v.
//
// Latency: 1 clock cycle.

module prewitt_edge_detection (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] prewitt_out = 0
);

    // |Gx| and |Gy| can each reach 3 * 255 = 765 -> 11-bit signed
    wire signed [10:0] p00 = {3'b0, w00}, p01 = {3'b0, w01}, p02 = {3'b0, w02};
    wire signed [10:0] p10 = {3'b0, w10},                    p12 = {3'b0, w12};
    wire signed [10:0] p20 = {3'b0, w20}, p21 = {3'b0, w21}, p22 = {3'b0, w22};

    // right column minus left column / bottom row minus top row
    wire signed [10:0] Gx = (p02 + p12 + p22) - (p00 + p10 + p20);
    wire signed [10:0] Gy = (p20 + p21 + p22) - (p00 + p01 + p02);

    wire [9:0] abs_Gx = Gx[10] ? -Gx : Gx;
    wire [9:0] abs_Gy = Gy[10] ? -Gy : Gy;

    // |G| ~= |Gx| + |Gy|, up to 1530
    wire [10:0] gradient = abs_Gx + abs_Gy;

    // Prewitt weights add up to 3 per side vs 4 for Sobel, so multiply by
    // 4/3 to put the result on the same scale as Sobel (fair comparison).
    // 4/3 = 1.333 ~ 1 + 1/4 + 1/16 = 1.3125, using only shifts and adds
    wire [11:0] scaled = gradient + (gradient >> 2) + (gradient >> 4);

    always @(posedge clk) begin
        if (rst)
            prewitt_out <= 0;
        else
            prewitt_out <= (scaled > 255) ? 8'hFF : scaled[7:0];
    end

endmodule
