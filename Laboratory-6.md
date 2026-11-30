# Heterogeneous Programming in CUDA and C++ threads

The objectives of the current laboratory session are the following:
* Implement a runtime engine that uses two devices at the same time: the multicore CPU and the GPU of your computer,
  or, on *berlin*, two GPUs (or its CPU and one GPU).
* Program the GPU with CUDA and the multicore CPU with standard C++ threads (`std::thread`).
* Design a concurrent application that takes advantage of all possible parallelism.
* Characterize the concurrent application by measuring the time of the communication and of the computation (kernel).

The goal is not a faster filter (you already have one from Lab 5) but a program that keeps every device busy,
distributes the work well, and lets you explain where the time goes.

## Problem description

Apply a transformation to every image of a set. Use one of the filters of Lab 5 (Gaussian, Sobel), or another
transformation of similar complexity. You need two implementations of it:

* **GPU:** your CUDA kernel from Lab 5 (any of the versions: naive, tiled, fused...).
* **CPU:** the same computation in C++, run by several threads. Your CPU reference from Lab 5 is a good start: split the
  rows of an image (or the images of the set) among `T` threads.

Both implementations must give the same result for the same image (with the integer arithmetic of Lab 5 they are
identical byte by byte), so that it does not matter which device processed an image.

There are two ways to distribute the work between the two devices. Implement at least one:

1. **Whole images.** Each image goes to one device. Which device, and how many images each one gets, is the
   scheduling problem of this lab.
2. **Split images.** Every image is divided into two horizontal bands, one per device. Note that a 3x3 filter needs one
   extra row (halo) on each side of the cut.

### Machines

* **Your own computer**, if it has a NVIDIA GPU: CPU + GPU, or two NVIDIA GPUs (like berlin does :O).
* **berlin** (`berlin.unizar.es`), if you have no suitable computer. It has two NVIDIA A10 GPUs. There you can use
  **2 GPUs**, or **1 CPU + 1 GPU**. Please, note the obvious, complexity is different.

Before measuring on berlin, look at the machine: `nvidia-smi` (GPUs and who is using them), `nproc` (CPU cores).
berlin is shared, so other students may be running at the same time. You have social networks and the possibility of
publishing usage just to let other know that you will probably collide. You can program development hours and measurement hours.
First ones, sharing the machine is welcome, in the second ones is not.

### The set of images

There is not enough disk space for thousands of image files, so you **simulate** the set in memory: read one image
(or a few) and replicate it `N` times, for example `N = 1000` copies of a 1 MiB image. Make real copies
(`N` distinct buffers), not `N` pointers to the same buffer: otherwise the CPU caches see the same data again and again
and the measurements are not realistic. Choose `N` so that the whole set fits comfortably in the RAM of the machine.

The results must be copied back from the device to host memory, as a real application would do, but save only **one**
output image to a file, to check that it is correct.

Reading and decoding the image file is done once, before the measurements start, and is not part of the timed work.

## Building blocks

### One host thread per device

Each device is driven by its own host thread. A thread that drives a GPU must select it first: the CUDA calls of a
thread go to the GPU that the thread selected with `cudaSetDevice`, and streams and memory belong to the GPU that was
current when they were created.

```cpp
// Just as an initial skeleton
#include <atomic>
#include <thread>
#include <vector>

std::atomic<int> next_image{0};                     // shared work queue: the index of the next image to process

void gpu_worker(int device, /***???***/) {
  CUDA_CHECK(cudaSetDevice(device));                // from now on, this thread's CUDA calls go to `device`
  /* allocate device buffers, create streams */
  for (int i = next_image++; i < N; i = next_image++) {
    /* copy image i to the device, launch the kernel, copy the result back */
  }
  /* free everything */
}

void cpu_worker(/***???***/) {
  for (int i = next_image++; i < N; i = next_image++) {
    /* filter image i with T threads */
  }
}

int main() {
  /* load and replicate the images */
  std::thread a(gpu_worker, 0, /***???***/);
  std::thread b(cpu_worker, /***???***/);          // or a second gpu_worker(1, ...)
  a.join();
  b.join();
}
```

```
nvcc -arch=native -std=c++17 -O2 lab6.cu -o lab6 -Xcompiler -pthread -lX11 -lpthread -ljpeg
```

`next_image++` on a `std::atomic<int>` is indivisible: two workers never get the same image. This is **dynamic**
scheduling: a faster device simply takes more images. The alternative is **static** scheduling: decide beforehand
that device A processes images `0 .. k-1` and device B images `k .. N-1`. You must compare both.

## What to measure

For every configuration, report:

| Metric | How |
|---|---|
| Total time | Wall-clock time from the start of the processing (images already in memory) to the end of the last device (`std::chrono::steady_clock`) |
| Throughput | Images per second, and MB per second |
| Work per device | Number of images (or rows) processed by each device |
| Busy time per device | Time from the start until the device finished its last image |
| Imbalance | `(t_max - t_min) / t_max`, with t_max and t_min the busy times of the two devices. 0 means perfect balance |
| Copy vs kernel time on a GPU | CUDA events around the copies and the kernels of a few images, or the Nsight Systems timeline |

Configurations to measure:

* **Non-heterogeneous baselines:** CPU only (with `T` threads), one GPU only.
* **Heterogeneous:** CPU + GPU, or two GPUs on berlin (whose baseline is one GPU).
* For each heterogeneous configuration, **static** and **dynamic** scheduling. For static scheduling, try several splits
  (for example 50/50 and the split predicted from the throughput of each device alone).

## Once the application is implemented, answer

1. What is the speedup of the heterogeneous configuration over the best single device? What is the ideal speedup,
   given the throughput of each device alone?
2. How unbalanced is the work in each configuration? Which scheduling gives the smallest imbalance, and why? This part only applies if you  test several scheduling strategies.
3. Where is the bottleneck? Between devices (which one finishes last?) and inside one device: is a GPU limited by the
   copies or by the kernel? Is the CPU limited by memory bandwidth or by computation? How do pinned memory and streams
   change the answer? (Just in the case you tested different memory types)
4. How does the result change with the size of the images, with the number of images, and with the transformation
   (a heavier one, for example several passes of the filter, changes the ratio between computation and communication)?
5. How would your design adapt to a different machine (more GPUs, a faster CPU, another image set)? What would you
   have to change, and what would adapt by itself?

## What should I submit?

* A report (about 3-4 pages) with the answers to the questions above. Explain the design: how the work is distributed,
  how memory is managed (pinned memory, buffers per stream), and which kernel and CPU code run on each device.
  Say which Lab 5 implementation you used.
  Include an analysis of the capacity of your implementation to adapt to new execution environments, different sets of
  input images or different transformations.
* The source files and a Makefile (or the exact compile command).
* Through Moodle. Deadline: TBD
## Final notes

Please share your feedback on this laboratory with me, thanks.
