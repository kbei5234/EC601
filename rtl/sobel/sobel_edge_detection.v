`include "image_params.v"

module sobel_edge_detection (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] sobel_out = 0
);

    // |Gx| and |Gy| can each reach 4 * 255 = 1020, which needs 11 bits signed
    // (10-bit signed only goes up to 511). use 12 bits to have headroom.
    // append 0s in front of each of the window values so they stay positive
    wire signed [11:0] p00 = {4'b0, w00}, p01 = {4'b0, w01}, p02 = {4'b0, w02};
    wire signed [11:0] p10 = {4'b0, w10},                    p12 = {4'b0, w12};
    wire signed [11:0] p20 = {4'b0, w20}, p21 = {4'b0, w21}, p22 = {4'b0, w22};

    wire signed [11:0] Gx;
    wire signed [11:0] Gy;

    // 1. calculate horizontal gradient (Gx): one side column minus the other
    //      [ -1  0  1 ]
    //      [ -2  0  2 ]
    //      [ -1  0  1 ]
    // multiplications by 2 are written as shift left (val <<< 1).
    // NOTE: in Verilog, << / <<< has LOWER precedence than + and -, so each
    // shift must be in its own parentheses.
    assign Gx = (p02 + (p12 <<< 1) + p22) - (p00 + (p10 <<< 1) + p20);

    // 2. calculate vertical gradient (Gy): bottom row (row 2) minus top row (row 0)
    //      [ -1 -2 -1 ]
    //      [  0  0  0 ]
    //      [  1  2  1 ]
    assign Gy = (p20 + (p21 <<< 1) + p22) - (p00 + (p01 <<< 1) + p02);

    // 3. take absolute values for simplified calculation: |G| = |Gx| + |Gy|
    //    (sobel_window puts the newest column in w*0, so Gx comes out with
    //     the opposite sign -- doesn't matter after the absolute value)
    wire [10:0] abs_Gx = Gx[11] ? -Gx : Gx;
    wire [10:0] abs_Gy = Gy[11] ? -Gy : Gy;

    // 4. sum magnitudes (up to 2040 -> 11 bits)
    wire [11:0] gradient = abs_Gx + abs_Gy;

    // 5. clamp to the 0-255 range of an 8-bit pixel
    //    (8'hFF, not `DATA_WIDTH-1'hFF: that expands to 8 - 1'hFF = 8 - 1 = 7)
    always @(posedge clk) begin
        if (rst) begin
            sobel_out <= 8'd0;
        end else begin
            sobel_out <= (gradient > 12'd255) ? 8'hFF : gradient[7:0];
        end
    end

endmodule
