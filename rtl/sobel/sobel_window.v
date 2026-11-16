`include "image_params.v"

module sobel_window (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] pixel,

    // output 3x3 image, each pixel separate
    output reg [`DATA_WIDTH-1:0] w00, w01, w02, // row 0 (previous previous row)
    output reg [`DATA_WIDTH-1:0] w10, w11, w12, // row 1 (previous row)
    output reg [`DATA_WIDTH-1:0] w20, w21, w22 // row 2 (currrent row)
);

// output from each row, serving as input to its prev
wire [`DATA_WIDTH-1:0] row0_out;
wire [`DATA_WIDTH-1:0] row1_out;

wire line1_done;
wire line2_done;

// want a 3x3 output 
reg [`DATA_WIDTH-1:0] row0 [0:2];
reg [`DATA_WIDTH-1:0] row1 [0:2];
reg [`DATA_WIDTH-1:0] row2 [0:2];

// start every register at 0 so no 'x' (unknown) values get into the
// first output pixels (the reset below doesn't clear row0/row1/row2)
integer i;
initial begin
    for (i = 0; i < 3; i = i + 1) begin
        row0[i] = 0;
        row1[i] = 0;
        row2[i] = 0;
    end
    w00 = 0; w01 = 0; w02 = 0;
    w10 = 0; w11 = 0; w12 = 0;
    w20 = 0; w21 = 0; w22 = 0;
end

line_buffer line_buffer_row0to1 (
    .clk(clk),
    .rst(rst),
    .input_pixel(pixel),
    .output_pixel(row0_out),
    .done(line1_done)
);

line_buffer line_buffer_row1to2 (
    .clk(clk),
    .rst(rst),
    .input_pixel(row0_out),
    .output_pixel(row1_out),
    .done(line2_done)
);

always @ (posedge clk) begin
    if (rst) begin
        w00 <= 0; w01 <= 0; w02 <= 0; 
        w10 <= 0; w11 <= 0; w12 <= 0;
        w20 <= 0; w21 <= 0; w22 <= 0;
    end 
    else begin
        // shift all the pixel values over by 1
        row0[2] <= row0[1];
        row0[1] <= row0[0];
        row0[0] <= row1_out;
        
        row1[2] <= row1[1];
        row1[1] <= row1[0];
        row1[0] <= row0_out;
        
        row2[2] <= row2[1];
        row2[1] <= row2[0];
        row2[0] <= pixel;
        
        // populate the window
        w00 <= row0[0]; w01 <= row0[1]; w02 <= row0[2];
        w10 <= row1[0]; w11 <= row1[1]; w12 <= row1[2];
        w20 <= row2[0]; w21 <= row2[1]; w22 <= row2[2];

    end
end 

endmodule