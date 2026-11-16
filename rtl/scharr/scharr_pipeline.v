`include "image_params.v"

// read_image -> 3x3 window -> Scharr -> image_writer (scharr_processed.mem)

module scharr_pipeline (
    input clk,
    input rst,

    output read_done,
    output [`DATA_WIDTH-1:0] processed_pixel,
    output processed_done
);

    // window3x3 (IMG_WIDTH + 2) + scharr_edge_detection (1)
    localparam LATENCY = `IMG_WIDTH + 3;

    wire [`DATA_WIDTH-1:0] read_pixel;
    wire [`DATA_WIDTH-1:0] w00, w01, w02;
    wire [`DATA_WIDTH-1:0] w10, w11, w12;
    wire [`DATA_WIDTH-1:0] w20, w21, w22;

    read_image read_image1 (
        .clk(clk),
        .rst(rst),
        .pixel(read_pixel),
        .done(read_done)
    );

    window3x3 #(.WIDTH(`DATA_WIDTH)) window1 (
        .clk(clk),
        .rst(rst),
        .pixel(read_pixel),
        .w00(w00), .w01(w01), .w02(w02),
        .w10(w10), .w11(w11), .w12(w12),
        .w20(w20), .w21(w21), .w22(w22)
    );

    scharr_edge_detection scharr1 (
        .clk(clk),
        .rst(rst),
        .w00(w00), .w01(w01), .w02(w02),
        .w10(w10), .w11(w11), .w12(w12),
        .w20(w20), .w21(w21), .w22(w22),
        .scharr_out(processed_pixel)
    );

    image_writer #(.LATENCY(LATENCY), .OUT_FILE("output/scharr/scharr_processed.mem")) writer1 (
        .clk(clk),
        .rst(rst),
        .pixel(processed_pixel),
        .done(processed_done)
    );

endmodule
