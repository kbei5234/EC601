The first thing the AI both agreed on was that the assumption that the image processing algorithm was sufficient for the medical/clinical decision making task. They also agreed that the processing finishing in 10ns was unrealistic (but that was just a temporary metric, so we can change it upon further research and testing).  

They differ in their suggestions to revising the 2 week sprint plan. ChatGPT is focused on developing a preliminary pass of the entire pipeline, while Google Gemini is concerned more with the latency. However, the underlying idea is that there has to be some architecture implemented in the next two weeks. Thus, a revised two week plan could include loading the image, creating an edge detection pipeline, and comparing it to a Python reference model.  

Another key item to change is in the metrics, such as using peak SNR and comparing the distance in the segmented image to a ground truth model. I think it will also be helpful to rename the project to remove any confusions with underlying assumptions.  

Chat Links:  
[Google Gemini](https://gemini.google.com/share/d/1AZp0hHZ1d9UIj36qKXmA40ON6M8dCIJC?usp=sharing)  
[BU's ChatGPT](https://terriergpt.bu.edu/share/S5k93jJ5yBYIB2C5dW60E)  


