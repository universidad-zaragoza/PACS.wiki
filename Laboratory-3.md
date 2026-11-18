# Introduction to Parallel Programming

## Summary

This lab will cover several basic aspects of parallel programming that we are
studying in the class. For the sake of completeness, in the first part of the
lab, you will code a sequential program without threads, and, after that, the
lab asks you to implement a parallel version of the same program.  Also, you
will learn a bit about numeric precision.

Completing this assignment requires to submit both the sequential and the
parallel version of a &pi; approximation algorithm with the responses to the
specific questions of this document in an up to 2-page report, which should be submitted through moodle.
The source codes of your programs have to compile with the provide CMake infrastructure and should be submitted as well in another moodle assignment. The deadline for the submission is **November, 6<sup>th</sup> 2026, end of day**. Please remember to
concisely answer the questions in your final report, and describe the use of IA during the assignment if any.

Fixes, comments, suggestions... to improve this lab are welcome. Please send them to @dariosg.

## Preliminaries

As previous labs, the code is available in the [class
repo](https://github.com/universidad-zaragoza/PACS/tree/master/Laboratory-3). Please ensure
that you have downloaded the latest version of the code, and remember that to
avoid issues compiling the program, the repository uses `cmake` as build
system. Direct compilation without `cmake` is neither recommended not supported.

The main [README.md](https://github.com/universidad-zaragoza/PACS/blob/master/README.md)
file of the repo provides extra information on `cmake` and how to build and run
the applications on Linux, mac OS, and Windows. _Please note that Windows
platform is not officially supported_.

## Sequential &pi; computation

The &pi; number represents the ratio of a circle's circumference to its
diameter, and its value was already approximated before the Common Era. The
ancient Greek Archimedes already devised a [&pi; approximation
algorithm](https://en.wikipedia.org/wiki/Approximations_of_%CF%80). In this
lab, we are going to implement another approximation based on Taylor series.

With a Taylor series, &pi; can be approximated as

![Pi Taylor Approximation](figures/pi_taylor.png "Pi Taylor Approximation")

### Code 1: sequential

Inside the Laboratory-3 directory of the [PACS
repo](https://github.com/universidad-zaragoza/pacs/), there is a file called
`pi_taylor_sequential.cc`. Open the file and complete the body of the pi_taylor
function with the aforementioned formula for a given number of steps. Instead
of computing from 0 to infinite steps, your function will compute "steps"
elements of the series.

The `pi_taylor_sequential.cc` program skeleton already reads the number of
steps and calls the `pi_taylor` function that you need to complete. Also note
that the floating point type can be selected with the `my_float` defined type
at the beginning of the program. The current `long double` float type increases
numeric precision. Also, the program uses
[std::setprecision](https://en.cppreference.com/w/cpp/io/manip/setprecision) to
print as many decimal digits as possible.

Tip: to compile only one of the binary target, you can type `make` followed by the target; e.g.,

```bash
# assuming the current directory is build-debug/Laboratory-3
make # compile all the binaries
make pi_taylor_sequential # compile only one binary, also works for pi_taylor_parallel_threads or pi_taylor_parallel_async_kahan
```

### Question 1

What is the goal of the `std::stoll` function?

### Question 2

For the sequential code, can you write an implementation without using exponentiation and multiplication operations inside the steps loop?

### Question 3

Once you have completed the function, please analyze and re-use, or make your own, the time measurement code
from any of the code snippets that uses `std::chrono`. Then, run the program for
16, 128, 1024, 1048576, 8388608, 67108864, 536870912, and 4294967295 steps. Does the execution time
scales linearly with the number of steps?

### Question 4

Please measure with `perf` the number of cycles, instructions and context-switches for the application with 4294967295 steps. What is the CPI of the program?

## Parallel PI

### Code 2: Parallel threaded version

Now, we are going to implement a parallel version of the same &pi;
approximation algorithm. The new `pi_taylor_parallel_threads` program will have two
arguments, the number of steps and the number of threads, and the first value
has to be larger than the second.

The
[Laboratory-3](https://github.com/universidad-zaragoza/PACS/tree/master/Laboratory-3)
directory includes a
[pi_taylor_parallel_threads.cc](https://github.com/universidad-zaragoza/PACS/blob/master/Laboratory-3/pi_taylor_parallel_threads.cc)
skeleton that can help you with the task.  Please note that the implementation can follow a fork-join schema where
each thread receives a unique chunk of work in a similar way that the
[saxpy-scaling](https://github.com/universidad-zaragoza/PACS/blob/master/code_examples/saxpy_scaling.cc)
does. Also, you are free to change the arguments of the `pi_taylor_chunk`
function at your own convenience.

The main required goals of this lab are 3: 1) the completion of the `pi_taylor_chunk` function
that computes the coefficients for certain steps, 2) the thread creation and
management, 3) and the final add reduction to get the &pi; value.

Your implementation cannot use any mechanism, such as `std::mutex`, to protect
concurrent access to not thread-safe methods and shared variables. For example,
if you want to concurrently fill a vector from multiple threads, do not use
the `push_back` method. Instead, create an empty vector before spawning
the threads, and ensure that each threads writes to a different position. Note that
the solution should minimize the number of used threads while maximizing scalability.  

### Question 5

Run `pi_taylor_parallel_threads` for 4294967295 steps and 1, 2, 4, 8, and 16 threads,
and perform an scalability analysis, including a plot and some measurement of 
the variability of the program, such as the
[coefficient of variation](https://en.wikipedia.org/wiki/Coefficient_of_variation).

`pilgor.cps.unizar.es` or `berlin.unizar.es` can be your testing machine to avoid thread over-suscription,
a situation that occurs when the number of threads is larger than the number of execution
contexts of the physical hardware.  

### Question 6

If you compare the parallel version with 8 threads and the same number of steps; e.g.,
4294967295, than the sequential version, do you obtain the same exact &pi;
approximation value?

Before answering, please read sections from 2.1 to 2.4 of the book [Handbook
of Floating Point
Arithmetic](https://five.sh/files/pdf/Science/handbook-of-floating-point-arithmetic_compress.pdf)
, and think whether floating point addition preserves the associativity property.

### Code 3: Parallel threaded version with `std::async`

Now, instead of using threads, adapt the code of the threaded version to a version using `std::async` and `std::future`.
To simplify the assignment, the repository includes a [pi_taylor_parallel_async.cc](https://github.com/universidad-zaragoza/PACS/blob/master/Laboratory-3/pi_taylor_parallel_async.cc) skeleton that you could complete.

### Question 7

Does the `std::async` question requires to share any variable among the asynchronously launched functions? Does the threaded and `std::async` versions have the same execution time when the number of threads, larger than 1, and the number of steps remains constant?  

### \[Optional\] Question &alpha;

Depending on your implementation, you may be using an accumulator variable or a large arrays of floating
point values that you add by reduction at the end of the chunk of the program.
This type of additions can also reduce numeric precision, but, fortunately,
there are algorithms such as the [Kahan summation
algorithm](https://en.wikipedia.org/wiki/Kahan_summation_algorithm) that reduce
the error. Modify the code to include Kahan summation (within each thread and at the final reduction) and compare the execution time
for 4294967295 steps and 4 threads. To enhance Kahan's advantage, switch the floating
point type to `float`.

### Question 8

Please repeat `perf` measurements of the number of cycles, instructions and
context-switches for `pi_taylor_parallel_async_kahan` with 4294967295 steps, and 4 and 8
threads to perform the comparison with the sequential version. What is the impact of the moving from
`long double` to `float` in terms of execution time and accuracy between `pi_taylor_parallel_async` and
`pi_taylor_parallel_async_kahan`?

### \[Optional\] Question &beta;

One key aspect of every parallel application is load balancing, because if
one thread ends later than the rest, it will set the execution time. To verify if 
the &pi; taylor parallel is balanced, please add some timers at the beginning and end of
your chunk function and print with a thread identifier, the thread beginning, end, and execution times. Please run two configurations with 1048576 steps and for the number of threads, one
with the number of cores in the testing machine and another with 8 times that value to check the effect of thread over-suscription.

When you run the program with as many threads as cores on the testing machine,
is the work balanced among the threads and in the over-suscription case?

_Comment: If you run this test in `pilgor.cps.unizar.es`, remember that it has 96 execution contexts
divided into 2 sockets with 2 Non-Uniform Memory Access (NUMA) nodes, each with 24 cores. The cores implement the [ThaiSan](https://en.wikichip.org/wiki/hisilicon/microarchitectures/taishan_v110) microarchitecture. So running this test in your regular computer or another machine from the lab, reduces the number of required threads to reach over-suscription._ 