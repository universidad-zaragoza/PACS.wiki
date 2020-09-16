# Getting Started: Environment, Command Line, Compiling, Debugging, and Programming Basics

## Goals of the Lab Session

- Perform a remote access in the lab machines and learn basic commands of the command line interpreter or Shell.

- Learn what a compiler is and how to use it for a C++ sequential programming environment.

- Learn what a debugger is and how to use it for a C++ sequential programming environment.

- Code basic C++ programs and evaluate performance.

## Lab Environment and Remote Access

All the lab sessions will take place at labs 0.01 and 1.02 on Tuesdays and Thursdays, respectively. The access to the machines will be remote. Each lab consists of different groups of machines:

- Lab 0.01 is equipped with 30 machines named from lab001-071 (IP: 10.3.16.071) to lab001-100 (IP: 10.3.16.100). Each machine has an Intel(R) Core(TM) i5-3470 CPU @ 3.20 GHz (4 cores x86_64) with 4096 MB RAM.

- Lab 1.02 is equipped with 20 machines named from lab102-191 (IP: 155.210.154.191) to lab102-210 (IP: 155.210.154.210). Each machine has an Intel(R) Core(TM) i5-4570 CPU @ 3.20 GHz (4 cores x86_64) with 12288 MB RAM.

A remote access to any of these machines requires an SSH (Secure Shell) application protocol client program. This client will establish a connection with a selected machine and will give you access to it through a Shell session. In the case of Linux/UNIX operating systems (including MacOS), the ssh command is installed by default.

To launch a Shell in a lab machine from a Shell of a remote machine, the following command can be used:

```
$remotehost> ssh username@<machine IP>
```
Where:

- username refers to the user identifier (character 'a' + NIP).

- \<machine IP\> is the IP assigned to each you.

Example:

```
$remotehost> ssh a731730@10.3.16.071
```

## Example commands

    ```{.bash}
    $ cd / 
    $ ls 
    $ cd export
    $ cd
    $ cd .. 
    $ cd $HOME/practicas/pacs/lab1 (absolute path) 
    ```

