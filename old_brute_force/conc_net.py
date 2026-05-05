#!/usr/bin/python
#This tool analyses the connectivity between the inputs and outputs in a limited Benes network.

# How we can solve the problem?
# Necessary classes
class bswitch(object):
   def __init__(self,nin,in0,in1,nout,out0,out1,vctrl):
       self.nins=(nin[in0],nin[in1])
       self.nouts = (nout[out0],nout[out1])
       self.vctrl = vctrl
       self.outs=([],[])
       nin[in0].next = (self,0)
       nin[in1].next = (self,1)
       nout[out0].prev = (self,0)
       nout[out1].prev = (self,1)
   def find_outs(self):
       # Prepare the list of available outputs
       self.outs=(self.nouts[0].get_outs(),
                  self.nouts[1].get_outs())
       # Propagate it to the previous node
       for n in self.nins:
          n.set_outs(self.outs[0]+self.outs[1])
   def find_route(self,nout,in_no):
      # This function finds the route to the desired 
      # output. It sets the appropriate vctrl
      # and returns the next node.       
      if nout in self.outs[in_no]:
         self.vctrl.set(0)
         return self.nouts[in_no]
      elif nout in self.outs[1-in_no]:
         self.vctrl.set(1)
         return self.nouts[1-in_no]
      else:
         raise Exception("Routing impossible")
         
class swlayer(object):
   def __init__(self):
       self.switches=[]
   def app(self,*args):
       self.switches.append(bswitch(*args))
       
class snode(object):
   def __init__(self):
      self.next = None
      self.prev = None
      self.outs = []
   def get_outs(self):
      return self.outs
   def set_outs(self,outs):
      self.outs = outs

class vc(object):
   def __init__(self):
     self.val = -1
   def set(self,val):
     self.val = val
   def __repr__(self):
     return(str(self.val))

# Here we create the nodes describing connections
# between switches. Each node stores the list
# of outputs that are accessible from it, and additionally
# references to the output of the previous switch
# and to the input of the next switch (or None if this is the last layer).
n=[]
for i in range(0,5):
   n.append([])
   for j in range(0,16):
     n[i].append(snode())
# In the last layer we fill the list of the outputs with a single number of the output.
for j in range(0,16):
   n[4][j].outs.append(j)

v=[]
for i in range(0,32):
   v.append(vc())
  
sw = 4*[swlayer(),]       
# Build the connectivity map
#   Create the topology
# 1st layer of switches
sw[0].app(n[0],0,1,n[1],0,8,v[0])
sw[0].app(n[0],2,3,n[1],1,9,v[1])
sw[0].app(n[0],4,5,n[1],2,10,v[2])
sw[0].app(n[0],6,7,n[1],3,11,v[3])
sw[0].app(n[0],8,9,n[1],4,12,v[4])
sw[0].app(n[0],10,11,n[1],5,13,v[5])
sw[0].app(n[0],12,13,n[1],6,14,v[6])
sw[0].app(n[0],14,15,n[1],7,15,v[7])
# 2nd layer of switches
sw[1].app(n[1],0,1,n[2],0,4,v[8])
sw[1].app(n[1],2,3,n[2],1,5,v[9])
sw[1].app(n[1],4,5,n[2],2,6,v[10])
sw[1].app(n[1],6,7,n[2],3,7,v[11])
sw[1].app(n[1],8,9,n[2],8,12,v[12])
sw[1].app(n[1],10,11,n[2],9,13,v[13])
sw[1].app(n[1],12,13,n[2],10,14,v[14])
sw[1].app(n[1],14,15,n[2],11,15,v[15])
# 3rd layer of switches
sw[2].app(n[2],0,1,n[3],0,2,v[16])
sw[2].app(n[2],2,3,n[3],1,3,v[17])
sw[2].app(n[2],4,5,n[3],4,6,v[18])
sw[2].app(n[2],6,7,n[3],5,7,v[19])
sw[2].app(n[2],8,9,n[3],8,10,v[20])
sw[2].app(n[2],10,11,n[3],9,11,v[21])
sw[2].app(n[2],12,13,n[3],12,14,v[22])
sw[2].app(n[2],14,15,n[3],13,15,v[23])
# 4th layer of switches 
sw[3].app(n[3],0,1,n[4],0,8,v[24])
sw[3].app(n[3],2,3,n[4],4,12,v[25])
sw[3].app(n[3],4,5,n[4],2,10,v[26])
sw[3].app(n[3],6,7,n[4],6,14,v[27])
sw[3].app(n[3],8,9,n[4],1,9,v[28])
sw[3].app(n[3],10,11,n[4],5,13,v[29])
sw[3].app(n[3],12,13,n[4],3,11,v[30])
sw[3].app(n[3],14,15,n[4],7,15,v[31])

# When the topology is created, we build the conenction map
# It is created from right to left.

for i in range(3,-1,-1):
  for s in sw[i].switches:
     s.find_outs()

# Now we have all the data needed to define routing 
def find_route(nin,nout):
  for i in range(0,32):
     v[i].set(-1)
  #Go through all layers to the desired output
  #Start with the switch associated with the particular node
  
  nn = n[0][nin]
  for lr in range(0,4):
    isw,in_no = nn.next
    nn = isw.find_route(nout,in_no)
  return([x.val for x in v])

def join_routes(v1,v2):
  v=[-1 for i in range(0,32)]
  for i in range(0,32):
    if v1[i] == -1:
       v[i] = v2[i]
    elif v2[i] == -1:
       v[i] = v1[i]
    elif v1[i] == v2[i]:
       v[i] = v1[i]
    else:
       raise Exception("I can't join routes: "+str(v1)+"  and "+str(v2) +
       "\n position:"+str(i)+"values: "+str(v1[i])+" and " +str(v2[i]))
  return v
