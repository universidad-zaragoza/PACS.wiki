# Wiki page: Laboratory 5 - CUDA programming


## Objective

This laboratory is a CUDA-based introduction to GPU programming. The educational focus is: understanding how a GPU executes many threads in parallel, how memory is organized, and how to exploit block-level cooperation to accelerate computation.

## Requirements

You need:

- an NVIDIA GPU
- the CUDA toolkit installed
- `nvcc` available on the system

 If you do not have access to this requeriments you can access to Berlin workstation at the Department. In case you are logged in a user machine of any of the laboratories of the Departament you can access Berlin, opening a terminal and writting:

```bash
$machine-name> ssh user_name(NIA)@berlin.unizar.es
```

Since the machine is behind the university's firewall protection, in case you connect from Eduroam or from an external network (i.e. at your home) you will have to access in two steps. Firts, access to an external visible machine and then jump to Berlin.


```bash
$machine-name> ssh username(NIA)@hendrix.unizar.es  ; hendrix is an externally visible machine at the Department
$hendrix> ssh username(NIA)@berlin.unizar.es        ; We assume you have valid credentials on Department machines since you are enrolled to this Master
```

Check:

```bash
$berlin> nvcc --version
```

## Manual compilation

All examples are compiled directly with `nvcc`. Some examples :

```bash
cd Laboratory-5
nvcc cuda_device_info.cu -o cuda_device_info
nvcc power_of_two.cu -o power_of_two
nvcc vector_dot_product.cu -o vector_dot_product
```

Then run:

```bash
./cuda_device_info
./power_of_two
./vector_dot_product
```

# Exercise 1: device information

The file `cuda_device_info.cu` conntains a skeleton of a program designed to retrieve information about the available GPU devices in the system. You should print a summary of each device's features, including, at a minimum, the following information:

- device name
- compute capability
- total global memory
- number of multiprocessors
- warp size
- maximum threads per block
- shared memory per block

*Characterize the system's architecture*. Draw a schematic diagram of the computing system`s organization, giving particular detail to the GPU. Annotate the diagram with the key quantitative parameters of each component. Important aspects:

- Host side 
- Host-device interconnect
- GPU organization
- Execution limits
- Memory hierarchy

# Exercise 2: element-wise kernel

The file `power_of_two.cu`contains a skeleton of a program designed to calculate the power of two of every single element of a given input array (`h_input`): 

```cuda
h_output[i] = h_input[i] * h_input[i];
```

The host code shows the following basic stages that you have to complete:

- allocates device memory
- copies input data to the GPU
- launches the kernel on a grid of threads
- copies results back to host memory

Imagine that we want to execute this code with different input sizes, specifically \(n = 2^{10}, 2^{15}, 2^{20},\) and \(2^{25}\).

- Would any modifications to the code be necessary to support these different input sizes? If so, what changes would you make, and why?

# Exercise 3: reduction and dot product

Write a program (in file `vector_dot_product.cu`) that calculates the dot product of two arrays

# Exercise 4 Image processing on the GPU

In this part of the lab you read an image file, transform it with CUDA kernels and look at the result. You will implement
two classic filters, **Gaussian filtering** and **Sobel edge detection**, and measure how fast they run.

## Previous steps: images as arrays

In this part of the laboratory, in order to process images, we use [CImg](https://cimg.eu), a C++ image library that is a single header file, `CImg.h`. The instructions to download [CIMG] header are the following:

```bash
$berlin> mkdir -p ./CImg
$berlin> wget -O ./CImg/CImg.h https://raw.githubusercontent.com/GreycLab/CImg/master/CImg.h
```

The following code snipet reads and writes image files and opens windows on an X11 display. Try it.

```cpp
#define cimg_use_jpeg                 // read .jpg files with libjpeg
#include "CImg/CImg.h"
#include <cstdio>
#include <iostream>

using namespace cimg_library;

int main(int argc, char *argv[]){

  if (argc ==1 ){
      std::cout << "File name missing. For instance, provide a jpg file" zz std::endl;
      exit(-1);
  }

  CImg<unsigned char> img(argv[1]);      // W x H x 1 x 3 channels: 8 bits per colour component
                                            
  printf("width %d, height %d, depth %d, channels %d\n", img.width(), img.height(), img.depth(), img.spectrum());

  int x = XXX, y = XXX;  // Put some coordinates here!!!! x -> width - horizontal , y ->  height - vertical
  printf("pixel (%d, %d): R %d  G %d  B %d\n", x, y, img(x, y, 0, 0), img(x, y, 0, 1), img(x, y, 0, 2));

  img.display("my image");  // opens a window; close it (or press Esc) to go on
                            // Remmember you need a X11 client running on local and force ssh to exprot windows (-X flag)

}
```

To compile this you need the followind command. Notice tha at this moment no cuda code has been provided:

```
g++ source.cpp -o executable -I[PATH_TO_CIMG] -lX11 -lpthread -ljpeg
```

`img(x, y, z, c)` is pixel (x, y) of slice z (always 0 for a 2D image) and channel c (0 = red, 1 = green, 2 = blue).

**How the pixels are stored.** `img.data()` returns a pointer to all the pixels in one array. CImg stores them **planar**:
first all the red values, then all the green values, then all the blue values, each plane row by row:

```
img.data() = [ R R R ... R | G G G ... G | B B B ... B ]  
```

This is the array you copy to the GPU. Other libraries (OpenCV, SDL, stb_image) store the pixels *interleaved* (`R G B R G B ...`): if you ever use one of them, remember to convert. If you prefer an interleved version of the pixel layout, you can use get_permute_axis to transform the default layout.

```cpp
CImg<unsigned char> img("image.jpg");                       // planar: W x H x 1 x 3

// Planar -> interleaved
CImg<unsigned char> inter = img.get_permute_axes("cxyz");   // dimensions 3 x W x H x 1
unsigned char *p = inter.data(); // [ RGB RGB RGB RGB RGB RGB ... RGB ]
```

To show two images side by side in one window:

```cpp
before.get_append(after, 'x').display("before | after");  // both must have the same number of channels
```

When the mouse is over a CImg window, it shows the coordinates and the value of the pixel under the cursor.

### Seeing the windows from home: ssh with X11 forwarding

The lab server, `berlin`, has no screen. The window is drawn on **your** computer: ssh carries the X11 drawing commands to the X server of your machine.

1. You need an X server on your computer. Linux desktops already have one; on macOS install XQuartz; on Windows use WSLg, MobaXterm or VcXsrv.
2. Connect with `ssh -X user@server`. If you get authorization errors, try `ssh -Y` (mandatory for Mac). Add `-C` to compress the traffic on a slow connection.
3. On the server, `echo $DISPLAY` must print something like `localhost:10.0`. If it is empty, X11 forwarding is not active and no window can open. Quick test, execute on `berlin`: `xeyes` or `xclock`, and a window should prompt on your local desktop.
4. Inside `tmux` or `screen`, `DISPLAY` may be missing or old: run the program from the shell that ssh opened.
5. Large images travel uncompressed and the window is slow. Look at small images, measure with large ones without a window, and save results to a file (`img.save("result.png")`) to copy them with `scp`.

### Task 1

Read an image from a file, put its data in an array, copy the array to the GPU and back, and let the user choose a pixel
whose value is shown on the screen, before and after the round trip. They must be equal.

### Task 2

Write a kernel that draws a blue horizontal line, a few pixels thick, across the middle of the image, and display the result.
How many threads do you need: one per pixel of the image, or one per pixel of the line?

## The CUDA side

A 2D image maps naturally onto a 2D grid of 2D blocks: one thread per pixel. A third grid dimension can select the colour plane.

```cpp
__global__ void my_filter(const unsigned char *in, unsigned char *out, int W, int H) {
  int x = blockIdx.x * blockDim.x + threadIdx.x;
  int y = blockIdx.y * blockDim.y + threadIdx.y;
  int c = blockIdx.z;                                      // colour plane
  if (x >= W || y >= H) return;                            // the grid is rounded up
  /***???***/
}

dim3 block(16, 16);
dim3 grid(/***???***/, /***???***/, 3);
my_filter<<<grid, block>>>(d_in, d_out, W, H);
```

The steps of the host program are the usual ones: `cudaMalloc` the input and output buffers, `cudaMemcpy` the image to the
device, launch, check for errors (`cudaGetLastError`), `cudaMemcpy` the result back, display it, `cudaFree`.

**Borders.** A 3x3 filter needs the 8 neighbours of every pixel, and the pixels on the border have neighbours outside the
image. Use **clamp to edge**: a neighbour outside the image takes the value of the nearest pixel inside it,
`xx = min(max(x + dx, 0), W - 1)`, and the same for y. Then everybody gets the same results and you can compare them.

## Basic kernel programming

### Gaussian filtering

A Gaussian filter blurs the image: every pixel becomes a weighted average of its neighbourhood, with weights from the 2D
Gaussian function

$$G(x, y) = \frac{1}{2\pi\sigma^2}\, e^{-\frac{x^2 + y^2}{2\sigma^2}}$$

The larger σ, the stronger the blur. For a 3x3 neighbourhood we use the **binomial approximation** of the Gaussian, the
outer product of (1, 2, 1)/4 with itself:

```
        | 1  2  1 |           | 0.0625  0.125  0.0625 |
 1/16 * | 2  4  2 |     =     | 0.125   0.25   0.125  |
        | 1  2  1 |           | 0.0625  0.125  0.0625 |
```

**Task.** Write a kernel that applies the filter to each of the three colour planes. Use integer arithmetic:
`(sum of weight * pixel + 8) / 16`, where the weights are 1, 2, 4. Display the image before and after; the effect is easiest
to see on a noisy region of the image.

### Sobel edge detection

The Sobel operator finds edges: places where the intensity changes quickly. It works on a **grey** image. Convert the colour
image first with

```
grey = (77 * R + 150 * G + 29 * B + 128) >> 8                 (weights 0.30, 0.59, 0.11, in integers that add up to 256)
```

Then convolve the grey image with two kernels:

```
      | -1  0  1 |              |  1   2   1 |
 Gx = | -2  0  2 |         Gy = |  0   0   0 |
      | -1  0  1 |              | -1  -2  -1 |
```

`Gx` responds to horizontal changes of intensity (vertical edges) and `Gy` to vertical changes (horizontal edges). The edge
strength of a pixel is the magnitude

$$G = \sqrt{G_x^2 + G_y^2}$$

With 8-bit input, `G` can reach about 1442, so **clamp it to 255** and round to the nearest integer before storing it in an
`unsigned char`. The result is a grey image: bright where there are edges, dark elsewhere.

**Task.** Write the grey-level conversion and the Sobel operator as CUDA kernels (one or two kernels, your choice) and display
the original next to the edge image.

### Checking your results

Write the same computation on the CPU and compare the two results byte by byte. With the integer arithmetic above, the only
floating-point operation is the square root of Sobel, and `sqrtf` is correctly rounded on the GPU and on the CPU, so the
results must be **identical**. A difference means a bug: a wrong index, a wrong border, a missing synchronization. (Do not
compile with `--use_fast_math` for this check: it makes `sqrtf` approximate.)

## Measuring

For at least one of the two filters, measure:

| Metric            | How                                                                                          |
|-------------------|----------------------------------------------------------------------------------------------|
| Kernel time       | CUDA events around the launch (`cudaEventRecord`, `cudaEventElapsedTime`). Run it once to warm up, then average several runs. |
| Copy times        | Events around each `cudaMemcpy`, host to device and device to host                           |
| Total time        | Wall clock time of the whole program (`std::chrono::steady_clock`), without the time the window is open |
| Throughput        | Pixels processed per second: `W * H / kernel time`                                          |
| Bandwidth         | Bytes the kernel must move at least once (input read + output written) divided by the kernel time. Compare it with the peak of your GPU: `2 * memory clock (Hz) * bus width (bits) / 8` bytes/s; the clock comes in kHz from `cudaDeviceGetAttribute(..., cudaDevAttrMemoryClockRate / cudaDevAttrGlobalMemoryBusWidth, ...)` |
| Memory footprint  | Bytes allocated on the device (input, output and any temporary buffer)                       |

Things to explore for the report:

* **Problem size.** Use images of different sizes (you can make a large one by repeating a small one). When does the kernel time grow in proportion to the number of pixels? For which sizes do the copies cost more than the kernel?
* **Block shape.** Try `32x8`, `16x16`, `8x32`, `32x32`, `256x1`... Explain the differences: which threads of a warp read adjacent bytes in each case?
* **Shared memory.** Every input pixel is read by 9 threads. Write a second version of the 3x3 filter using shared memory.
* **Fusion.** If you wrote Sobel as two kernels, the grey image makes a round trip through global memory. Fuse the two
  kernels into one: what do you save?

## What should I submit?

* A report (about ??? pages) with the answers to the questions above. Explain the design: how the work is distributed,
  how memory is managed in the kernel and, design decitions taken.
  Include an analysis of suitability of your design dections.
* The source files and a Makefile (or the exact compile command).
* Through Moodle. Deadline: TBA

## Final notes

Please share your feedback on this laboratory with me, thanks.

