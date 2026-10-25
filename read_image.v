// read the image from the python file

// num pixels is 251 * 201
module read_image #(parameter ADDR_WIDTH = 16, parameter NUM_PIXELS = 50451)(
    input clk,
    input rst,

    // img mem has 50451 locations (number of entries in hex file)
    // each location holds 8 bits of data
    
    output reg [7:0] pixel,
    output reg done
    );
    
    // array holding all the pixels of the input image
    reg [7:0] img_mem [0:NUM_PIXELS - 1];

    reg [ADDR_WIDTH-1:0] address = 0;

    // to track if the pixel values have been written into the file yet
    reg dumped = 0;
    
    initial begin
        // load the entire file into memory
        $readmemh("image_hex.mem", img_mem);
    end

    always @(posedge clk) begin
        if (rst) begin
            pixel         <= 0;
            address       <= 0;
            done          <= 0;
        end
        else if (address < NUM_PIXELS) begin // valid from 0 to num_pixels-1
            pixel         <= img_mem[address];
            address       <= address + 1;
            done          <= 0;
        end 
        else begin
            done          <= 1;
            if (!dumped) begin
                // This writes out the actual populated memory to your absolute path
                $writememh("/project/ece601/FPGA Image Processing/result.mem", img_mem);
                $display("Memory successfully dumped to file!");
                dumped <= 1;
            end
        end
    end

endmodule