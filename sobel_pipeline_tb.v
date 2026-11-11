`include "image_params.v"

module sobel_pipeline_tb;
    reg clk;
    reg rst; 

    wire read_done;
    wire [`DATA_WIDTH-1:0] processed_pixel;
    wire [`DATA_WIDTH-1:0] debug_read_pixel;
    wire processed_done;

    // instantiate uut
    sobel_pipeline sobel_pipeline_uut (
        .clk(clk),
        .rst(rst),
        .read_done(read_done),
        .processed_pixel(processed_pixel),
        .debug_read_pixel(debug_read_pixel),
        .processed_done(processed_done)
    );

    // 2. Clock Generation (100 MHz clock -> 10ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;

        #10

        clk = 0;
        rst = 0;

        @(posedge processed_done); // write to file after done processing

        #10;

        $display("Memory successfully dumped to file!");

        $finish;

    end 

endmodule