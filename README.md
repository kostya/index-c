# C Stress Test

An amalgamated, simplified version of the [LangArena](https://github.com/kostya/LangArena)
suite for the C language.

LangArena is a collection of 50 real-world-inspired tasks: JSON, Base64, CSV,
neural networks, compression, maze A*, graph algorithms, sorting, hashing,
interpreters, parallel matmul, and more.

The file (index.c) serves three purposes at once:

- **Compiler stress test** - a single ~500 KB translation unit exercises the
  front end, optimizer, and back end.
- **Runtime benchmark** - each test runs for roughly a second, so the total
  runtime is around 52 seconds on my hardware.
- **Correctness verifier** - every test checks its result against a checksum.
  If any test fails, the program exits with code 1.

Fully "all in": no external dependencies beyond the standard libraries.

All parameters have been tuned for GCC 16 -O2. Timings may differ on other
hardware.

### Build and run:

    gcc index.c -O3 -lm -lpthread -o ./index
    ./index

### Fast run, only test checksums

    TEST=1 ./index

### Source includes:

* https://github.com/DaveGamble/cJSON
  MIT License (Copyright (c) 2009-2017 Dave Gamble and cJSON contributors)

* https://github.com/troydhanson/uthash
  Copyright (c) 2005-2026, Troy D. Hanson
  https://troydhanson.github.io/uthash/

* https://github.com/kokke/tiny-regex-c
  All material in this repository is in the public domain.

* https://github.com/wareya/Remimu/
  Creative Commons Legal Code

### MIT License

# Experiment: GCC and Clang performance over 12 years.

I measured runtime, compilation time, compilation RSS and binary size for `index.c` across GCC 4–16 and Clang 3–23, using the flags `-O0`, `-O1`, `-O2`, `-O3`, `-Os`, `-Oz`, `-Ofast`, and `-O3 -march=native`. Experiment date: 2026-10-31.

Environment:

- **CPU:** Ryzen 3800X
- **RAM:** 78 GB DDR4-3200
- **OS:** Linux arch 7.2.7
- **Docker:** 29.8.1

The benchmarks were executed in Docker, with images pulled from Docker Hub. This can introduce uncertainty into the results, since each image may contain its own version of glibc and other unknown factors. GCC builds used the official GCC images; Clang builds used images from teeks99.

**GCC:** 4.9.4, 5.5.0, 6.5.0, 7.5.0, 8.5.0, 9.5.0, 10.5.0, 11.5.0, 12.5.0, 13.5.0, 14.4.0, 15.3.0, 16.2.0

**Clang:** 3.4, 3.6.0, 3.9.1, 4.0.0, 5.0.2, 6.0.1, 7.1.0, 8.0.1, 9.0.0, 10.0.1, 11.1.0, 12.0.1, 13.0.1, 14.0.6, 15.0.7, 16.0.6, 17.0.6, 18.1.8, 19.1.7, 20.1.8, 21.1.8, 22.1.8, 23.1.4

### Results for `-O1`, `-O2`, `-O3`

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot1_runtime.png)

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot1_compile.png)

Regarding the slowdown in GCC compile time (in `-O2`/`-O3` mode), it is clearly reproducible with two simple commands (using the official GCC images):

```
docker run --rm -v `pwd`:/src -w /src gcc:7 bash -c 'time gcc -O3 index.c -lm -lpthread -o /tmp/index'
```
real  0m2.663s

```
docker run --rm -v `pwd`:/src -w /src gcc:16 bash -c 'time gcc -O3 index.c -lm -lpthread -o /tmp/index'
```
real  0m4.661s

This is also confirmed by this source: https://github.com/lac-dcc/BenchGen/wiki/Comparing-gcc-versions#1 `Comparing version 5 and version 14, there is an increase of about 42% over a span of 9 years.`

It's also worth noting that `index.c` is a large (500 KB) amalgamated file. GCC may struggle with this kind of use case, which is actually not typical. This was not tested on smaller files - that is material for another experiment.

### Evolution plot for `-O2`

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot6.png)

### No optimizations: `-O0`

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot2_runtime.png)

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot2_compile.png)

### Compile memory, Mb

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot7_compile_mem.png)

### Binary size, Kb

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot3_binary_size.png)

### Results for `-Os`, `-Oz` vs `-O2`

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot4_runtime.png)

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot4_compile.png)

### Results for `-Ofast`, `-O3 -march=native` vs `-O3`

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot5_runtime.png)

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/plot5_compile.png)

The tested processor came out in 2019, but the effect of `-march=native` only started to matter in 2022.

* [reproduce script](https://github.com/kostya/index-c/blob/master/experiment/run.rb)
* [raw data](https://github.com/kostya/index-c/blob/master/experiment/merged.js)

# Experiment2: Compare 12 C compilers on index.c

Environment:

- **CPU:** Ryzen 3800X
- **RAM:** 78 GB DDR4-3200
- **OS:** Linux arch 7.2.7
- **Docker:** 29.8.1
- **Date:** 28.12.2026

* [clang](https://clang.llvm.org): `clang version 23.1.7`
* [gcc](https://gcc.gnu.org): `gcc (GCC) 16.2.1 20260810`
* [tcc](https://bellard.org/tcc/): `tcc version 0.9.28rc 2026-01-17 makepkg@b39cbc70 (x86_64 Linux)`
* [cproc](https://github.com/michaelforney/cproc): `d1c53dd`
* [mycc](https://github.com/kostya/myc): `mycc 0.13.0-a00f054 c11-like compiler (backend: unknown) (https://github.com/kostya/myc)`
* [antcc](https://codeberg.org/lsof/antcc): `antcc version 0.4.9`
* [madc](https://github.com/derekbsnider/madc): `madc 0.106.1`
* [zig-cc](https://ziglang.org): `0.17.1`
* [mucc](https://github.com/Dom-Yan/Mucc): `mucc 1.4.1`
* [cppgm](https://github.com/vishvananda/cppgm): `cppgm 0.13.12 (host configuration: g++)`
* [fastcc](https://github.com/programs2004/fastcc): `fatal: cannot change to '/opt/fastcc': No such file or directory`
* [ftlc](https://github.com/rysana-os/ftlc): `ftlc 0.4.28 (x64-linux)`
* [badc](https://github.com/kromych/badc): `badc 0.6.1 (gcc-compatible, GNU C 4.3.0)`

| Compiler | Backend | Flags | Compile (s) | Run (s) | Status |
|----------|---------|-------|-------------|---------|--------|
| gcc | - | -O0 | 0.8036 | 132.4801 | OK |
| gcc | - | -O1 | 1.8889 | 57.0956 | OK |
| gcc | - | -O2 | 3.6474 | 52.0 | OK |
| gcc | - | -O3 | 4.7816 | 50.5978 | OK |
| clang | LLVM | -O0 | 0.2347 | 142.2668 | OK |
| clang | LLVM | -O1 | 1.1333 | 54.6803 | OK |
| clang | LLVM | -O2 | 1.4002 | 51.4953 | OK |
| clang | LLVM | -O3 | 1.432 | 51.3072 | OK |
| zig-cc | LLVM | -O3 | 2.9819 | 53.5104 | OK |
| tcc | - | (default) | 0.0206 | 146.8098 | OK |
| cproc | QBE | (default) | 0.2032 | 89.6769 | OK |
| antcc | - | -O0 | 0.0684 | 131.8459 | OK |
| antcc | - | -O3 | 0.0876 | 73.4206 | OK |
| madc | MIR | -O0 | 0.5982 | 119.6888 | OK |
| madc | MIR | -O1 | 0.6356 | 104.2962 | OK |
| madc | MIR | -O2 | 0.7155 | 94.4902 | OK |
| mucc | - | -O0 | 0.1747 | 223.5693 | OK |
| cppgm | GM | -O0 | 0.1318 | 137.2123 | OK |
| cppgm | GM | -O1 | 0.3025 | 56.9059 | OK |
| cppgm | GM | -O2 | 0.3641 | 54.3119 | OK |
| cppgm | GM | -O3 | 0.4161 | 51.3352 | OK |
| ftlc | - | -O0 | 0.0457 | 136.7174 | OK |
| ftlc | - | -O1 | 0.0819 | 50.6119 | OK |
| ftlc | - | -O2 | 0.0796 | 50.5162 | OK |
| ftlc | - | -O3 | 0.078 | 50.637 | OK |
| badc | - | -O0 | 0.1895 | 135.8877 | OK |
| badc | - | -O1 | 0.4861 | 64.7479 | OK |
| badc | - | -O2 | 0.49 | 64.684 | OK |
| badc | - | -O3 | 0.4882 | 64.6539 | OK |
| mycc | LLVM | (default) | 0.9526 | 60.9348 | OK |
| mycc | LLVM | --final | 1.7854 | 52.0191 | OK |
| mycc | C | (default) | 1.5726 | 57.0888 | OK |
| mycc | C | --final | 2.1233 | 52.4449 | OK |
| mycc | GM | (default) | 0.6056 | 57.9125 | OK |
| mycc | GM | --final | 0.719 | 52.8944 | OK |
| mycc | QBE | (default) | 0.5905 | 78.4711 | OK |

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/experiment2_plot1.png)

# Related

* [index-cpp](https://github.com/kostya/index-cpp) - A single-file, self-contained stress test for C++ compilers and optimizers.
* [LangArena](https://github.com/kostya/LangArena) - LangArena: Programming Language Evaluation Suite.

