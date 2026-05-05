#!/usr/bin/python3
for fname in ("output1.txt", "output2.txt"):
    print("Checking "+fname)
    fin = open(fname)
    count = 0
    while True:
      ln = fin.readline()
      if not ln:
         break
      cur = int(ln)
      if count > 0:
         if cur - prev != 1:
            print("Error: "+str(cur)+" after "+str(prev))
            break
      prev = cur
      count += 1
    print("Tested "+str(count)+ " cases without error")

  
