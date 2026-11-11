module pipeline_test;
    // inputs 
    reg clk;
    reg rst;
    
    // output
    wire processed_done;
    wire [`DATA_WIDTH-1:0] processed_pixel;
    
    // debug output
    wire [`DATA_WIDTH-1:0] debug_read_pixel;

pipeline pipeline_uut(
    .clk(clk),
    .rst(rst),
    .debug_read_pixel(debug_read_pixel),
    .processed_pixel(processed_pixel),
    .processed_done(processed_done)
);

always #5 clk = ~clk;

    initial begin
        
        $dumpfile("waveform.vcd");
        $dumpvars;

        rst = 1;

        #10

        clk = 0;
        rst = 0;

        // $readmemh("image_hex.mem", img_mem);

        @(posedge processed_done); // write to file after memory has been read and processed

        #10;

        $display("Memory successfully dumped to file!");

        $finish;

    end 

endmodule