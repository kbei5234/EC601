`include "image_params.v"

// Canny stage 2: Sobel gradient magnitude + gradient direction.
//
//        Gx                 Gy
//   [ -1  0  1 ]      [ -1 -2 -1 ]
//   [ -2  0  2 ]      [  0  0  0 ]
//   [ -1  0  1 ]      [  1  2  1 ]
//
// magnitude = |Gx| + |Gy|                (0 - 2040, 11 bits)
// direction = gradient angle rounded to one of 4 bins (no arctan needed):
//   0 : ~horizontal gradient (0 deg)    -> vertical edge
//   1 : ~45 deg   (Gx, Gy same sign)    -> compare top-left / bottom-right
//   2 : ~vertical gradient (90 deg)     -> horizontal edge
//   3 : ~135 deg  (Gx, Gy opposite sign)-> compare top-right / bottom-left
//
// The bin edges are at 22.5 and 67.5 degrees:
//   tan(22.5) = 0.414 ~ 13/32,  tan(67.5) = 2.414 ~ 77/32
// so instead of computing an angle we compare 32*|Gy| with 13*|Gx| and 77*|Gx|.
//
// Output is packed as {direction[1:0], magnitude[10:0]} so that a single
// window3x3 can carry both into the non-maximum suppression stage.
// Latency: 1 clock cycle.

module canny_gradient (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg [12:0] grad_out = 0      // {direction, magnitude}
);

    wire signed [11:0] p00 = {4'b0, w00}, p01 = {4'b0, w01}, p02 = {4'b0, w02};
    wire signed [11:0] p10 = {4'b0, w10},                    p12 = {4'b0, w12};
    wire signed [11:0] p20 = {4'b0, w20}, p21 = {4'b0, w21}, p22 = {4'b0, w22};

    // Gx: right column minus left column, Gy: bottom row minus top row
    wire signed [11:0] Gx = (p02 + (p12 <<< 1) + p22) - (p00 + (p10 <<< 1) + p20);
    wire signed [11:0] Gy = (p20 + (p21 <<< 1) + p22) - (p00 + (p01 <<< 1) + p02);

    wire [10:0] abs_Gx = Gx[11] ? -Gx : Gx;
    wire [10:0] abs_Gy = Gy[11] ? -Gy : Gy;

    wire [10:0] magnitude = abs_Gx + abs_Gy;

    // angle binning (17-bit products are plenty for 11-bit * 77)
    wire [17:0] gy32 = abs_Gy * 32;
    wire [17:0] gx13 = abs_Gx * 13;
    wire [17:0] gx77 = abs_Gx * 77;

    reg [1:0] direction;
    always @(*) begin
        if (gy32 <= gx13)
            direction = 2'd0;                     // horizontal gradient
        else if (gy32 >= gx77)
            direction = 2'd2;                     // vertical gradient
        else if (Gx[11] == Gy[11])
            direction = 2'd1;                     // 45 deg diagonal
        else
            direction = 2'd3;                     // 135 deg diagonal
    end

    always @(posedge clk) begin
        if (rst)
            grad_out <= 0;
        else
            grad_out <= {direction, magnitude};
    end

endmodule
