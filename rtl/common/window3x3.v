`include "image_params.v"

// Generic 3x3 sliding window over a raster-scan pixel stream.
//
// Same idea as sobel_window.v, but:
//   - the pixel width is a parameter (Canny needs to window 13-bit and
//     2-bit values, not just 8-bit pixels)
//   - the line buffers start at 0 so no 'x' values leak into the first rows
//   - the window has the usual image orientation:
//
//         w00 w01 w02     <- row above      (w00 = top-left)
//         w10 w11 w12     <- center row     (w11 = center pixel)
//         w20 w21 w22     <- row below      (w22 = newest pixel)
//
// Latency: the center pixel w11 shows up IMG_WIDTH + 2 clock cycles after
// that pixel was on the input. Pixels on the left/right edge of the image
// wrap around into the neighbouring row (same as sobel_window.v).

module window3x3 #(
    parameter WIDTH = `DATA_WIDTH
)(
    input clk,
    input rst,
    input [WIDTH-1:0] pixel,

    output reg [WIDTH-1:0] w00 = 0, w01 = 0, w02 = 0,
    output reg [WIDTH-1:0] w10 = 0, w11 = 0, w12 = 0,
    output reg [WIDTH-1:0] w20 = 0, w21 = 0, w22 = 0
);

    // two line buffers: each delays the stream by exactly one image row
    reg [WIDTH-1:0] line1 [0:`IMG_WIDTH-1];   // holds the previous row
    reg [WIDTH-1:0] line2 [0:`IMG_WIDTH-1];   // holds the row before that
    reg [`ADDR_WIDTH-1:0] address = 0;

    // values read out of the line buffers are exactly one / two rows old
    wire [WIDTH-1:0] one_row_ago = line1[address];
    wire [WIDTH-1:0] two_rows_ago = line2[address];

    integer i;
    initial begin
        for (i = 0; i < `IMG_WIDTH; i = i + 1) begin
            line1[i] = 0;
            line2[i] = 0;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            address <= 0;
            w00 <= 0; w01 <= 0; w02 <= 0;
            w10 <= 0; w11 <= 0; w12 <= 0;
            w20 <= 0; w21 <= 0; w22 <= 0;
        end
        else begin
            // circular addressing: overwrite the oldest value with the newest
            line1[address] <= pixel;
            line2[address] <= one_row_ago;
            address <= (address == `IMG_WIDTH - 1) ? 0 : address + 1;

            // shift every row one column to the left, new pixel enters on the right
            w00 <= w01; w01 <= w02; w02 <= two_rows_ago;
            w10 <= w11; w11 <= w12; w12 <= one_row_ago;
            w20 <= w21; w21 <= w22; w22 <= pixel;
        end
    end

endmodule
