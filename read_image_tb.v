module read_image_tb;
    
    parameter NUM_PIXELS = 50451;
    parameter ADDR_WIDTH = 16;

    reg clk;
    reg rst; 

    wire [7:0] pixel;
    wire done;

    read_image read_image_uut (
        .clk(clk),
        .rst(rst),
        .pixel(pixel),
        .done(done)
    );

    // 2. Clock Generation (100 MHz clock -> 10ns period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;

        rst = 1;

        #10

        clk = 0;
        rst = 0;

        @(posedge done); // write to file after memory has been read

        #10;

        $display("Memory successfully dumped to file!");

        $finish;

    end 

endmodule