import cv2
import numpy as np

# image dimensions
WIDTH = 201
HEIGHT = 251

# array of bytes, total length will be WIDTH*HEIGHT


result_images = ["result.mem", "result_processed.mem", "sobel_processed.mem"]

# read the .mem file 
for img in result_images:
    pixel_data = []

    with open(img, 'r') as mem_file:
        for hex_pixel in mem_file:
            hex_pixel = hex_pixel.strip() # remove any newline characters

            if hex_pixel == 'xx':
                pixel_data.append(0) # set any undefined values to black

            else: 
                # 16 just means base 16 b/c hex
                pixel_data.append(int(hex_pixel, 16))

    # turn the array into the proper dimensions
    img_array = np.array(pixel_data, dtype=np.uint8).reshape((HEIGHT, WIDTH))

    cv2.imwrite(f"{img}.jpg", img_array)


            