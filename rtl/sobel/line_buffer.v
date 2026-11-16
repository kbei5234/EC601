`include "image_params.v"

// read the image from the python file

module line_buffer (
    input clk,
    input rst,
    input wire [`DATA_WIDTH-1:0] input_pixel,
    
    output wire [`DATA_WIDTH-1:0] output_pixel,
    output reg done
    );

    reg [`ADDR_WIDTH-1:0] address = 0;

    // to track if the pixel values have been written into the file yet
    reg dumped = 0;

    // array holding all the pixels in one row of the input image
    reg [`DATA_WIDTH-1:0] row_mem [0:`IMG_WIDTH - 1];

    // start the row at 0 so the first output rows aren't 'x' (unknown)
    integer i;
    initial begin
        for (i = 0; i < `IMG_WIDTH; i = i + 1)
            row_mem[i] = 0;
    end

    // read the output combinationally so change output when addr changes
    assign output_pixel = row_mem[address];

    always @(posedge clk) begin
        if (rst) begin
            address              <= 0;
            done                 <= 0;
        end
        else begin 
            row_mem[address]    <= input_pixel; // add the input to the row

            // want to implement circular in addressing to stack the rows
            if (address == `IMG_WIDTH - 1) begin
                address <= 0;
                done    <= 1; // Pulses high at the end of every row
            end 
            else begin
                address             <= address + 1;
                done                <= 0;
            end
        end 
    end

endmodule