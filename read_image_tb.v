module read_image_tb();
    parameter TOTAL_PIXELS = 50450;

    reg [7:0] img_mem [0:TOTAL_PIXELS]; 
    integer i;

    reg clk;
    reg [7:0] pixel;

    // 2. Clock Generation (100 MHz clock -> 10ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;

        clk = 0;
        pixel = 0;

        // have to first read in the image to fill memory
        $readmemh("image_hex.mem", img_mem);

        #10;
    
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin
            @(posedge clk);
            pixel <= img_mem[i];
        end

    end 

endmodule