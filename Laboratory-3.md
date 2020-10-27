# Introduction to Parallel Programming

## Introduction

This lab will cover several basic aspects of parallel programming that we are
studying in the classes. For the sake of completeness, in the first part of the
lab, you will code a sequential program without threads, and, after that, the
labs ask you to implement multiple parallel version of the same program.
Also, you will learn a bit about numeric precision and floating point sizes.

Please do not forget to concisely answer the questions in your final report.

## Preliminaries

As previous labs, the code is available in the https://github.com/universidad-zaragoza/pacs/Laboratory-3

## Sequential &pi; computation

The &pi; number represents the ratio of a circle's circumference to its
diameter, and its value was already approximated before the Common Era. The
ancient Greek Archimedes already devised a [&pi; approximation
algorithm](https://en.wikipedia.org/wiki/Approximations_of_%CF%80). In this
lab, we are going to implement another approximation based on Taylor series.

With a Taylor series, &pi; can be approximated as 

<img src=figures/pi_taylor.png width=300 height=100>


1. Inside the Laboratory-3 directory of the [PACS
repo](https://github.com/universidad-zaragoza/pacs/), there is a file called
`pi_taylor_sequential.cc`, open the file and complete the body of the pi_taylor
function with the aforementioned formula for a given number of steps. Instead of
computing from 0 to infinite steps, your function will compute steps elements
of the series.

The `pi_taylor_sequential.cc` program skeleton already reads the number of
steps and calls the `pi_taylor` function that you need to complete. Also note
that the floating point type can be selected with the `my_float` defined type
at the beginning of the program, and how the program uses
[std::setprecision](https://en.cppreference.com/w/cpp/io/manip/setprecision) to
print as many decimal digits as possible.

1. What is the goal of the `std::stoll` function?

1. Once you have completed the function, please copy the time measurement code
from any of the code snippets that uses `std::chrono` and run the program for
16, 128, 1024, and 1,048,576 steps. Does the execution time scales linearly
with the number of steps?

## Parallel PI

### Parallel threaded version

Now, we are going to implement a parallel version
