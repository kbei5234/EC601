`include "image_params.v"

// Canny stage 3: non-maximum suppression + double threshold.
//
// Non-maximum suppression thins thick gradient ridges down to 1-pixel edges:
// a pixel is kept only if its magnitude is the local maximum along its own
// gradient direction (i.e. compared with the two neighbours across the edge).
//
// The surviving pixels are then classified with two thresholds:
//   2 = strong edge  (magnitude >= HIGH_THRESH)
//   1 = weak edge    (LOW_THRESH <= magnitude < HIGH_THRESH)
//   0 = not an edge
//
// Input: 3x3 window of {direction[1:0], magnitude[10:0]} from canny_gradient.
// Latency: 1 clock cycle.

module canny_nms #(
    parameter LOW_THRESH  = 11'd60,
    parameter HIGH_THRESH = 11'd150
)(
    input clk,
    input rst,
    input [12:0] w00, w01, w02,
    input [12:0] w10, w11, w12,
    input [12:0] w20, w21, w22,
    output reg [1:0] edge_class = 0
);

    wire [1:0]  direction = w11[12:11];
    wire [10:0] center    = w11[10:0];

    // pick the two neighbours along the gradient direction
    // (a = the one earlier in raster order, b = the later one)
    reg [10:0] a, b;
    always @(*) begin
        case (direction)
            2'd0:    begin a = w10[10:0]; b = w12[10:0]; end  // left / right
            2'd1:    begin a = w00[10:0]; b = w22[10:0]; end  // top-left / bottom-right
            2'd2:    begin a = w01[10:0]; b = w21[10:0]; end  // up / down
            default: begin a = w02[10:0]; b = w20[10:0]; end  // top-right / bottom-left
        endcase
    end

    // ">=" on one side and ">" on the other so that a flat 2-pixel-wide
    // ridge keeps exactly one pixel instead of both or neither
    wire is_max = (center >= a) && (center > b);

    always @(posedge clk) begin
        if (rst)
            edge_class <= 2'd0;
        else if (is_max && center >= HIGH_THRESH)
            edge_class <= 2'd2;
        else if (is_max && center >= LOW_THRESH)
            edge_class <= 2'd1;
        else
            edge_class <= 2'd0;
    end

endmodule
