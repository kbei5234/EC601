// image_params.v - shared image constants
// TEMPORARY version: recreated because the original was never committed.
// If you have the original image_params.v, replace this file with it
// (keep the macro names below, since process_image.v depends on them).

`ifndef IMAGE_PARAMS_V
`define IMAGE_PARAMS_V

// input image is 201 wide x 251 tall = 50451 pixels
`define NUM_PIXELS 50451

// address bits needed to index NUM_PIXELS (2^16 = 65536 > 50451)
`define ADDR_WIDTH 16

`endif
