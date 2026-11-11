import cv2

import math

# images sourced from: https://www.kaggle.com/datasets/masoudnickparvar/brain-tumor-mri-dataset?resource=download

image_path = r"C:\Users\kbei5\OneDrive\BU\EC601 Product Design\archive\Training\notumor\Tr-no_1.jpg"

# read the image in as grayscale
image = cv2.imread(image_path, 0)
height, width = image.shape
num_pixels = height * width
num_bits = num_pixels.bit_length()

# generate a verilog file to use a header for the dimensions and num pixels
with open("image_params.v", 'w') as f:
    f.write(f"`define IMG_HEIGHT {height}\n")
    f.write(f"`define IMG_WIDTH {width}\n")
    f.write(f"`define NUM_PIXELS {num_pixels}\n")
    f.write(f"`define ADDR_WIDTH {num_bits}\n")

# fpga can only read hex or binary image so have to convert the jpg file
with open("image_hex.mem", 'w') as f:
    for row in image:
        for pixel in row:
            # convert pixel into a two digit hex number, zero padding as needed
            f.write(f'{pixel:02x}\n')