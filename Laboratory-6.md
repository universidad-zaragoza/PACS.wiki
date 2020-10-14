# Laboratorio introducción a OpenCL con CPU, GPU y FPGA

Este laboratorio introductorio está dividido en varias partes. La primera consiste en probar un pequeño ejemplo de OpenCL la instalación y luego ya se pasa a realizar problemas más complejos.

Para cualquier corrección y sugerencia de mejora contactar con @alvabre, @rgran o @dario.

Estos ejemplos provienen de la colección suministrada por Intel/Altera y se recomienda tener a mano:

* La [guía de programación de OpenCL con FPGAs de Intel](https://www.intel.com/content/dam/altera-www/global/en_US/pdfs/literature/hb/opencl-sdk/aocl_programming_guide.pdf).
* Tarjeta resumen de la API de OpenCL para la versión 1.2 (https://www.khronos.org/files/opencl-1-2-quick-reference-card.pdf)
* Tarjeta resumen de la API de OpenCL para la versión 2.1 (https://www.khronos.org/files/opencl21-reference-guide.pdf)
* También os recomendamos que tengáis a mano la manuales de la especificiación de OpenCL tanto para la versión 1.2 (https://www.khronos.org/registry/OpenCL/specs/opencl-1.2.pdf) como 2.1 (https://www.khronos.org/registry/OpenCL/specs/opencl-2.1.pdf). Las versiones online de los mismos los tenéis facilmente accesibles a traves de Google en la página khronos.org. 


## Primera Parte: Acceso a cuentas, clonación del repositorio y creación programas "Hola Teruel" y "clinfo"

### Acceso a cuentas

Con el nombre de usuario y contraseña debéis acceder a socarrat (IP 10.7.1.22) o grendel (grendel.cps.unizar.es, IP 155.210.152.75) utilizando el comando ssh:

```bash
$ ssh nombre_usuario@10.7.1.22
```

### Clonación del repositorio

Con vuestra cuenta en socarrat o grendel debes clonar el repositorio:

```bash
$ git clone https://gitlab.unizar.es/dario/curso_uvt_2018.git
```

El repositorio contiene la siguente estructura: 
* **bin** almacena ficheros de configuración para vuestras cuentas en socarrat y grendel
* **ejemplos** contiene un directorio para cada uno de los ejemplos o ejercicios que veremos en esta sesión de prácticas. Además contiene directorios adicionales que dan soporte de biblioteca a alguno de los anteriores ejemplos.
* cada uno de los directorios de ejemplos/ejercicios tiene inicialmente 2 subdirectorios y el makefile correspondiente a la compilación del ejemplo (solo la parte del host). Los subdirectorios **host** y **device** contienen los fuentes correspondientes al programa ``*.c`` que utiliza la API OpenCL para lanzar un kernel al acelerador. El fuente del kernel ``*.cl`` se puede encontrar en el directorio **device**.

### Puesta en marcha del entorno

Antes de poder utilizar el entorno de trabajo de Intel/Altera FPGA SDK for OpenCL hay que activar varias variables de entorno ejecutando:

```bash
# Debéis elegir entre socarrat o grendel dependiendo del host al que estéis conectados
$ source ./curso_uvt_2018/bin/env_[socarrat|grendel].sh
```

Si se desea que cada vez que se abra una terminal, las variables ya estén activas (recomendable), se pueden añadir las siguientes líneas al fichero `~/.bashrc`:

```bash
# Debeis elegir entre socarrat o grendel dependiendo del host al que corresponda .bashrc
[ -f <curso_uvt_2018>/bin/env_[socarrat|grendel].sh ] && source <curso_uvt_2018>/bin/env_[socarrat|grendel].sh
```

Con las variables establecidas se puede ejecutar el comando `aocl diagnose` para comprobar que podemos compilar código OpenCL para la FPGA y la GPU. La salida será similar a:

```
$ aocl diagnose
aocl diagnose: Running diagnostic from /opt/intelFPGA/16.1/hld/board/terasic/de5net/linux64/libexec

Verified that the kernel mode driver is installed on the host machine.

Using board package from vendor: Terasic Corporation
Querying information for all supported devices that are installed on the host machine ... 


Device Name   Status   Information

acl0          Passed   Terasic's Preferred Board
                       PCIe dev_id = AB00, bus:slot.func = 02:00.00, at Gen 2 with 8 lanes
                       FPGA temperature = 46 degrees C.


Found 1 active device(s) installed on the host machine. To perform a full diagnostic on a specific device, please run
      aocl diagnose <device_name>

DIAGNOSTIC_PASSED
```

### Hola Teruel

Este sencillo programa escribe por pantalla el mensaje "Hola Teruel" y nos permitirá ver como se carga un kernel de OpenCL para la FPGA y como podemos compilar tanto el código del host como el kernel.

#### Compilación host

Entramos dentro del directorio `ejemplos/hola_teruel` y ejecutamos `make`. Al terminar en el directorio `ejemplos/hola_teruel/bin` habrá un fichero ejecutable `host`.

```bash
$ cd <curso_uvt_2018>/ejemplos/hola_teruel
$ make
$ ls -l bin
```

#### Ejecución kernel precompilado

Antes de ejecutar el programa "hola Teruel", copiaremos el kernel precompilado `ejemplos/hola_teruel/device/hello_world_precompilado.aocx` dentro del directorio `ejemplos/hola_teruel/bin`. A la vez que copiamos, renombraremos el fichero a `hello_world.aocx` para que se ajuste al nombre de fichero del programa host. A continuación accedemos al directorio `ejemplos/hola_teruel/bin` y ejecutamos el binario `./host`.

```bash
$ cd <curso_uvt_2018>/ejemplos/hola_teruel
$ ln device/hello_world_precompilado.aocx bin/hello_world.aocx
$ cd bin
$ ./host
```

#### Compilación completa device

La síntesis de alto nivel de código OpenCL para FPGA es muy costosa porque primero se compila el código OpenCL y se transforma a verilog y después este código se sintetiza.

Para compilar un código como este hay que escribir los siguientes comandos:

```bash
$ cd <curso_uvt_2018>/ejemplos/hola_teruel
$ aoc -v --report device/hello_world.cl -o bin/hello_world.aocx
```

La opción `--report` informa sobre el proceso de síntesis.

Una vez terminado el proceso de compilación y los ficheros de salida relevantes (), por favor borra el directorio `bin/hello_world`. Como el proceso de compilación puede tardar sobre 35 minutos en socarrat.unizar.es, es recomendable que continues con el resto de ejercicios.

Mientras compila el kernel y antes de continuar con el siguiente ejercicio, recomendamos que visualicéis y comprendáis el contenido de los ficheros `ejemplos/hola_teruel/host/src/main.cpp` y `ejemplos/hola_teruel/device/hello_world.cl`.

### clinfo

Este programa realiza una búsqueda de las plataforma OpenCL disponibles en el sistema. A continuación para cada plataforma muestra cada uno de los dispositivos o acceleradores encontrados y muestra sus características.

#### Compilación host

Este programa únicamente muestra información sobre las plataformas y dispositivos instalados en el sistema. Así pues, no necesita crear un contexto para los dispositivos que se exploran, ni tampoco es necesario lanzar ningún tipo de comando al dispositivo. Es decir, el programa consta de un fuente para el host únicamente.

Para compilar el fuente debeis acceder al directorio `ejemplos/clinfo` y lanzar la compilación con el comando `make`. Una vez finalizada la compilación podéis ejecutar el comando escribiendo: `./clinfo`.

```bash
$ cd <curso_uvt_2018>/ejemplos/clinfo
$ make
$ ./clinfo
```

Abre el contenido del fichero ``<curso_uvt_2018>/ejemplos/clinfo/src/clinfo.c``. Localiza y analiza las funciones main() y gatherPlatformInfo().

#### Ejercicios

* ¿Cuántas plataformas hay de Intel en la máquina?
* ¿Todas las plataformas soportan la misma versión de la especificación OpenCL?
* Modifica el código para mostrar sólo los dispositivos tipo acelerador
* Modifica el código para crear un contexto con un dispositivo tipo CPU
* ¿Puedes modificar tu código para crear un único contexto con el dispositivo CPU y un dispositivo GPU?


## Segunda Parte: Suma de vectores 

Este ejemplo suma 2 vectores de números flotantes.

#### Compilación host FPGA

Entramos dentro del directorio `ejemplos/vector_add` y ejecutamos `make`. Al terminar en el directorio `ejemplos/vector_add/bin` habrá un fichero ejecutable `host`.

#### Ejecución kernel FPGA

Primero podemos enlazar de manera simbólica el kernel ya compilado y después ejecutaremos el programa.

```bash
$ cd <curso_uvt_2018>/ejemplos/vector_add
$ ln -s $(pwd)/device/vector_add.aocx bin
$ ./bin/host
```

Al terminar la salida será similar a:

```
$ ./bin/host 
Initializing OpenCL
Platform: Intel(R) FPGA SDK for OpenCL(TM)
Using 1 device(s)
  de5net_a7 : Terasic's Preferred Board
Using AOCX: vector_add.aocx
Reprogramming device [0] with handle 1
Launching for device 0 (1000000 elements)

Time: 8.610 ms
Kernel time (device 0): 3.365 ms

Verification: PASS
```

#### Compilación GPU

Al tratarse de código para la GPU, en vez de cargar un binario, realizaremos la compilación al vuelo con el driver de Nvidia.

```bash
$ cd <curso_uvt_2018>/ejemplos/vector_add_gpu
$ make
```

#### Ejecución GPU

```bash
$ bin/host
```

#### Ejercicios

* ¿Qué dispositivo se comporta más rápido, la GPU o la FPGA?
* ¿Podría este código ejecutarse en las CPUs? Si es así, ¿puedes por favor realizar los cambios requeridos y comparar los tiempos de ejecución de los 3 dispositivos? Se recomienda copiar el código de la versión GPU en un nuevo directorio `vector_add_cpu`.

## Tercera Parte: Multiplicación de Matrices y Sobel en GPU y FPGA

### Multiplicación de matrices

Para ver la diferencia de rendimiento que se alcanza programando en OpenCL para una FPGA se va a comparar una versión básica del producto de matrices con una más avanzada suministrada por Intel. Además utilizaremos el emulador y los informes de compilación para estimar el rendimiento del código.

Dentro del directorio `ejemplos/matrix_mult/device`, disponéis de dos ficheros: `matrix_mult.cl` y `matrix_mult_basica.cl`. 
* El fichero `matrix_mult.cl` corresponde con la versión que suministra Intel, además, el kernel compilado de esta versión la tenéis en el fichero `matrix_mult.aocx`.
* En el fichero `matrix_mult_basica.cl` disponéis de una versión básica de multiplicación de matrices. 

#### Versión básica de multiplicación de matrices

Como primer paso de este apartado, os recomendamos que analicéis el fichero fuente host que podreis encontrar en el directorio `<curso_uvt_2018>/ejemplos/matrix_mult/host/src`. Deberíais prestar atención a la geometría del dominio de problema (NDRange) que acaba lanzando a ejecutar el host: `clEnqueueNDRangeKernel()`.

A continuación podéis abrir el fichero `matrix_mult_basica.cl`. Analizar el código que allí se encuentra. Podéis observar que kernel programado no es NDRange sino que es single-thread. Por lo tanto el compilador de Intel buscara la manera de sintetizar un pipeline a partir del cuerpo del bucle `for (m=0; m<C_height ...)`. Dicho pipeline debería admitir un nuevo valor de `m` cada pocos ciclos. El compilador de Intel es capaz de analizar single-thread kernels y emitir un informe sobre el comportamiento esperado del mismo. Para ello vamos a compilar pero no sintentizar el kernel con la siguiente orden:

```bash
$ aoc -g -v --report --fp-relaxed --fpc matrix_mult_basica.cl -c
```

Después de ejecutar este comando obtendremos un fichero `matrix_mult_basica.aoco` y un directorio `matrix_mult_basica`. Utilizamos el comando scp para copiar dicho fichero a la maquina local. A continuación debemos abrir con un navegador el fichero `matrix_mult_basica/report/report.html`. En el menu "View reports ...", seleccionamos "Loops analysis" y en el combo box que tenemos a la derecha cambiamos el fichero a visulalizar de `matrixMult.h`a `matrix_mult_basica.cl`. En ese reporte podéis ver que todos los bucles estan segmentados, lo cual es conveniente ya que de este modo se aprovecha el paralelismo tipo pipeline en la FGPA. Tambien podeis ver la columna II, "Initiation Interval", la cual nos indica cada cuantos ciclos puede adminitir a ejecuión un nuevo elemento cada uno de los bucles. En este caso podemos ver que todos son ">=1" o "~1". Para tener una estimación del throughtput del kernel necesitarimos conocer el tiempo de ciclo del kernel en la FPGA, desafortunadamente esto conlleva sintetizar el circuito por completo. Podéis echarle un vistazo al resto de los informes, los cuales proporcionan información muy interesante sobre el consumo de recursos del kernel en la FPGA y latencias de las operaciones.

A continuación, repetimos el proceso de compilación y visualización del reporte generado con el fichero `matrix_mult_basica_pragma.cl`. En este fichero hemos añadido un pragma para que desenrrolle 16 iteraciones del bucle más interno. Nuestra intención es aumentar el paralelismo de tipo pipeline.

```bash
$ aoc -g -v -report -fp-relaxed -fpc matrix_mult_basica_prama.cl -c
```

Podéis ver que el informe indica que el intervalo de iniciación son 176 ciclos. Como *ejercicio* se pide que intentéis reducir a 1 el intervalo de iniciación.

#### Emulación de un kernel de la FPGA

Debido a la duración de la síntesis de alto nivel, es preferible utilizar la [compilación en múltiples pasos](https://www.intel.com/content/www/us/en/programmable/documentation/mwh1391807965224.html#ewa1414596015997) al trabajar con la FPGA. En este caso, se generará un binario del kernel que puede ser ejecutado en la CPU y un informe con información crítica sobre el rendimiento del kernel: frecuencia y tasa de iniciación (cada cuantos ciclos la FPGA puede comenzar a procesar un work-item). Para ellos deberéis compilar el kernel con la opcion `-march=emulator`y a la hora lanzar a ejecución el programa host asegurarnos que la varible de entorno `	CL_CONTEXT_EMULATOR_DEVICE_INTELFPGA=1`

```bash
$ aoc -v -report -fp-relazed -fpc matrix_mult_basica_unroll.cl -o matrix_mult_basica_unroll.aocx
$ env CL_CONTEXT_EMULATOR_DEVICE_INTELFPGA=1 ./host 
```
Para finalizar, os proponemos analicéis y ejecutéis el kernel proporcionado por Intel para la multiplicación de matrices, en la cual, han utilizado la memoria local para hacer tiling.

### Sobel Filter

En este ejercicio nos vamos a centrar en un patrón de calculo tipo stencil o convolución. En este caso de 2 dimensiones. El kernel de este programa recorre los pixeles de una matriz y realiza la convolución con los pixeles vecinos.

En el directorio `<curso_uvt_2018>/ejemplos/sobel_filter` entonraréis tanto el programa para host como el kernel opencl para ejecutar en el dispositivo. Al igual que para la multiplicación de matrices, en la carpeta device podeis encontrar tres fichero: sobel_basico.cl, sobel.cl y sobel.aocx. Los dos últimos corresponden con la implementación que propone Intel y el bitstream compilado de ese kernel. El primero de ellos correponde con una implementación básica de sobel filter. 

Para comenzar os recomendamos que analizéis el programa host (`<curso_uvt_2018>/ejemplos/sobel_filter/host/src/display.cpp`) y la implementación básica (`<curso_uvt_2018>/ejemplos/sobel_filter/device/sobel_basica.cl`). 

#### Ejercicios 

* Como primer ejercicio os pedimos que abráis el documento `aocl_programming_guide.pdf` que se encuenta en el directorio `docs` del repositorio. En el apartado 5.2 de ese documento se os presentan un conjunto de directivas. Uno de los objetivos de estas directivas es reducir la ocupación que un kernel hace de los recursos de la FPGA. Otro de los objetivos es replicar hardware para así explotar más paralelismo. Se os pide que apliquéis adecuadamente cada una de las directivas del apartado 5.2 y que comprobéis en el reporte generado el resultado de cada una. Recordad que para poder visualizar el reporte no es necesaria la compilación completa:

```bash
$ aoc -v -g -report sobel_basica.cl -c
```

* Como segundo ejercicio se os pide que modifiquéis el código de `sobel_basica.cl` para intentar hacer uso de la memoria local y explotar la localidad de datos que exite en el algoritmo.

Finalmente analizad y ejecutad el kernel provisto por Intel en el cual se aprovecha la localidad haciendo uso de un buffer en memoria local, y también, se hace uso de la vectorización para explotar en mayor medida el paralelismo de datos. 

## Cuarta parte: Problemas opcionales

A continuación se detallan varios problemas opcionales para quien desee profundizar más en OpenCL. En cursiva aparece la característica a estudiar.

1. *atomics* Escribe un kernel en OpenCL que dado un vector de números enteros devuelva el número más grande y su posición dentro del vector. Por ejemplo para el vector [3, 6, 8, 10, 4, 7], el kernel devolverá el valor 10 y la posición 3. El tamaño del vector será un parámetro de entrada del kernel.