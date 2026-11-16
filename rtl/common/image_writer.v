`include "image_params.v"

// Collects the output stream of an edge-detection pipeline and dumps it to a
// .mem file (one hex pixel per line, same format as image_hex.mem) so that
// display_image.py can turn it into a .jpg.
//
// Unlike process_image.v this does NOT threshold the pixels, and it
// compensates for the pipeline delay: pixel n of the output file lines up
// with pixel n of the input image instead of being shifted by ~1 row.
//
// LATENCY = number of clock cycles between read_image's pixel output and
//           the pipeline's output (sum of all stage latencies).

module image_writer #(
    parameter LATENCY  = 0,
    parameter OUT_FILE = "edge_processed.mem"
)(
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] pixel,
    output reg done = 0
);

    reg [`DATA_WIDTH-1:0] img_mem [0:`NUM_PIXELS-1];

    // cycles since reset; output pixel index = count - LATENCY - 1
    integer count = 0;
    wire signed [31:0] index = count - LATENCY - 1;

    reg dumped = 0;

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
            done  <= 0;
        end
        else if (index < `NUM_PIXELS) begin
            if (index >= 0)
                img_mem[index] <= pixel;
            count <= count + 1;
        end
        else begin
            done <= 1;
            if (!dumped) begin
                $writememh(OUT_FILE, img_mem);
                $display("Wrote %s", OUT_FILE);
                dumped <= 1;
            end
        end
    end

endmodule
