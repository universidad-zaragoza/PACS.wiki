# Getting Started: Environment, Command Line, Compiling, Debugging, and Programming Basics

## Goals of the Lab Session

- Set up the working environment: perform a remote access to the lab machines and learn basic commands of the command line interpreter or Shell.

- Learn what a compiler is and how to use it for a C++ sequential programming environment.

- Learn what a debugger is and how to use it for a C++ sequential programming environment.

- Code basic C++ programs and evaluate performance.

## Lab Environment and Remote Access

All the lab sessions will take place at labs 0.01 and 1.02 on Tuesdays and Thursdays, respectively. The access to the machines will be remote. Each lab consists of different groups of machines:

- Lab 0.01 is equipped with 30 machines named from lab001-071 (IP: 10.3.16.071) to lab001-100 (IP: 10.3.16.100). Each machine has an Intel(R) Core(TM) i5-3470 CPU @ 3.20 GHz (4 cores x86_64) with 4096 MB RAM.

- Lab 1.02 is equipped with 20 machines named from lab102-191 (IP: 155.210.154.191) to lab102-210 (IP: 155.210.154.210). Each machine has an Intel(R) Core(TM) i5-4570 CPU @ 3.20 GHz (4 cores x86_64) with 12288 MB RAM.

The installed Operating System (OS) in every lab machine is a CentOS Linux 7.6.1810. A remote access to any of these machines requires an Secure Shell (SSH) application protocol client program. This client will establish a connection with a chosen lab machine and will give you access to it through a Shell session. In the case of Linux/UNIX operating systems (including MacOS), the ssh command is installed by default.

To launch a Shell in a lab machine from a Shell of your remote machine, the following command can be used:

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

**Important notice:** for those who have used any lab machine (including hendrix) before and would like to change the access password, follow this [link](https://webdiis.unizar.es/cgi-bin/hendrix-pw). For those who have used any lab machine (including hendrix) before and do not remember the password, or simply have never used these services, follow this [link](https://webdiis.unizar.es/cgi-bin/hendrix-newpw) to set up a new password.

In the case of using a Windows OS in your remote machine, the ssh command is not available by default. It is necessary to install additional software (e.g., puTTy or MobaXterm), which will establish a connection with the lab machine using the ssh protocol. Another option is to install a Linux/UNIX virtual machine (e.g., VirtualBox), start the virtual OS on top of the native Windows OS and make the SSH connection through the Shell as shown above.

For those applications that use the window manager and we want to run in the lab machine, we must export/send the windows over the network from the lab machine to the remote machine so that it can show them to us. If your remote machine's OS is Linux/UNIX, just add the –X option to the ssh command as follows:

```
$remotehost> ssh -X username@<machine IP>
```

On the contrary, in the case of Windows, it will be necessary to execute a program (e.g., Xming) that emulates the windows of the lab machine since the Windows and Linux/UNIX window managers are not compatible. For more details about how to configure ssh and Xming in a Windows environment, follow this [link](http://webdiis.unizar.es/asignaturas/PROG1/doc/anuncios/programar_en_hendrix_desde_casa.pdf) (written in Spanish) facilitated by the faculty of the Programming course, where the machine name hendrix-ssh.cps.unizar.es should be replaced by your assigned IP.

In regard of text editors to code C++ programs in the lab machine, we can use editors such as vi or vim, which will allow us to write programs without the need for windows, or others such as emacs or gedit where we will work with windows and therefore it will be necessary to add the –X option to the ssh command. The decision of which text editor to use is entirely up to you.

## A Brief Summary of the Shell

A command line interpreter or Shell is a user interface that is navigated by typing commands at prompts (requests for input). Unlike a Graphical User Interface (GUI) OS, a Shell only uses a keyboard to navigate by entering commands and does not utilize a mouse for navigating. Although using a Shell requires to remember many different commands, it can be a valuable resource and should not be ignored. Using a Shell, you can perform almost all the same tasks that can be done with a GUI. However, many tasks can be performed quicker with powerful commands and can be easier to automate (through the execution of batch files or scripts) and do remotely.

Extended information and usage for every command can be obtained by typing: man \<command name\>

The next subsections summarize basic commands about the management of files, directories, synchronous/asynchronous execution, standard input/output (I/O), and processes. Unless otherwise stated, all the examples are to be run the lab machine.

### Files (namespace)

- Path of the current directory: pwd
- Change current directory to dirname: cd dirname
- Change to home directory: cd, cd $HOME
- Change to root directory: cd /
- Change to parent directory: cd ..
- Listing contents of a directory: ls dirname (empty dirname refers to the current directory)
- Absolute and relative paths

#### Examples (try each command as a sorted list and check the effect of each of them. Alternatively, you can add other commands in between and check their effects as well)

```
01. pwd
02. ls
03. cd / 
04. ls 
05. cd bin
06. ls
07. pwd
08. cd
09. pwd
10. cd ..
11. ls
12. cd /home/\<username\>/PACS/lab1
13. pwd
14. cd /bin
15. cd ../home/\<username\>/PACS/lab1
16. pwd
```
Commands #12 and #15 refer to the same directory. The difference lies in that the former uses an absolute path from "/" to reach the directory destination (no matter what the current directory is), whereas the latter uses a relative path from the current directory (/bin) to reach the destination.

### Directories (create, remove, listing)

- Creation of new directories (mkdir)
- Removal of directories (rmdir)
- Listing hidden files (ls –a)
- Listing extended information (ls –l)

#### Examples

```
01. cd
02. cd PACS
02. mkdir trash
03. mkdir dir1 dir2 dir3
04. ls -l
05. cd trash
06. pwd
07. cd ..
08. pwd
09. rmdir trash
10. ls dir1
11. ls –a
12. ls –a dir1
```
Directories ".." and "." refer to the parent directory and the current directory, respectively.

### Copying files and directories between two different machines

The secure copy (scp) command-line can be used to securely copying files and directories between two different locations. When copying data with scp, both the files and password are encrypted so that anyone snooping on the traffic does not get anything sensitive. The scp command syntax is as follows:

```
$remotehost> scp <source file> username@<machine IP>:<destination file>
```
Where:

- \<source file\> refers to the source file to be transferred from the remote host.
- \<destination file\> refers to the path where the source file is copied in the destination machine.

Example:

```
$remotehost> scp lab1_materials.tar.gz a731730@10.3.16.071:/home/a731730
```
The above command copies the lab1_materials.tar.gz file to /home/a731730 in machine 10.3.16.071.

The following example, also launched in the remote host, works the other way around, copying a source file from the lab machine to the remote host (note that the destination is the current directory):

```
$remotehost> scp a731730@10.3.16.071:/home/a731730/lab1_materials.tar.gz .
```

In the case of Windows, applications like MobaXterm allow to securely transfer files from one location to another using the graphical interface.

Download the lab1_materials.tar.gz file from Moodle to your remote host and copy it to the $HOME directory in the lab machine. Once copied, unzip the file using the command:

```
$labmachine> tar zxf lab1_materials.tar.gz
```

### Files (copy, move, listing contents)
	
- Copying files (cp)
- Moving/changing name of files (mv)
- Removal of files (rm)
- Listing contents of files (more, cat)
- Editing files (vi, vim, emacs, gedit)

#### Examples

```
01. cd
02. cp /home/\<username\>/PACS/lab1/HelloWorld.cpp .
03. ls
04. cp PACS/lab1/Hello World.cpp another.cpp
05. ls
06. mv another.cpp program.cpp
07. ls
08. mv program.cpp dir1
09. ls
10. cd dir1
11. ls
12. rm program.cpp
13. cd ..
14. rmdir dir1
15. ls
16. cp HelloWorld.cpp dir2
17. more HelloWorld.cpp
18. more dir2/HelloWorld.cpp
```

### Synchronous/asynchronous execution

Synchronous execution (step by step):

- Shell waits for a command.
- Shell launches the command to be executed.
- **Shell waits for the execution to finish.**
- Shell waits for a new command.

#### Example

```
01. gedit new.cpp
```

Asynchronous execution (step by step):

- Shell waits for a command.
- Shell launches the command to be executed.
- **Shell does not wait for the execution to finish and immediately waits for a new command that can be launched while the previous one is still running.**

#### Example

```
01. gedit new.cpp &
```

### Standard I/O

Every command/process launched by the Shell has three communication ways:

- Standard input: the process reads from the keyboard.
- Standard output: the process writes to the screen.
- Standard error output: the process writes error messages through an alternate way to the screen.

The above behavior can be changed from the Shell with alternate forwarding options as follows:

- prog > f: forwards the standard output of the prog command to the f file. The file is shorten if already exists and created if the file does not exist.
- prog < f: forwards the standard input to f. The file must exist.
- prog 2> f : forwards the standard error output to f. The file is shorten if already exists and created if the file does not exist.
- prog1 | prog2: forwards the standard output of prog1 to the standard input of prog2.

#### Examples

```
01. ls –l > trash
02. more trash
03. cat < trash
04. cat < trash > trash2
05. more trash2
06. cat < trash >> trash2
07. more trash2
08. cat < trash | wc
09. rm trash trash2
```

### Processes (information and removal)

- Information about processes (ps)
- Information about user processes (ps –u username)
- Extended information about user processes (ps –lu username)
- Remove/killing a process (kill -9 PID)
		
#### Examples

```
01. ps
02. ps –u username
03. ps –lu username
04. man ps
05. kill -9 PID
```

## Compiling C++ Tools: Compiler

Compilation tools help the programmer in the process of generating the binary (machine code) corresponding to the program to be implemented. When we think of compilation tools we should not limit ourselves to the compiler alone. We must add to the list debuggers and program behavior analyzers (performance, code, memory, parallelism...). These tools help the programmer to obtain a correct, safe, and efficient binary.

The compiler is a tool capable of translating a program written in high level (C, C ++, Java, Ada, Pascal...) to machine or binary code that can be executed on the target processor (x86, x64, SPARC V9...).

Once the program of the application that we want to implement has been coded in a high-level language, we save it in a text file, which we will call a source file. The generation of a binary (executable file) from a source file in a high-level language requires two compilation phases: translation (transfer) and linking (link). In the first phase, the compiler analyzes the source file in high-level language and generates an equivalent program in native machine language of the processor architecture in which we want to execute the program. As a result, the translation phase generates an object file. To finish building a binary file of the complete program, all those functions and procedures that are used but whose implementation can be found in other object files (system library or user library) are required. In the linking phase, the objects (or a reference to them) containing the external functions and procedures (system or user) used by the original source are added.

The programs that we write in C++ language must be stored in a simple text file whose extension will be “.cpp”. The default extension of the object files will be “.o”. In the lab machines, we have the g++ GNU compiler for programs written in C++ language. This tool does the compilation phases, translation and linking, in a joint or separate manner.


			


