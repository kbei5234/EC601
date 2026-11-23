`include "image_params.v"

// LoG stage 3: find the zero crossings of the Laplacian.
//
// A pixel is an edge if:
//   - its Laplacian value is negative (dark side of the edge), and
//   - one of its 4 direct neighbours (up/down/left/right) is >= 0, and
//   - the jump between them is at least THRESH.
//
// Marking only the negative side keeps edges 1 pixel thick. THRESH throws
// away tiny sign flips caused by noise in flat areas: raise it for fewer,
// stronger edges, lower it for more detail (and more noise).
//
// Input: 3x3 window of signed 12-bit Laplacian values.
// Output: 255 = edge, 0 = background.
// Latency: 1 clock cycle.

module log_zero_crossing #(
    parameter THRESH = 80
)(
    input clk,
    input rst,
    input signed [11:0] w00, w01, w02,
    input signed [11:0] w10, w11, w12,
    input signed [11:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] edge_out = 0
);

    // 13 bits: the difference of two 12-bit values can reach 4080
    wire signed [12:0] center = w11;
    wire signed [12:0] up = w01, down = w21, left = w10, right = w12;

    wire crosses_up    = (up    >= 0) && (up    - center >= THRESH);
    wire crosses_down  = (down  >= 0) && (down  - center >= THRESH);
    wire crosses_left  = (left  >= 0) && (left  - center >= THRESH);
    wire crosses_right = (right >= 0) && (right - center >= THRESH);

    wire is_edge = (center < 0) && (crosses_up || crosses_down || crosses_left || crosses_right);

    always @(posedge clk) begin
        if (rst)
            edge_out <= 0;
        else
            edge_out <= is_edge ? 8'hFF : 8'h00;
    end

endmodule
