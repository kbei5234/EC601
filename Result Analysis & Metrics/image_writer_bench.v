`include "image_params.v"

// SYNTHESIS-ONLY stand-in for image_writer.v.
//
// The real image_writer.v stores the output stream in a memory that is only
// ever read by $writememh, which synthesis ignores - so Vivado removes that
// memory anyway and only a counter is left. Nothing needs to be stored here:
// each pipeline's processed_pixel output already goes to a top-level port,
// and that is what keeps the processing logic in the design.
//
// Same module name, parameters and ports as image_writer.v, so every
// *_pipeline.v can use it without changes (LATENCY and OUT_FILE are accepted
// but unused). Use this file ONLY for synthesis / implementation runs;
// simulate with the real image_writer.v.

module image_writer #(
    parameter LATENCY  = 0,
    parameter OUT_FILE = "edge_processed.mem"
)(
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] pixel,
    output done
);

    assign done = 1'b0;

endmodule
