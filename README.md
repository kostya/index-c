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

# Experiment2: Compare 13 C compilers on index.c

Environment:

- **CPU:** Ryzen 3800X
- **RAM:** 78 GB DDR4-3200
- **OS:** Linux arch 7.2.7
- **Docker:** 29.8.1
- **Date:** 29.12.2026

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
* [ftlc](https://github.com/rysana-os/ftlc): `ftlc 0.5.4 (x64-linux)`
* [badc](https://github.com/kromych/badc): `badc 0.6.1 (gcc-compatible, GNU C 4.3.0)`
* [rcc](https://github.com/rurban/rcc): `rcc v1.2.5-20-ga58c2e53 x86_64-pc-linux-gnu`

| Compiler | Backend | Flags | Compile (s) | Compile Mem (MB) | Run (s) | Geomean per test | Mean per test | Correctness |
|----------|---------|-------|-------------|------------------|---------|------------------|---------------|-------------|
| gcc | - | -O0 | 0.7492 | 104.6 | 132.3243 | ×2.390 | ×2.662 | OK |
| gcc | - | -O1 | 1.9179 | 126.6 | 57.1304 | ×1.117 | ×1.138 | OK |
| gcc | - | -O2 | 3.6376 | 162.8 | 52.0876 | ×1.036 | ×1.043 | OK |
| gcc | - | -O3 | 4.7691 | 188.6 | 50.558 | ×1.000 | ×1.000 | OK |
| clang | LLVM | -O0 | 0.2342 | 109.5 | 142.2197 | ×2.542 | ×2.882 | OK |
| clang | LLVM | -O1 | 1.1315 | 117.0 | 54.4601 | ×1.057 | ×1.081 | OK |
| clang | LLVM | -O2 | 1.3818 | 119.7 | 51.2017 | ×0.993 | ×1.008 | OK |
| clang | LLVM | -O3 | 1.4313 | 121.3 | 51.0458 | ×0.990 | ×1.004 | OK |
| zig-cc | LLVM | -O3 | 2.9824 | 254.5 | 53.6665 | ×1.033 | ×1.057 | OK |
| tcc | - | (default) | 0.0211 | 6.3 | 147.156 | ×2.593 | ×2.981 | OK |
| cproc | QBE | (default) | 0.2177 | 26.2 | 89.5862 | ×1.547 | ×1.778 | OK |
| antcc | - | -O0 | 0.1145 | 41.4 | 130.4531 | ×2.335 | ×2.630 | OK |
| antcc | - | -O3 | 0.0876 | 10.6 | 73.1984 | ×1.398 | ×1.501 | OK |
| madc | MIR | -O0 | 0.7024 | 145.7 | 119.7528 | ×1.990 | ×2.438 | OK |
| madc | MIR | -O1 | 0.627 | 144.2 | 104.3269 | ×1.706 | ×2.128 | OK |
| madc | MIR | -O2 | 0.7061 | 147.4 | 94.5544 | ×1.501 | ×1.926 | OK |
| mucc | - | -O0 | 0.1731 | 46.4 | 223.9667 | ×3.775 | ×4.530 | OK |
| cppgm | GM | -O0 | 0.1319 | 30.7 | 136.7631 | ×2.302 | ×2.776 | OK |
| cppgm | GM | -O1 | 0.3026 | 33.2 | 56.8982 | ×1.111 | ×1.126 | OK |
| cppgm | GM | -O2 | 0.3634 | 33.0 | 54.2373 | ×1.060 | ×1.076 | OK |
| cppgm | GM | -O3 | 0.4137 | 33.1 | 51.1315 | ×0.981 | ×1.009 | OK |
| ftlc | - | -O0 | 0.0392 | 52.5 | 137.3646 | ×2.363 | ×2.784 | OK |
| ftlc | - | -O3 | 0.0734 | 81.0 | 50.7022 | ×0.955 | ×1.015 | OK |
| badc | - | -O0 | 0.1901 | 55.4 | 136.3844 | ×2.401 | ×2.764 | OK |
| badc | - | -O3 | 0.4873 | 70.2 | 64.6972 | ×1.253 | ×1.296 | OK |
| rcc | - | -O0 | 0.1412 | 99.2 | 227.1628 | ×3.591 | ×4.570 | OK |
| rcc | - | -O1 | 0.1488 | 99.4 | 233.2049 | ×3.689 | ×4.688 | OK |
| rcc | - | -O2 | 0.2837 | 110.1 | 99.9825 | ×1.549 | ×2.047 | OK |
| rcc | - | -O3 | 0.2846 | 110.2 | 100.3506 | ×1.555 | ×2.053 | OK |
| mycc | LLVM | (default) | 0.9879 | 135.1 | 60.6444 | ×1.187 | ×1.217 | OK |
| mycc | LLVM | --final | 1.7765 | 142.0 | 51.9199 | ×1.012 | ×1.029 | OK |
| mycc | C | (default) | 1.5583 | 161.6 | 57.0642 | ×1.095 | ×1.129 | OK |
| mycc | C | --final | 2.0829 | 162.4 | 52.4593 | ×1.011 | ×1.030 | OK |
| mycc | GM | (default) | 0.6089 | 113.1 | 57.9551 | ×1.128 | ×1.145 | OK |
| mycc | GM | --final | 0.7101 | 113.7 | 52.5146 | ×1.007 | ×1.035 | OK |
| mycc | QBE | (default) | 0.5858 | 102.9 | 78.2696 | ×1.461 | ×1.572 | OK |

![plot](https://raw.githubusercontent.com/kostya/stuff/master/index-c/experiment2_plot1.png)

# Related

* [index-cpp](https://github.com/kostya/index-cpp) - A single-file, self-contained stress test for C++ compilers and optimizers.
* [LangArena](https://github.com/kostya/LangArena) - LangArena: Programming Language Evaluation Suite.

