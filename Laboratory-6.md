Objectives
design and implement a runtime engine that takes advantage of the two acceleration devices available on either of the department's machines in lab006 or lab 102.

Problem Description
Let's assume that we have a set of images in JPG format. On that set of images we will apply some transformation like the ones seen in the previous session (you can also propose some of similar complexity). This transformation will be applied to each of the images of the original set of images. 

The processing of that image stream must use the two acceleration devices available in the 006 and 102 labs: multi-core and GPU. Both devices must work concurrently in order to exploit the parallelism. 

The set of images
Space limitations in the department's user accounts (DIIS) make it impossible to store a large number of different images in each of your accounts. Similarly, it is the result of processing that flow of images. It is proposed to simulate this large set of images in the following way. We can use a very reduced set of images and replicate it in memory many times. For example, if we use the same image as in the previous session, we can replicate it in memory 5000 times. That is, if this image occupies 64KiB, we would have a stream of 5000 images to process in memory, which occupies a total of 64KiB*5000 = 320 MiB. Although the processing would have to be done for the 5000 images, we can not save in our accounts such a complete result. By saving a single resulting image, we can check the result. 

Once the application is implemented, it is requested: 
A detailed analysis of the execution times and performance of the application. Determine the bottleneck of the heterogeneous execution.

Comparison of the execution time with the non-heterogeneous alternative: only multi-core or only GPU. 

Report
Make a report detailing your approach to solving the problem on the heterogeneous platform. Pay special attention to memory management and kernels running on each device. 
An analysis of the capacity of your implementation to adapt to new execution environments, different set of input images or different transformation to be carried out.
