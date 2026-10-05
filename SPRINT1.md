**1. Mission**  
For medical imaging specialists who want reliable, fast, and low power detection tools, the fpga based edge detection pipeline is a hardware simulation that explores the capabilities of fpga customization and reconfigurability. Unlike classical imaging technologies, such as mri, it offers a cheaper and more portable way of providing medical imaging results. 

**2. Target User**  
The target user is the medical imaging specialist intending to get fast and accurate results for their patients. 

**3. User Stories**  
1. As a radiologist, I want the pipeline to accurately identify the location and shape of the tumor to within 0.9 overlap with the original, so that I can analyze the image and severity properly to communicate with the care team.
2. As the doctor, I want clear imaging results with signal to noise ratio of at least 30 dB, so that I can develop the proper treatment plan for my patients.
3. As the hospital, we want reliable and fast image processing for tumor detection, to be done within 10 ns, so that we can provide our patients with timely and accurate results.  
4. As the patient, I want each scan to accurately represent my current state, with the mean squared error less than 0.3, so that I can begin any necessary treatments and have a better prognosis.
5. As a medical imaging researcher, I want to compare the FPGA pipeline's output with a reference software implementation, so that I can verify its accuracy and evaluate its performance.

**4. Feasibility**  
[MedMNIST](https://medmnist.com/) --> [Zenodo Standardized Datasets]((https://zenodo.org/records/10519652))  

**5. Tooling**    
- Languages  
    - Python for image loading/pre processing  
    - Verilog for on-FPGA processing pipeline   
- FPGA Development Tools  
    - Xilinx Vivado — synthesis, implementation, FPGA programming, and hardware testing.
 
**6. Demo Sentence**  
At the end of the two weeks, we will show that we can load an image into memory of an FPGA.  

**7. Riskiest Assumption**  
We change direction if the image cannot be loaded onto the FPGA because there will not be enough memory resources.  

**8. Baseline Evaluation**  
The system performs the segmentation task with 95% accuracy, compared to the properties of the input image.   

**9. Related Work**  
1.[ P. Kadam and V. Patil, “FPGA-based brain tumor detection and segmentation using image processing,” in Proc. 2025 International Conference on Emerging Trends in Industry 4.0 Technologies (ICETI4T), 2025.  ]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=11132249))  
This paper implements brain tumor image processing by pre processing the image and employing boundary extraction to identify the tumor. It has yet to explore how other edge detection and segmentation methods compare.
2. [H. M. W. Thomas and S. C. Prasanna Kumar, “Detection of a brain tumor using segmentation and morphological operators from MRI scan with FPGA,” in Proc. 2015 International Conference on Applied and Theoretical Computing and Communication Technology (iCATccT), Davangere, India, 2015, pp. 728–731, doi: 10.1109/ICATCCT.2015.7456979.]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=7456979))  
This paper handles the pipeline on brain tumor images by implementing threshold segmentation, leaving room to explore the application on 3D images. 
3. [I. Bouganssa, M. Sbihi, and M. Zaim, “Implementation on a FPGA of edge detection algorithm in medical image and tumors characterization,” in Proc. 2016 5th International Conference on Multimedia Computing and Systems (ICMCS), Marrakech, Morocco, 2016, pp. 59–64, doi: 10.1109/ICMCS.2016.7905655.]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=7905655))  
This paper implements edge detection on FPGA to handle brain tumor detection, where possible extensions off the work include testing images of higher resolution and size while still maintaining real time results.   
4. [S. V. Rolei and R. P. Patil, “A review: FPGA based image segmentation for medical images,” International Journal of Advanced Research in Electrical, Electronics and Instrumentation Engineering, vol. 4, no. 4, Apr. 2015, doi: 10.15662/ijareeie.2015.0404129. ]([url](https://www.ijareeie.com/upload/2015/april/129_A%20Review.pdf)) 
This paper presents an overview of different image segmentation methods, so open work could include implementing the methods on an FPGA and applying them to medical images. 
5. [Register Transfer Level Model For CNN Tumor Detection on FPGA]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=9664940))  
This paper creates a supervised CNN model for binary classification (positive or negative) of brain images on FPGA. One possible extension is to increase the number of classes, such as no tumor, small tumor, large tumor, to help medical professionals better assess the risks.  
6. [An overview of MRI brain classification using FPGA implementation ]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=5679389))  
	This paper uses symmetry in the brain image for SVM binary classification, with drawbacks coming when there are large amounts of data or unequal data splits. Potential work could include testing the tradeoffs between data amount and computational resources to find a “sweetspot”. 
7. [A New Method for Brain Tumor Segmentation Based on Watershed and Edge Detection Algorithms in HSV Colour Model ]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=6413020))  
This paper uses the watershed technique, which creates outlines based on pixel intensity, and canny edge detection to segment a colored brain tumor image. This work is yet to be tried on a FPGA.  
8. [FPGA Implementation of Binary Morphological Processing for Image Feature Extraction ]([url](https://www.researchgate.net/profile/Racha-Ganesh/publication/283800375_FPGA_Implementation_of_Binary_Morphological_Processing_for_Image_Feature_Extraction/links/5eea2621a6fdcc73be83bf51/FPGA-Implementation-of-Binary-Morphological-Processing-for-Image-Feature-Extraction.pdf))  
This paper applies four different morphological operations (opening, closing, dilation, and erosion) to an image for binary feature extraction, but the work has not yet proven to be robust or with quantifiable results. 
9. [A Combination of Image Enhancement and U-Net Architecture for Segmentation in Identifying Brain Tumors on CT-SCAN Images]([url](https://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=10017519))  
This paper discusses two ways to improve image quality through contrast enhancement and noise reduction, giving baseline evaluation metrics for these techniques. Potential work includes incorporating these pre processing methods into the FPGA pipeline. 

**10. Potential Harm**  
1. If the pipeline determines a size that is too small, then the doctor may not plan enough treatment and dosages, which could be life threatening to the patient.  
2. If the pipeline determines a size that is too large, the doctor may provide too extreme of a treatment plan, which could also be life threatening to the patient.  
3. If the doctor cannot extract essential information from the image, then they cannot even prescribe any treatment, presenting risks to the patient, but also their reputation.

**11. Faculty List**  
Irving Bigio
Relevant Paper: Volumetric assessment of cerebral myelin in Alzheimer’s disease and Chronic Traumatic Encephalopathy using polarization-sensitive optical coherence tomography and birefringence microscopy
Question: What are some challenges of building a model to identify certain features in brain images? 

Ajay Joshi
Relevant paper: Network and Memory Architectures for Manycore/GPU Systems (funded by NSF, DARPA)  
Question: What suggestions would you have to ensure that the memory architecture is scalable?  

Relevant paper: Hardware Accelerators for Programmable Smart Machines (funded by NSF)  
Question: From your experience, what are some key tradeoffs to consider when developing a hardware accelerator for a very specific application? 




