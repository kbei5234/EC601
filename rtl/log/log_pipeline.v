`include "image_params.v"

// Laplacian of Gaussian (LoG / Marr-Hildreth) edge detection pipeline:
//
//   read_image
//     -> window3x3 -> canny_gaussian      (blur; same module Canny uses)
//     -> window3x3 -> log_laplacian       (second derivative)
//     -> window3x3 -> log_zero_crossing   (edges = where the sign flips)
//     -> image_writer                     (output/log/log_processed.mem)
//
// Output is binary: 255 = edge, 0 = background.
// Tune THRESH (minimum jump across the zero crossing, 0-4080) to trade off
// noise vs. missing edges.

module log_pipeline #(
    parameter THRESH = 80
)(
    input clk,
    input rst,

    output read_done,
    output [`DATA_WIDTH-1:0] processed_pixel,
    output processed_done
);

    // 3 stages of window3x3 (IMG_WIDTH + 2) + 1-cycle operation each
    localparam LATENCY = 3 * (`IMG_WIDTH + 3);

    wire [`DATA_WIDTH-1:0] read_pixel;

    read_image read_image1 (
        .clk(clk),
        .rst(rst),
        .pixel(read_pixel),
        .done(read_done)
    );

    // ---------------- stage 1: Gaussian blur ----------------
    wire [`DATA_WIDTH-1:0] g00, g01, g02, g10, g11, g12, g20, g21, g22;
    wire [`DATA_WIDTH-1:0] blurred;

    window3x3 #(.WIDTH(`DATA_WIDTH)) blur_window (
        .clk(clk), .rst(rst), .pixel(read_pixel),
        .w00(g00), .w01(g01), .w02(g02),
        .w10(g10), .w11(g11), .w12(g12),
        .w20(g20), .w21(g21), .w22(g22)
    );

    canny_gaussian gaussian1 (
        .clk(clk), .rst(rst),
        .w00(g00), .w01(g01), .w02(g02),
        .w10(g10), .w11(g11), .w12(g12),
        .w20(g20), .w21(g21), .w22(g22),
        .blur_out(blurred)
    );

    // ---------------- stage 2: Laplacian ----------------
    wire [`DATA_WIDTH-1:0] l00, l01, l02, l10, l11, l12, l20, l21, l22;
    wire signed [11:0] laplacian;

    window3x3 #(.WIDTH(`DATA_WIDTH)) laplacian_window (
        .clk(clk), .rst(rst), .pixel(blurred),
        .w00(l00), .w01(l01), .w02(l02),
        .w10(l10), .w11(l11), .w12(l12),
        .w20(l20), .w21(l21), .w22(l22)
    );

    log_laplacian laplacian1 (
        .clk(clk), .rst(rst),
        .w00(l00), .w01(l01), .w02(l02),
        .w10(l10), .w11(l11), .w12(l12),
        .w20(l20), .w21(l21), .w22(l22),
        .laplacian_out(laplacian)
    );

    // ---------------- stage 3: zero crossings ----------------
    wire [11:0] z00, z01, z02, z10, z11, z12, z20, z21, z22;

    window3x3 #(.WIDTH(12)) zero_crossing_window (
        .clk(clk), .rst(rst), .pixel(laplacian),
        .w00(z00), .w01(z01), .w02(z02),
        .w10(z10), .w11(z11), .w12(z12),
        .w20(z20), .w21(z21), .w22(z22)
    );

    log_zero_crossing #(.THRESH(THRESH)) zero_crossing1 (
        .clk(clk), .rst(rst),
        .w00(z00), .w01(z01), .w02(z02),
        .w10(z10), .w11(z11), .w12(z12),
        .w20(z20), .w21(z21), .w22(z22),
        .edge_out(processed_pixel)
    );

    image_writer #(.LATENCY(LATENCY), .OUT_FILE("output/log/log_processed.mem")) writer1 (
        .clk(clk),
        .rst(rst),
        .pixel(processed_pixel),
        .done(processed_done)
    );

endmodule
