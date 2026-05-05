import os
import mmap
import struct
import logging as log
import numpy as np
import time
import random

class axi_iface(object):
  def __init__(self, devfile="/sys/class/uio/uio0/device/resource2"):
    # O_SYNC disables output buffering
    # we don't need flushes
    self.f=os.open(devfile, os.O_RDWR | os.O_SYNC)

    self.m=mmap.mmap(self.f, os.path.getsize(devfile), flags=mmap.MAP_SHARED)
    
    # this is required in order to use 32 bit writes
    # more over reads and writes are generated once
    # (when using a simple write we get
    # 2 identical operations with short interval)
    self.mv=memoryview(self.m).cast('I')
    
  def read(self, addr):
    log.debug(f"Reading register 0x{'{:08x}'.format(addr)}")
    v = self.mv[addr]
    log.debug(f"Read value: {v} (0x{'{:08x}'.format(v)}) (0b{'{:032b}'.format(v)})")
    return v

  def write(self, addr, val):
    log.debug(f"Writing data 0x{'{:08x}'.format(val)} to address: 0x{'{:08x}'.format(addr)}")
    self.mv[addr]=val


a=axi_iface()
#print(hex(a.read(0)))
#print(hex(a.read(8)))
#exit(0)

xbase=0; #0x10000000//4
nrpkt=0

#Class implementig the input set
class inset(object):
   def __init__(self,nwords=32):
     self.nwords = nwords
     self.words = np.zeros(shape=(nwords,),dtype=np.uint32)
     self.valid = 0
   
   def fillw(self,ind,val):
     self.words[ind]=val
     self.valid |= (1<<ind)

   def writew(self):
     # First write the contents of words
     i = 0
     self.words[16]=self.valid
     while i < self.nwords:
        a.write(xbase+1,self.words[i+3])
        a.write(xbase+2,self.words[i+2])
        a.write(xbase+3,self.words[i+1])
        a.write(xbase+4,self.words[i])
        i+=4
     self.words = np.zeros(shape=(self.nwords,),dtype=np.uint32)
     self.valid = 0

def reset():
    a.write(xbase+5,1<<0)
    time.sleep(1)
    a.write(xbase+5,0)
    time.sleep(1)

def run():
    a.write(xbase+5,1<<1)

# Uruchamiamy
reset()
c=inset()
# Send 6 sets of 16 words.
# Each word is filled with probability 0.5
for j in range(0,20):
  for i in range(0,16):
    if random.random() > 0.5:
      c.fillw(i,0x80340000+nrpkt)
      nrpkt += 1
  c.writew()
print(str(nrpkt)+" ("+hex(nrpkt)+") words written")
run()
time.sleep(1)
i=0
# Read the words from the output FIFO
# Please remember that the 256->32 FIFO reverses the order
# of each set of 16 words.
while a.read(xbase+8)==0:
   v1=hex(a.read(xbase+6))
   v2=hex(a.read(xbase+7))
   # print in reversed order
   print(i,v2)
   print(i+1,v1)
   i+=2
