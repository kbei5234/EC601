`include "image_params.v"

module process_image #(
    // file the processed image is dumped to (relative to the project root)
    parameter OUT_FILE = "output/threshold/result_processed.mem"
)(
    input clk,
    input rst,

    input [`DATA_WIDTH-1:0] read_pixel,

    // debug signals
    output reg [`DATA_WIDTH-1:0] debug_read_pixel,
    
    output reg [`DATA_WIDTH-1:0] processed_pixel,
    output reg processed_done
    
);

    // array holding all the pixels of the input image
    reg [7:0] img_mem [0:`NUM_PIXELS - 1];

    reg [`ADDR_WIDTH-1:0] address = 0;

    reg dumped = 0;

    // read_image's pixel output is registered, so the first pixel only
    // arrives one clock after reset. skip that first cycle so pixel 0 is
    // stored at address 0 (otherwise the whole image is shifted by 1).
    reg started = 0;

    integer i; // for the for loop

    always @(posedge clk) begin
        if (rst) begin
            address <= 0;
            started <= 0;
            processed_done  <= 0;
            debug_read_pixel <= 0;        
            // Instantly clears the entire memory array in simulation
            // this will not be synthesizable if actually using hw
            for (i = 0; i < `NUM_PIXELS; i = i + 1) begin
                img_mem[i] <= 8'h00;
            end
        end
        else if (!started) begin
            started <= 1;
        end
        else if (address < `NUM_PIXELS) begin // valid from 0 to num_pixels-1
            debug_read_pixel <= read_pixel;
            // NOTE: write 8'hCC, not `DATA_WIDTH-1'hCC (that expands to 8 - 1'hCC = 8 - 0 = 8)
            if (read_pixel < 8'hCC) begin 
                // clear the pixel if not in white threshold
                img_mem[address] <= 8'h00; 
                processed_pixel <= 8'h00;
                debug_read_pixel <= 8'h00;
            end 
            else begin 
                img_mem[address] <= read_pixel; // keep the original pixel
                processed_pixel <= read_pixel;
                debug_read_pixel <= read_pixel;
            end 
            address       <= address + 1;
            processed_done          <= 0;
        end 
        else begin
            processed_done          <= 1;
            if (!dumped) begin
                // this writes the memory to the output .mem file
                $writememh(OUT_FILE, img_mem);
                $display("Memory successfully dumped to file!");
                dumped <= 1;
            end
        end
    end
endmodule
