# EC601 Product Design

<ins> Group Members:</ins> Karen Bei, Zach Nassar, Kevin Zhang  
Boston University Electrical and Computer Engineering Department  
Fall 2026  

<ins> Project:</ins> FPGA Based Image Processing Pipeline

<ins> README:</ins> This file  

<ins> Branches:</ins>  
- main: This branch
- alt-processing-algorithms: Implements Prewitt, Scharr, Canny, and LoG edge detection methods and compares with Original and Sobel
- load_image: Handles loading an image into hardware memory
- Pipeline: Creates the pipeline to read and process the image with thresholding
- Processing: Implements thresholding by checking pixel value to 0xFF
- read_and_output_img: Loads an image into memory and outputs back through a Python script
- sobel_pipeline: Creates the pipeline to read and process the image with Sobel edge detection 

<ins> Prelim Pipeline Folder Files:</ins>  
- display_img.py: Python script to display the resulting image  
- image.hex: RGB pixel values of the image converted into hex  
- image_params.v: Useful constants regarding the image to be used in the pipeline  
- load_image.py: Python script to load the brain image  
- pipeline.v: Pipeline to read and process image  
- pipeline_test.v: Testbench for the pipeline.v file  
- process_image.v: Perform thresholding by only keeping pixels that are 0XFF (white)  
- read_image.v: Read in the mem file
- read_image_tb.v: Testbench for read_image.v

<ins> Sprint 1 Folder Files:</ins>  
- AI_Review_Log.md: Details feedback from Google Gemini and ChatGPT regarding Sprint1  
- Faculty_List.md: Lists BU faculty members with works relevant to our project  
- SPRINT1.md: File with the questions for Sprint 1
- Sprint 1 Presentation.pdf: PDF of our slides to present updates from sprint 1  
- TEAM.md: Outlines the team contract, including communication methods and conflict resolution  
