`include "image_params.v"

// Canny edge detection pipeline (fully streaming, 1 pixel per clock):
//
//   read_image
//     -> window3x3 -> canny_gaussian     (blur)
//     -> window3x3 -> canny_gradient     (Sobel magnitude + direction)
//     -> window3x3 -> canny_nms          (thin edges + double threshold)
//     -> window3x3 -> canny_hysteresis   (keep weak edges next to strong ones)
//     -> image_writer                    (canny_processed.mem)
//
// Output is binary: 255 = edge, 0 = background.
// Tune LOW_THRESH / HIGH_THRESH (gradient magnitude scale, 0-2040) to trade
// off noise vs. missing edges.

module canny_pipeline #(
    parameter LOW_THRESH  = 60,
    parameter HIGH_THRESH = 150
)(
    input clk,
    input rst,

    output read_done,
    output [`DATA_WIDTH-1:0] processed_pixel,
    output processed_done
);

    // 4 stages of window3x3 (IMG_WIDTH + 2) + 1-cycle operation each
    localparam LATENCY = 4 * (`IMG_WIDTH + 3);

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

    // ---------------- stage 2: gradient ----------------
    wire [`DATA_WIDTH-1:0] s00, s01, s02, s10, s11, s12, s20, s21, s22;
    wire [12:0] gradient;   // {direction, magnitude}

    window3x3 #(.WIDTH(`DATA_WIDTH)) gradient_window (
        .clk(clk), .rst(rst), .pixel(blurred),
        .w00(s00), .w01(s01), .w02(s02),
        .w10(s10), .w11(s11), .w12(s12),
        .w20(s20), .w21(s21), .w22(s22)
    );

    canny_gradient gradient1 (
        .clk(clk), .rst(rst),
        .w00(s00), .w01(s01), .w02(s02),
        .w10(s10), .w11(s11), .w12(s12),
        .w20(s20), .w21(s21), .w22(s22),
        .grad_out(gradient)
    );

    // ---------------- stage 3: non-maximum suppression ----------------
    wire [12:0] n00, n01, n02, n10, n11, n12, n20, n21, n22;
    wire [1:0] edge_class;

    window3x3 #(.WIDTH(13)) nms_window (
        .clk(clk), .rst(rst), .pixel(gradient),
        .w00(n00), .w01(n01), .w02(n02),
        .w10(n10), .w11(n11), .w12(n12),
        .w20(n20), .w21(n21), .w22(n22)
    );

    canny_nms #(.LOW_THRESH(LOW_THRESH), .HIGH_THRESH(HIGH_THRESH)) nms1 (
        .clk(clk), .rst(rst),
        .w00(n00), .w01(n01), .w02(n02),
        .w10(n10), .w11(n11), .w12(n12),
        .w20(n20), .w21(n21), .w22(n22),
        .edge_class(edge_class)
    );

    // ---------------- stage 4: hysteresis ----------------
    wire [1:0] h00, h01, h02, h10, h11, h12, h20, h21, h22;

    window3x3 #(.WIDTH(2)) hysteresis_window (
        .clk(clk), .rst(rst), .pixel(edge_class),
        .w00(h00), .w01(h01), .w02(h02),
        .w10(h10), .w11(h11), .w12(h12),
        .w20(h20), .w21(h21), .w22(h22)
    );

    canny_hysteresis hysteresis1 (
        .clk(clk), .rst(rst),
        .w00(h00), .w01(h01), .w02(h02),
        .w10(h10), .w11(h11), .w12(h12),
        .w20(h20), .w21(h21), .w22(h22),
        .edge_out(processed_pixel)
    );

    image_writer #(.LATENCY(LATENCY), .OUT_FILE("output/canny/canny_processed.mem")) writer1 (
        .clk(clk),
        .rst(rst),
        .pixel(processed_pixel),
        .done(processed_done)
    );

endmodule
