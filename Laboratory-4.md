# Introduction to OpenCL programming
The objectives of the current laboratory sessión are the following:
* Fundamentals of OpenCL API:
  * Environment setup
  * Host <-> Device communication
  * Simple kernel programming
  * Host-Device synchronization basics 
* Basic kernel programming
  * Histogramm
  * Image rotation

# Previous steps
Before starting with the execices we will install the CImg Library. The CImg Library is a small and open-source C++ toolkit for image processing. We can download this library from: <http://cimg.eu/files/CImg_latest.zip>. You can also find more documentation and tutorials at <http://cimg.eu/>,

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


# Fundamentals of OpenCL API

# Basic kernel programming