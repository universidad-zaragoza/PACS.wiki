# Two Building Blocks of Parallel Programming: queues and thread pools

## Introduction

This lab deepens comprehension of parallel programming and builds two key
concurrent data structures often present in parallel applications: a multi-producer
multi-consumer (MPMC) queue and a thread pool. The first provides an element to store
and feed tasks, or jobs, to the working threads that continuously try to fetch and
then execute them. To code both structures, you will
extensively manage `std::mutex`, `std::condition_variable`, and
`std::thread`. The goals of the lab are: i) think in possible parallelization
strategies based on splitting the work into task, ii) implement a simple thread pool that decouples
the creation and the execution of the tasks, and iii) test and explore the devised
parallelization strategies (splitting by rows, by columns, by square regions...).

As an example of a parallel application that can benefit from working in parallel, this lab
employs a ray tracer. The idea of this application comes from a [teaching
innovation project](https://doi.org/10.1016/j.jpdc.2021.05.008) done by the PACS faculty and other members of the [Computer Science](https://diis.unizar.es) department at the University of Zaragoza.

Completing this assignment requires to submit the 2-page report and the source
code of the thread-safe queue and the thread pool. The deadline for the
submission is **November, 20<sup>th</sup> 2026**, end of day. Please remember to concisely
answer the questions in your final report. If you use AI tools, please explain whether the tools
have written code, analyze your code, help with the writing, or other tasks...

## Preliminaries

As previous labs, the code is available in the [class
repo](https://github.com/universidad-zaragoza/PACS/tree/master/Laboratory-4). Please ensure
that you have downloaded the last version of the code, and remember that to
avoid issues compiling the program, the repository uses `cmake` as build
system, and please ensure that your code correctly compiles with the provide `cmake` infrastructure.
The main [README.md](https://github.com/universidad-zaragoza/PACS/blob/master/README.md)
file of the repo provides extra information on `cmake` and how to build and run
the applications on Linux, mac OS, and Windows. _Please note that this last
platform is not officially supported_.

## Application architecture

The ray tracer generates a 2D image from a 3D representation of a virtual
scene, including geometry and optical properties of the objects and physical
characterizations of cameras and light sources. In practice, the algorithm
simulates light transport paths across the virtual scene in order to obtain the
final color that reaches each of the pixels of the image. The actual number of
samples per pixel is 4 times [samps](https://github.com/universidad-zaragoza/PACS/blob/f285004c55495a5ad2dcf9ab83571241692abddf/Laboratory-4/smallpt_thread_pool.cpp#L234). 
The renderer divides each pixel into four subpixels, then renders each one
independently with samps samples, and, finally, averages the four results.
Paths are generated from the camera and traverse each pixel independently. 
Since the computation associated to each pixel is independent, the algorithm is highly
parallelizable. Moreover, such a parallelization is worthwhile because the
algorithm is computational intensive and takes quite a long time to converge
(about 1 or 2 hours for a good quality result for a simple virtual scene, and
even days in the case of more complex scenes).

A common ray tracing parallelization strategy is to divide the image into
different tiles or regions, converting the computation of each of the tiles
into an independent render task to be executed. Since the amount of work per task varies
depending on the geometry and other properties of the virtual scene, this
problem can benefit from a dynamic task scheduling, where threads pick tasks
from a thread-safe queue instead of executing a static assignment as in
Laboratory 3. The parallelization strategies can be based on:

* Different image tiles: rows, columns, or rectangles.
* Different tile sizes: from small rectangles to multiple column batches.

A general thread pool allows to receive tasks during all its lifetime, but for
this particular problem, we are going to enqueue all the tasks at the beginning
of the application, and then, wait for their completion. _Please note that this fact
simplifies the implementation as it does not require a mechanism for signaling the end
of the application._

## Code organization

The main file of this assignment is `smallpt_thread_pool.cpp`. It includes the
main function and all the code related to the ray tracer. To complete the
assignment, you only need to instantiate the thread pool, launch the tasks, and
wait for their completion. Internally, the thread pool includes the queue that
stores the assignments.

Both the queue and
the thread pool are located inside the [include
directory](https://github.com/universidad-zaragoza/PACS/blob/master/Laboratory-4/include),
since they are templated files that need to be always compiled. The queue and
thread pool files are `threadsafe_queue.hpp` and `thread_pool.hpp`. Together
with these two files, there is a third `join_threads.hpp`, whose main goal is
to guarantee that when the thread pool is destroyed, it waits for all threads
to finish execution. Contrary to `threadsafe_queue.hpp` and `thread_pool.hpp`,
the file `join_threads.hpp` does not require any change.

By default, the queue stores invocations to functions without arguments, so
when you are invoking the `submit` function member of the thread pool to queue
a task, please encapsulate the call inside a lambda function:

```C++
Region reg(xmin, xmax, ymin, ymax);
pool.submit([=]{ render(w, y, samps, cam, cx, cy, c_ptr, reg); });
```

### Question 0

Please study the algorithm and describe briefly why a data-partitioning approach may harm performance in this problem.

## Implementing a Thread-safe Queue

The first step of the lab is to complete the [threadsafe_queue.hpp](https://github.com/universidad-zaragoza/PACS/blob/master/Laboratory-4/include/threadsafe_queue.hpp) file. In particular, you have to fill the following function members:

```C++
 void push(T new_value)
{
  // to-do
}

bool try_pop(T& value)
{
  // to-do: this function does not block,
  // if the queue is empty, it returns false, otherwise
  // it writes the front of the queue in `value` and returns true
}

void wait_and_pop(T& value)
{
  // to-do
}

std::shared_ptr<T> wait_and_pop()
{
  // to-do
}

bool empty() const
{
  // to-do
}
```

To implement the `empty()` function member, you may need to use the type specifier [mutable](https://en.cppreference.com/w/cpp/language/cv) that permits modification of the class member declared mutable even if the containing object is declared `const`. Note that depending on your implementation, not all the aforementioned methods would be used in your final implementation.

### Question 1 

Do we need to protect the function members with mutual exclusion to guarantee correctness? How `std::mutex`and `std::condition_variable` help with this task?

## Implementing a Thread Pool

The second step of the lab is to complete the [thread_pool.hpp](https://github.com/universidad-zaragoza/PACS/blob/master/Laboratory-4/include/thread_pool.hpp) file. This simple thread pool can run jobs until a variable flags the termination of all the threads, and the workers can either spin for tasks or call [std::this_thread::yield](https://en.cppreference.com/w/cpp/thread/yield) to notify the OS the worker does not have work to do.

To execute the ray tracer application, you have to fill the following function members:

```C++
private:
  void worker_thread()
  {
     // function member that the threads are running

  }
public:
  thread_pool(size_t num_threads = std::thread::hardware_concurrency())
    : // to-do
  {
      // to-do

  }

  ~thread_pool()
  {
    wait(); // ensure no pending tasks
  }

  void wait()
  {
    // wait for completion

    // active waiting
  }

  template<typename F>
  void submit(F f)
  {
        // to-do
  }
};
```

### Question 2

Is it possible to implement the thread pool, so that it waits for the completion of all the tasks with the help of the thread_pool destructor?

## Compiling the application

Please follow the same cmake steps as in previous laboratories. Since this lab deals with templates and their errors can be very verbose, consider redirecting the output of the compiler to a file or at least to pipe the compiler output to [less](https://man7.org/linux/man-pages/man1/less.1.html) or save the output to a file with [tee](https://man7.org/linux/man-pages/man1/tee.1.html) at the same time you can read the output from the terminal.

```bash
$ make 2>&1 | less # redirect error to standard output and read with less
$ make 2>&1 | tee compiler_output.txt | less # redirect the output, save it to compiler_output.txt at the same time you can read it on the screen
```

## Testing the application

One approach to test the ray tracer is to compare the output file `image3.ppm` with the [reference image](https://github.com/universidad-zaragoza/PACS/blob/master/Laboratory-4/extra/reference_image.ppm) from the `extra` directory. Please remember that since the ray tracer uses random numbers, the files will _not_ be exactly equal. 

## Measuring performance

Think in possible parallelization strategies and run them with the `smallpt_thread_pool` binary. The `w_div` and `h_div`, read from the command line, can help you with sizing the regions for your tasks. As possible strategies, please consider: split by columns, by rows, or by tiles, such as `w_div` and `h_div` are: 128 by 128 or 1 by 1 ...

### Question 3

Plot the execution times (with the tested configurations on the X axe) and try to justify your findings.
For example, does working with large regions provide more or less opportunities for speeding up the applications? Why?

## Remove the sleep in wait

In the thread pool, the simplest, and questionable, implementation of the `wait()` method uses an active waiting based on the
[sleep_for](https://en.cppreference.com/w/cpp/thread/sleep_for) function to ensure 
the workers have completed all the task. Please use any other mechanism seen in class
to replace the `sleep_for` call, and think that the solution would require to notify the end of
the work.

### Question 4

What are the advantages of removing de `sleep_for` from the thread pool? Should the new code reduce the amount of wasted execution cycles?

## Measuring energy consumption

Besides performance, energy and power represent other primary requisites in many systems, such as battery-powered ones.

To measure power many processors include power hardware counters. For example, Intel machines provide [RAPL](https://01.org/blogs/2014/running-average-power-limit-%E2%80%93-rapl) as a tool that reports memory and processor power consumption through the `perf` interface. Intel RAPL offers readings from multiple power domains. The `power/energy-cores/` domain measures only the energy of the cores. The `power/energy-pkg/` returns the energy consumption of the whole package; this domain manages the entire CPU socket, which includes all the processor cores as well as the uncore components (e.g., the last-level cache, integrated GPU, and memory controller). Finally,  the `power/energy-ram/` reports the DRAM energy consumption. 

On many Intel processors, you can measure with the following command:

    $ perf stat -r 5 -a -e "power/energy-cores/" <cmd>

If you have not done it already, please take a quick look to the man page of perf
[command](https://man7.org/linux/man-pages/man1/perf.1.html) and
[manual](https://perf.wiki.kernel.org/index.php/Main_Page) to learn the basics of the tool.

The main issue with the hardware counters is that they measure the overall power of the cores, irrespective of which application they are running. So, in heavy loaded machines, the readings may be incorrect. For that reason, the `-r 5` argument requests perf to repeat `<cmd>` 5 times.

### Question 5 (*1+5 Seal Activity*)

To ensure the accuracy and feasibility of the experiments, please run them in a lab machine or in `lab000.cps.unizar.es`, unless your own laptop provides energy measurements with `perf`. Please measure the energy consumption of the cores for an execution with 4 tiles and with your fastest configuration. ¿What are the differences in total energy and average power? Does a reduction in execution time improve energy consumption?

*Reporting the results and discussion of this section enables the evaluation of the Seal 1+5 in your academic record. Specifically, the competence Democracy and Sustainability (RD1) belongs to the PACS course.*

## [Optional] Question &beta;: Use the thread pool with another problem

Once you have run the parallel ray tracer and verify that the queue and the
thread pool work, you can reuse them to run tasks in other applications. Please
talk with me before following this path to ensure you do not overcommit. Depending
on the application, `std::packaged_task` could help to write a better implementation.
Also, you would only need to measure performance for your application and not the ray
tracer.

## [Optional] [Difficult] Question &gamma;: Implement a lock free queue with `std::atomic`

More advanced queues use lock-free operations to reduce their serial parts. Michael and Scott 
wrote a seminal [paper](https://www.cs.rochester.edu/u/scott/papers/1996_PODC_queues.pdf) where 
they describe a non-blocking concurrent queue. Implement Michael and Scott's queue and compare its
performance with the blocking, `std::mutex` version. For the comparison, write a small benchmark
where multiple threads continuously push and pop integer values from a queue. For the implementation, you
will need compare and swap operations such as the ones provided by the [atomic](https://en.cppreference.com/w/cpp/atomic/atomic/compare_exchange) header. _Please note that the lock free queue may not provide better performance depending
on the benchmark._

## Final notes

Please share your feedback on this laboratory with me, thanks.

