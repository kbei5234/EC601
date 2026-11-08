`include "image_params.v"

module process_image (
    input clk,
    input rst,

    input [7:0] read_pixel,
    input read_done,

    // debug signals
    output reg [7:0] debug_read_pixel,
    
    output reg [7:0] processed_pixel,
    output reg processed_done
    
);

    // array holding all the pixels of the input image
    reg [7:0] img_mem [0:`NUM_PIXELS - 1];

    reg [`ADDR_WIDTH-1:0] address = 0;

    reg dumped = 0;

    integer i; // for the for loop

    always @(posedge clk) begin
        if (rst) begin
            address       <= 0;
            processed_done          <= 0;

            // Instantly clears the entire memory array in simulation
            // this will not be synthesizable if actually using hw
            for (i = 0; i < `NUM_PIXELS; i = i + 1) begin
                img_mem[i] <= 8'h00;
            end
        end
        else if (address < `NUM_PIXELS) begin // valid from 0 to num_pixels-1
            debug_read_pixel <= read_pixel;
            if (read_pixel != 8'hFF) begin 
                img_mem[address] <= 8'h00; // clear the pixel if not white
                processed_pixel <= 8'h00;
            end 
            else begin 
                img_mem[address] <= read_pixel; // keep the original pixel
                processed_pixel <= read_pixel;
            end 
            address       <= address + 1;
            processed_done          <= 0;
        end 
        else begin
            processed_done          <= 1;
            if (!dumped) begin
                // this writes the memory to the output .mem file
                $writememh("/project/ece601/FPGA Image Processing/result_processed.mem", img_mem);
                $display("Memory successfully dumped to file!");
                dumped <= 1;
            end
        end
    end
endmodule
