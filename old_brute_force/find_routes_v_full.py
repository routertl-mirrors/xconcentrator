#!/usr/bin/python
header = """
module bnet_ctrl (input [19:0] sel,
 output reg [31:0] ctrl);
 
 always @(*)
   case (sel)
"""
trailer = """
   default: ctrl = 32'bX;
   endcase
endmodule
"""
def vconv(v):
  line=""
  for c in v:
    if c == -1:
       line += 'x'
       #line += '0'
    elif c == 0:
       line += '0'
    elif c == 1:
       line += '1'
    else:
       raise Exception("Incorrect value for switch control")
  return line

import conc_net as cn
fout=open("bn_ctrl.v","w")
fout.write(header)
# We iterate over possible values of output occupancy and valid flags
for occup in range(0,16):
  print(occup)
  first = occup
  for valid in range(0,1<<16):
    # Find out all necessary routings:
    dest = first
    nin = 0
    routes = []
    for nin in range(0,16):
       if (1<<nin) & valid:
         routes.append((nin,dest))
         dest += 1
         dest %= 16
    v=[-1 for x in range(0,32)]
    #print(routes)
    for r in routes:
      v=cn.join_routes(v,cn.find_route(r[0],r[1]))
    vln = vconv(v)
    fout.write(10*" "+str((1<<16)*occup+valid)+": ctrl = 32'b"+vln+";\n")
fout.write(trailer)
fout.close()

