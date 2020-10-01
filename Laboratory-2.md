# Profiling: Instrumented and Event-based Techniques

Profiling is a form of dynamic program analysis that measures a variety of program statistics like the memory usage, the execution time, the usage of particular instructions, or the frequency and duration of function calls. Profiling serves two main purposes: i) understand program behavior and ii) aid program optimizations.

Profiling is achieved by instrumenting either the program source code or its binary executable form using a code profiler tool. Profilers may use a number of different techniques, such as event-based, statistical, instrumented, and simulation methods. This lab covers instrumented and event-based profiling. 

## Goals of the Lab Session

- Learn instrumentation profiling techniques through the usage of library functions.

- Learn how to use an event-based profiler: the Linux perf performance analyzing tool.

## Instrumentation Profiling

Manual code instrumentation is a technique that adds instructions to the target program to collect the required statistics. Instrumenting a program can cause performance changes, and may in some cases lead to inaccurate results. The effect will depend on what information is being collected and on the level of the reported timing details. In other words, the effect depends on the granularity of the instrumentation. For instance, adding code to count every procedure/routine call will probably have less effect than counting how many times each statement is obeyed.

This section introduces different library functions that allow the user to manually instrument the code, defining pieces of code or operations where performance (e.g., execution time) is measured separately for each piece of code or operation instead of for the whole program as we have seen so far with the time command.

### gettimeofday()

Contrary to the time command, the gettimeofday function from the “sys/time.h” library accurately measures the time it takes to execute certain operation or a piece of code of our program. This function theoretically offers a precision of microseconds (0.001 milliseconds). Its syntax is as follows:

```
int gettimeofday (struct timeval * tp, NULL);
```

Where `timeval` refers to a structure consisting of two fields: int tv_sec and int tv_usec, which indicate the elapsed seconds and microseconds, respectively, since January 1st, 1970.


