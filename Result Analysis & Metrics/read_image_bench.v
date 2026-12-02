`include "image_params.v"

// SYNTHESIS-ONLY stand-in for read_image.v, used to measure the utilization,
// timing and power of the edge-detection pipelines.
//
// The real read_image.v loads the picture with $readmemh. To synthesis that is
// a ROM with fixed contents (all zeros if Vivado can't find the .mem file from
// its run directory), so every downstream value is a known constant and Vivado
// deletes the whole processing pipeline. This version produces a new
// pseudo-random pixel every clock from a 16-bit LFSR instead, so synthesis
// has to keep all of the processing logic.
//
// Same module name and ports as read_image.v, so every *_pipeline.v can use it
// without changes. Use this file ONLY for synthesis / implementation runs;
// simulate with the real read_image.v.

module read_image (
    input clk,
    input rst,

    output reg [`DATA_WIDTH-1:0] pixel = 0,
    output reg done = 0
    );

    // maximal-length 16-bit LFSR (taps 16, 14, 13, 11) - never gets stuck at 0
    reg [15:0] lfsr = 16'hACE1;

    always @(posedge clk) begin
        if (rst) begin
            lfsr          <= 16'hACE1;
            pixel         <= 0;
            done          <= 0;
        end
        else begin
            lfsr          <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
            pixel         <= lfsr[`DATA_WIDTH-1:0];
            done          <= 0;   // the stream never ends
        end
    end

endmodule
