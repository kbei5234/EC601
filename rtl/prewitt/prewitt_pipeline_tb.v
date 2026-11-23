`include "image_params.v"

module prewitt_pipeline_tb;
    reg clk = 0;
    reg rst = 1;

    wire read_done;
    wire [`DATA_WIDTH-1:0] processed_pixel;
    wire processed_done;

    prewitt_pipeline uut (
        .clk(clk),
        .rst(rst),
        .read_done(read_done),
        .processed_pixel(processed_pixel),
        .processed_done(processed_done)
    );

    // 100 MHz clock -> 10ns period
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/prewitt_waveform.vcd");
        $dumpvars;

        // hold reset for 2 clock edges
        repeat (2) @(posedge clk);
        rst <= 0;

        @(posedge processed_done);
        #10;
        $display("Prewitt done after %0t", $time);
        $finish;
    end

endmodule
