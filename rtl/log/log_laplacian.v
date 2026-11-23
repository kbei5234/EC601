`include "image_params.v"

// LoG stage 2: Laplacian (second derivative) of the blurred image.
//
//   [ -1 -1 -1 ]
//   [ -1  8 -1 ]      8-neighbour version: responds the same to edges
//   [ -1 -1 -1 ]      in every direction (better for round shapes)
//
// The output is positive on the bright side of an edge and negative on the
// dark side; the edge itself is where the sign flips (the zero crossing).
// Blur (stage 1) followed by this kernel = a 5x5 Laplacian of Gaussian.
//
// Output: signed 12-bit value (-2040 .. 2040).
// Latency: 1 clock cycle.

module log_laplacian (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg signed [11:0] laplacian_out = 0
);

    // sum of the 8 neighbours: up to 8 * 255 = 2040 -> 11 bits
    wire [10:0] neighbours = w00 + w01 + w02 + w10 + w12 + w20 + w21 + w22;

    // 8 * center - neighbours (multiply by 8 = shift left by 3)
    wire signed [11:0] center8 = {1'b0, w11, 3'b000};
    wire signed [11:0] lap     = center8 - $signed({1'b0, neighbours});

    always @(posedge clk) begin
        if (rst)
            laplacian_out <= 0;
        else
            laplacian_out <= lap;
    end

endmodule
