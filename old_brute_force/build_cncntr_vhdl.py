#!/usr/bin/python

# This application prepares the VHDL implementation of LUT for data concentrator for CBM readout chain
import numpy as np
import re 

class concentr_builder:
  def __init__(self, foutname,fvhdlname,finname):
    self.fout = open(foutname,"wt")
    self.fvhd = open(fvhdlname,"wt")
    self.rout = {} # The first configuration giving the particular permutation
    self.size = 0
    with open(finname,"rt") as fin:
      for l in fin.readlines():
        nr,perm=l.split(":")
        perm=perm.strip()
        prev = self.rout.get(perm,'')
        if prev == '':
           self.rout[perm] = nr

  def vhdl_header(self,length):
    vh = """\
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package concentrator_lut_pkg is

   type T_CTRL_LUT is array( natural range <> ) of std_logic_vector({0:} downto 0);

   constant NOF_SWITCHES : integer := 12;
   constant FIRST_SWITCH_IN_LAYER1 : integer := 4;
   constant FIRST_SWITCH_IN_LAYER2 : integer := 8;

   constant c_ctrl_lut : T_CTRL_LUT({1:} downto 0) := (
""".format(length-1, self.size-1)
    self.fvhd.write(vh)
      
  def vhdl_trailer(self,length):
    vh = "      others => \""
    vh += ("{0:0"+str(length)+"b}").format(0) + "\"\n"
    vh += """
      );
end concentrator_lut_pkg;

package body concentrator_lut_pkg is
end concentrator_lut_pkg;
""" 
    self.fvhd.write(vh)
   
  def build(self):
    # Calculate the length of the LUT
    self.size = (1<<8)*8 
    # Generate the header of the VHDL file
    self.vhdl_header(12+8+8+1) 
    # Iterate over the possible combinations of "data available" bits in the
    # 6-word input sets:
    for self.dav_i in range(0,1<<8):
      self.dav = np.zeros(8,dtype=np.uint8)
      for i in range(0,8):
        self.dav[i] = ((self.dav_i & (1<<i)) != 0)
      # Iterate over possible values of "predicted output word occupancy"
      for self.occup in range(0,8):
        # Now perform the analysis
        self.analyze()
    # Generate the trailer of the VHDL file
    self.vhdl_trailer(12+8+8+1)

  def analyze(self):
    # This function performs the analyse for previously set parameters,
    # stored in dav_i, dav and occup fields
    # Initially we set write strobes and assembly strobes to all zeroes:
    wstb = np.zeros(8,dtype=np.uint8)
    astb = np.zeros(8,dtype=np.uint8)
    # Output strobe is also set to 0
    ostb = 0
    # The word to be filled in the output record is based on predicted occupancy
    wrd2w =  self.occup
    # Now browse dav, prepare the permutation pattern and generate the strobes
    # Initialize the permutation pattern to "don't care" ('.')
    perm = ['.','.','.','.','.','.','.','.']
    for i in range(0,8):
      if self.dav[i]:
         perm[wrd2w] = str(i)
         if ostb == 1:
            # If output record is full, write to auxiliary record
            astb[wrd2w] = 1
         else:
            # If output record is not full yet, write to final record
            wstb[wrd2w] = 1
         wrd2w += 1
         if wrd2w == 8:
            # The record is filled, generate the output strobe!
            ostb = 1
            # We start filling the assembly record from word 0
            wrd2w = 0
    occup = wrd2w
    # Find the first switch configuration matching the required permutation
    permkey = ''.join(perm)
    r = re.compile(permkey)
    match_keys =  [k for k in self.rout.keys() if r.match(k)]
    # Take the first matching configuration
    conf = self.rout[match_keys[0]]
    # Now we generate a single value for the look up table...
    # calculate the address:
    addr = self.dav_i * 8 + self.occup
    # calculate the value in the table    
    val = 0
    pos = 0
    # 12 bits of switches at the least significant bits
    val =  int(conf,16) & ((1<<12) -1)
    pos += 12
    # 8 bits of auxiliary strobes
    for i in range(0,8):
        if astb[i]==1:
           val |= (1 << pos)
        pos += 1
    # 8 bits of final strobes
    for i in range(0,8):
        if wstb[i]==1:
           val |= (1 << pos)
        pos += 1
    # 1 bit for output strobe
    if ostb:
       val |= (1 << pos)
    pos += 1
    # Write the definition of the value:
    vl = "     16#"+hex(addr)[2:]+"# => \"" + ("{0:0"+str(pos)+"b}").format(val) + "\",\n"
    self.fvhd.write(vl)
    ol = "dav:"
    for d in self.dav:
      ol += str(d)
    ol += ", occ="+str(self.occup) +" => perm:"
    for d in perm:
      ol += str(d)
    ol += ", sw=0x" + conf
    ol += ", wstb:"
    for d in wstb:
      ol += str(d)
    ol += ", astb:"
    for d in astb:
      ol += str(d)
    ol += ", ostb:"+str(ostb)+", nxtocc:"+str(occup)
    ol += "\n"
    self.fout.write(ol)

ab = concentr_builder("concentr_conf.txt","concentrator_lut_pkg.vhd","rout88.txt")
ab.build()

