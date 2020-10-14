# Introduction to OpenCL programming
The objectives of the current laboratory sessión are the following:
* Fundamentals of OpenCL API:
  * Environment setup
  * Host <-> Device communication
  * Simple kernel programming
  * Host-Device synchronization basics 
* Basic kernel programming
  * Histogram
  * Image rotation

# Previous steps
Before starting with the execices, we will install the CImg Library. The CImg Library is a small and open-source C++ toolkit for image processing. We can download this library from: <http://cimg.eu/files/CImg_latest.zip>. You can also find more documentation and tutorials at <http://cimg.eu/>


In order to use this library you should include the following code in your .cpp file:
```cpp
#include "CImg.h" // Path to the previous download point
using namespace cimg_library;
```

Let's start by writing the following simple code:

```cpp
#include "CImg.h"
using namespace cimg_library;
int main() {
  CImg<unsigned char> img(640,400,1,3);  // Define a 640x400 color image with 8 bits per color component.
  img.fill(0);                           // Set pixel values to 0 (color : black)
  unsigned char purple[] = { 255,0,255 };        // Define a purple color
  img.draw_text(100,100,"Hello World",purple); // Draw a purple "Hello world" at coordinates (100,100).
  img.display("My first CImg code");             // Display the image in a display window.
  return 0;
}
```


In order to compile you need the following order
```
$prompt> g++ source.cpp -o executable -I[PATH_TO_CIMG] -lm -lpthread -lX11
```

Next, we show a code that will load an image, dump some statistics about the loaded image and finally it access to a given pixel. 
```cpp
int main(){
  CImg<unsigned char> img("image.jpg");  // Load image file "image.jpg" at object img

  std::cout << "Image width: " << img.width() << "Image height: " << img.height() << "Number of slices: " << img.depth() << "Number of channels: " << img.spectrum() << std::endl;  //dump some characteristics of the loaded image

  int i = XXX;
  int j = XXX;
  std::cout << std::hex << img(i, j, 0, 0) << std::endl;  //print pixel value for channel 0 (red) 
  std::cout << std::hex << img(i, j, 0, 1) << std::endl;  //print pixel value for channel 1 (green) 
  std::cout << std::hex << img(i, j, 0, 2) << std::endl;  //print pixel value for channel 2 (blue) 
  
  img.display("My first CImg code");             // Display the image in a display window.

  return 0;

}

```
**Task**. Write a code that reads an image from a file, dumps image data into an array and prompts the value of a pixel in the screen. 

# Fundamentals of OpenCL API
## Environment Setup
In this section, we will develop a basic program to set up the basic OpenCL environment and to familiarize with the API for that purpose. To begin with, please have a look to `basic_environ.c`. In that file, you should find an "almost" complete scheme of an OpenCL program until the creation of the `command_queue`. The first task is completing the code in `basic_environ.c`, start by completing each appearance of  "/\*\*\*???\*\*\*/". Pay attention to the selection of the device to use. Next, complete this basic OpenCL program dump on screen more information about the platform and the devices.

***Question.*** How many platforms has this computing system? How many devices has each one of these platforms?

## First Kernel on the Device
Once, the steps form 1 to 4 are completed, this is the creation of a command_queue for the selected device, in this section we will proceed with the basics to create a new kernel to be launched in the devices. Let's proceed with the following steps, but take into account that some portions of the code must be completed /\*\*\*???\*\*\*/:

1. Create a new file with the kernel you would like to execute into the device. It can be call for example `kernel.cl` For example, a kernel to calculate the power of two of the elements of an input vector. Feel free to write any other simple kernel you would like to test.

```cpp
__kernel void pow_of_two(
  __global float *in,
  __global float *out,
  const unsigned int count){

  int i = get_global_id(/***???***/);

  if(i < count){
    out[i] = in[i] * in[i];
  }
}
```

2. Add code to the file `basic_environ.c` to load the source code of `kernel.cl` in an array of characters to be processed by the OpenCL runtime by the procedure clCreateProgramWithSource(). Consider the following code.

```cpp
  // Calculate size of the file
  FILE *fileHandler = fopen(/***???***/, "r");
  fseek(/***???***/, 0, SEEK_END);
  size_t fileSize = ftell(fileHandler);
  rewind(fileHandler);

  // read kernel source into buffer
  char * sourceCode = (char*) malloc(fileSize + 1);
  sourceCode[fileSize] = '\0';
  fread(sourceCode, sizeof(char), fileSize, fileHandler);
  fclose(fileHandler);

  // create program from buffer
  program = clCreateProgramWithSource(/***???***/);
  cl_error(err, "Failed to create program with source\n");
  free(sourceCode);

``` 
3. Build the source code of the program for a given device with the procedure clBuildProgram(). Added to this, It is a good idea to check correctness in the resulting log after the compilation process. 

```cpp
  // Build the executable and check errors
  err = clBuildProgram(program, 0, NULL, NULL, NULL, NULL);
  if (err != CL_SUCCESS){
    size_t len;
    char buffer[2048];

    printf("Error: Some error at building process.\n");
    clGetProgramBuildInfo(/***???***/);
    printf("%s\n", buffer);
    exit(-1);
  }
```

4. 

As you remmember this computing system, has two platforms and each platform has one device.


**Task**. Write a program that sets up the OpenCL envrionment: platform, context, device. Select one device and prompt the following information: number of compute units, preferred size of local work-item, cache size. 

**Task**. Write an OpenCL program that computes the addition of two floating-point arrays, A and B, element by element into a new array C.

# Basic kernel programming
**Task**. Write an OpenCl program that mirrors an input image.

**Task**. Write an OpenCL program that computes the histrogram of an image. It should be computed three histograms, one for each color channel ranging form 0-255.

**Task**. Write an OpenCL program that rotates an image.

**Overall Taks**. Measure or elaborate the following metrics from the differnt tasks of *Basic Kernel Programming*.
* Execution time of the overall program
* Execution time of the kernel
* Bandwidth to/from memory to/from kernel
* Throughput of the kernel
* Footprint of the program
