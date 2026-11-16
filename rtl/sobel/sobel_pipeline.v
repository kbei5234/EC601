`include "image_params.v"

module sobel_pipeline (
    input clk,
    input rst,

    output read_done,

    output [`DATA_WIDTH-1:0] processed_pixel,
    output [`DATA_WIDTH-1:0] debug_read_pixel,
    
    output processed_done    
);

wire [`DATA_WIDTH-1:0] read_pixel;
wire [`DATA_WIDTH-1:0] sobel_out;

// 3x3 image, each pixel separate
wire [`DATA_WIDTH-1:0] w00, w01, w02; // row 0 (previous previous row)
wire [`DATA_WIDTH-1:0] w10, w11, w12; // row 1 (previous row)
wire [`DATA_WIDTH-1:0] w20, w21, w22; // row 2 (currrent row)

read_image read_image1 (
    .clk(clk),
    .rst(rst),
    .pixel(read_pixel),
    .done(read_done)
);

sobel_window sobel_window1 (
    .clk(clk),
    .rst(rst),
    .pixel(read_pixel),
    .w00(w00), .w01(w01), .w02(w02),
    .w10(w10), .w11(w11), .w12(w12),
    .w20(w20), .w21(w21), .w22(w22)
);

sobel_edge_detection sobel_edge_detection1 (
    .clk(clk),
    .rst(rst),
    .w00(w00), .w01(w01), .w02(w02),
    .w10(w10), .w11(w11), .w12(w12),
    .w20(w20), .w21(w21), .w22(w22),
    .sobel_out(sobel_out)
);

// write the raw edge magnitudes (no threshold) so Sobel can be compared
// directly against scharr_pipeline and canny_pipeline.
// image_writer also undoes the pipeline delay so the output lines up with
// the input image (process_image wrote it shifted by about one row).
// sobel_window (IMG_WIDTH + 3) + sobel_edge_detection (1)
image_writer #(.LATENCY(`IMG_WIDTH + 4), .OUT_FILE("output/sobel/sobel_processed.mem")) writer1 (
    .clk(clk),
    .rst(rst),
    .pixel(sobel_out),
    .done(processed_done)
);

assign processed_pixel  = sobel_out;
assign debug_read_pixel = read_pixel;

endmodule