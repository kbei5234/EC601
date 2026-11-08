module pipeline_test;
    // inputs 
    reg clk;
    reg rst;
    
    // output
    wire processed_done;
    wire [7:0] processed_pixel;
    
    // debug output
    wire [7:0] debug_read_pixel;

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

        // rst = 1;

        #10

        clk = 0;
        rst = 0;

        @(posedge processed_done); // write to file after memory has been read and processed

        #10;

        $display("Memory successfully dumped to file!");

        $finish;

    end 

endmodule