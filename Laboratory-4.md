# Some Building Blocks of Parallel Programming

## Introduction

This lab advances the knowledge on parallel programming and builds two key
components often presents in parallel applications, a multi-produced
multi-consumer queue and a thread pool. The first provides an element to store
and feed tasks or works to the working threads that continuously try to fetch
task from the queue and execute them. To code both components, you will
extensively manage `std::mutex`, and `std::condition_variable`, and
`std::thread`.

As an example of a parallel application, this lab employs a ray tracer. The
idea of this application comes from a [teaching innovation
project](https://doi.org/10.1145/3338698.3338886) done by multiple faculty of
the [Computer Science](https://diis.unizar.es) at the University of Zaragoza.

Completing this assignment requires to submit the 2-page report and the source
code of the thread-safe queue and the thread pool. The deadline for the
submission is **December, 4<sup>th</sup> 2020**. Please remember to concisely
answer the questions in your final report.

## Preliminaries

As previous labs, the code is available in the [class
repo](https://github.com/universidad-zaragoza/pacs/Laboratory-4). Please ensure
that you have downloaded the last version of the code, and remember that to
avoid issues compiling the program, the repository uses `cmake` as build
system. The main
[README.md](https://github.com/universidad-zaragoza/PACS/blob/master/README.md)
file of the repo provides extra information on `cmake` and how to build and run
the applications on Linux, mac OS, and Windows. _Please note that this last
platform is not officially supported_.

## Thread-safe Queue

## Thread Pool


## Parallel Raytracer threaded and queued

