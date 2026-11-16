`include "image_params.v"

// Canny stage 4: edge tracking by hysteresis (single-pass FPGA version).
//
//   strong edge                                   -> edge (255)
//   weak edge touching a strong edge (8 neighbours) -> edge (255)
//   anything else                                 -> background (0)
//
// Full Canny follows chains of weak pixels any distance from a strong pixel,
// which needs random access to the whole image. Streaming hardware usually
// checks only the 3x3 neighbourhood like this, which gets most of the benefit.
//
// Input: 3x3 window of 2-bit classes from canny_nms (2 strong, 1 weak, 0 none).
// Latency: 1 clock cycle.

module canny_hysteresis (
    input clk,
    input rst,
    input [1:0] w00, w01, w02,
    input [1:0] w10, w11, w12,
    input [1:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] edge_out = 0
);

    localparam STRONG = 2'd2;
    localparam WEAK   = 2'd1;

    wire strong_neighbour = (w00 == STRONG) || (w01 == STRONG) || (w02 == STRONG) ||
                            (w10 == STRONG) ||                    (w12 == STRONG) ||
                            (w20 == STRONG) || (w21 == STRONG) || (w22 == STRONG);

    wire is_edge = (w11 == STRONG) || ((w11 == WEAK) && strong_neighbour);

    always @(posedge clk) begin
        if (rst)
            edge_out <= 0;
        else
            edge_out <= is_edge ? 8'hFF : 8'h00;
    end

endmodule
