#!/bin/bash

# Do cleanup
rm *.o
rm *.cf
rm -rf lib1 lib2
mkdir lib1
mkdir lib2

STD=synopsys
VSTD=02
ENTITY=bnet_concentrator_tb
RUN_OPTIONS="--stop-time=29000ns --wave=${ENTITY}.ghw"

LIB1_SRC="\
  demo_types1.vhd \
  bnet_def_pkg1.vhd \
  bnet_pkg.vhd \
  bnet_find_target.vhd \
  concentrator_switch.vhd \
  bnet_concentrator.vhd \
  "

LIB2_SRC="\
  demo_types2.vhd \
  bnet_def_pkg2.vhd \
  bnet_pkg.vhd \
  bnet_find_target.vhd \
  concentrator_switch.vhd \
  bnet_concentrator.vhd \
"

SOURCES=" \
  wz_random_pkg.vhd \
  bnet_concentrator_tb.vhd \
"

for f in ${LIB1_SRC}; do 
   ghdl -a -g -C  --work=lib1 --workdir=lib1 --std=${VSTD} --ieee=${STD} $f
done
echo Done lib1

for f in ${LIB2_SRC}; do
   ghdl -a -g -C  --work=lib2 --workdir=lib2 --std=${VSTD} --ieee=${STD} $f
done
echo done lib2

for f in ${SOURCES}; do
   ghdl -a -P./lib1/ -P./lib2/ --std=${VSTD} -g -C --ieee=${STD} $f
done
echo Analyzed

ghdl -e  -g -P./lib1/ -P./lib2/ --mb-comments  --std=${VSTD} -fexplicit --ieee=${STD} ${ENTITY} 
./${ENTITY} ${RUN_OPTIONS} 

