"""
Convert a brain MRI picture into the files the Verilog reads:
  input/image_hex.mem          one hex pixel per line (grayscale, 0-255)
  rtl/common/image_params.v    image size defines

Usage (from anywhere):
    python scripts/load_image.py                       # uses input/Tr-no_1.jpg
    python scripts/load_image.py path/to/other.jpg

Needs OpenCV to decode the JPG:  pip install opencv-python
Images sourced from:
https://www.kaggle.com/datasets/masoudnickparvar/brain-tumor-mri-dataset
"""

import sys

import cv2

from mem_utils import INPUT_MEM, PARAMS_FILE, ROOT

image_path = sys.argv[1] if len(sys.argv) > 1 else str(ROOT / "input" / "Tr-no_1.jpg")

# read the image in as grayscale
image = cv2.imread(image_path, 0)
if image is None:
    sys.exit(f"Could not read {image_path}")

height, width = image.shape
num_pixels = height * width
# address counters must be able to reach num_pixels + pipeline delay, so add a bit
num_bits = (num_pixels + 4 * width).bit_length()

# generate a verilog header with the dimensions and number of pixels
with open(PARAMS_FILE, "w") as f:
    f.write(f"`define IMG_HEIGHT {height}\n")
    f.write(f"`define IMG_WIDTH {width}\n")
    f.write(f"`define NUM_PIXELS {num_pixels}\n")
    f.write(f"`define ADDR_WIDTH {num_bits}\n")
    f.write("`define DATA_WIDTH 8\n")

# fpga can only read hex or binary image so convert the jpg file
with open(INPUT_MEM, "w") as f:
    for row in image:
        for pixel in row:
            # two digit hex number, zero padded
            f.write(f"{pixel:02x}\n")

print(f"Loaded {image_path}: {width} x {height} pixels")
print(f"Wrote {INPUT_MEM.relative_to(ROOT)} and {PARAMS_FILE.relative_to(ROOT)}")
