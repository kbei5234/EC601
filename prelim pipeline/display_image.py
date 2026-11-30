import cv2
import numpy as np

# image dimensions
WIDTH = 201
HEIGHT = 251

# array of bytes, total length will be WIDTH*HEIGHT
pixel_data = []

# read the .mem file 
with open("result.mem", 'r') as mem_file:
    for hex_pixel in mem_file:
        # 16 just means base 16 b/c hex
        pixel_data.append(int(hex_pixel, 16))

# turn the array into the proper dimensions
img_array = np.array(pixel_data, dtype=np.uint8).reshape((HEIGHT, WIDTH))

cv2.imwrite("result.jpg", img_array)
            
