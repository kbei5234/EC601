// read the image from the python file

module read_image();

    // img mem has 50451 locations (number of entries in hex file)
    // each location holds 8 bits of data
    reg[7:0] img_mem [0:50450];

    initial begin
        $readmemh("image_hex.mem", img_mem);

        // Display first few pixels to verify
        $display("Pixel [0] = %h", img_mem[0]);
        $display("Pixel [1] = %h", img_mem[1]);
    end

endmodule