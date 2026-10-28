module pipeline (
    input clk,
    input rst,
    output [7:0] processed_pixel,
    output [7:0] debug_read_pixel,
    output processed_done
);

wire [7:0] read_pixel;
wire read_done;

read_image read_image1 (
    .clk(clk),
    .rst(rst),
    .pixel(read_pixel),
    .done(read_done)
);

process_image process_image1 (
    .clk(clk),
    .rst(rst),
    .read_pixel(read_pixel),
    .read_done(read_done),
    .debug_read_pixel(debug_read_pixel),
    .processed_pixel(processed_pixel),
    .processed_done(processed_done)
);

endmodule