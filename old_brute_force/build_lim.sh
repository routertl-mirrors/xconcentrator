#!/bin/sh
set -e
gcc -O3 -o benes_16x16 benes_16x16_lim.c
./benes_16x16 ./rout16.txt
#./build_cncntr_vhdl.py

