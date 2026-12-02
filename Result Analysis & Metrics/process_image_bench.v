`include "image_params.v"

// SYNTHESIS-ONLY stand-in for process_image.v (thresholding baseline), used to
// measure utilization / timing / power on the same terms as the other
// edge-detection pipelines.
//
// process_image.v does three jobs:
//   1. the threshold itself (keep pixels >= 0xCC, clear the rest)
//   2. storing the whole image in img_mem and dumping it with $writememh
//   3. an address counter, start-up skip, done flag and debug output
// Jobs 2 and 3 are what image_writer.v does for the other detectors, and that
// was replaced by a stub for benchmarking. So, to compare like with like, this
// version keeps ONLY the threshold and ties the helper outputs off.
//
// Same module name, parameter and ports as process_image.v, so pipeline.v
// uses it without changes. Use this file ONLY for synthesis / implementation
// runs; simulate with the real process_image.v.
//
// Latency: 1 clock cycle.

module process_image #(
    parameter OUT_FILE = "output/threshold/result_processed.mem"   // unused
)(
    input clk,
    input rst,

    input [`DATA_WIDTH-1:0] read_pixel,

    // debug signals (testbench helper - tied off)
    output [`DATA_WIDTH-1:0] debug_read_pixel,

    output reg [`DATA_WIDTH-1:0] processed_pixel = 0,
    output processed_done
);

    assign debug_read_pixel = 0;
    assign processed_done   = 1'b0;

    always @(posedge clk) begin
        if (rst)
            processed_pixel <= 0;
        else if (read_pixel < 8'hCC)       // not in the white threshold
            processed_pixel <= 8'h00;
        else                               // keep the original pixel
            processed_pixel <= read_pixel;
    end

endmodule
