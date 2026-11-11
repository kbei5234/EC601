`include "image_params.v"

module sobel_edge_detection (
    input clk,
    input rst,
    input [`DATA_WIDTH-1:0] w00, w01, w02,
    input [`DATA_WIDTH-1:0] w10, w11, w12,
    input [`DATA_WIDTH-1:0] w20, w21, w22,
    output reg [`DATA_WIDTH-1:0] sobel_out
);

    // use signed 10-bit wires to prevent underflow/overflow during subtraction
    wire signed [9:0] Gx;
    wire signed [9:0] Gy;

    // 1. calculate horizontal gradient (Gx)
    // multiplications by 2 can be written as shift left (val << 1)
    // append 0s in front of each of the window values to extend number of bits
    assign Gx = (-$signed({2'b0, w00}) + $signed({2'b0, w02})) + 
                ((-$signed({2'b0, w10}) + $signed({2'b0, w12})) << 1) + 
                (-$signed({2'b0, w20}) + $signed({2'b0, w22}));

    // 2. calculate vertical gradient (Gy)
    assign Gy = (-$signed({2'b0, w00}) - $signed({2'b0, w01}) << 1 - $signed({2'b0, w02})) + 
                (-$signed({2'b0, w20}) - $signed({2'b0, w21}) << 1 - $signed({2'b0, w22})); 


    // 3. take absolute values for simplified calculation: |G| = |Gx| + |Gy|
    wire [9:0] abs_Gx = (Gx < 0) ? -Gx : Gx;
    wire [9:0] abs_Gy = (Gy < 0) ? -Gy : Gy;

    // 4. sum magnitudes
    wire [9:0] gradient = abs_Gx + abs_Gy;

    // 5. ensure that the values are in the range of 0-255 and scale down to 8 bits
    always @(posedge clk) begin
        if (rst) begin
            sobel_out <= `DATA_WIDTH-1'd0;
        end else begin
            sobel_out <= (gradient > 10'd255) ? `DATA_WIDTH-1'hFF : gradient[`DATA_WIDTH-1:0];
        end
    end

endmodule