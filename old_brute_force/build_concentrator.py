#!/usr/bin/python

# This application prepares the LUT for data aggregator for CBM readout chain
import numpy as np
import re 

class concentr_builder:
  def __init__(self, foutname,finname):
    self.fout = open(foutname,"wt")
    self.rout = {} # The first configuration giving the particular permutation
    with open(finname,"rt") as fin:
      for l in fin.readlines():
        nr,perm=l.split(":")
        perm=perm.strip()
        prev = self.rout.get(perm,'')
        if prev == '':
           self.rout[perm] = nr

  def build(self):
    # Iterate over the possible combinations of "data available" bits in the
    # 8-word input sets:
    for self.dav_i in range(0,1<<8):
      self.dav = np.zeros(8,dtype=np.uint8)
      for i in range(0,8):
        self.dav[i] = ((self.dav_i & (1<<i)) != 0)
      # Iterate over possible values of "predicted output word occupancy"
      for self.occup in range(0,8):
        # Now perform the analysis
        self.analyze()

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
            # If output record is full, write to assembly record
            astb[wrd2w] = 1
         else:
            # If output record is not full yet, write to output record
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
    #print(permkey)
    r = re.compile(permkey)
    match_keys =  [k for k in self.rout.keys() if r.match(k)]
    # Take the first matching configuration
    conf = self.rout[match_keys[0]]
    # Currently we print the results, (but finally we should generate the VHDL
    # definition of the lookup table)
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

ab = concentr_builder("concentr_conf.txt","rout88.txt")
ab.build()

