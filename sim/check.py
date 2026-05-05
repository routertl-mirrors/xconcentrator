#!/usr/bin/python3
fin = open("output.txt")
count = 0
while True:
  ln = fin.readline()
  if not ln:
     break
  cur = int(ln)
  if count > 0:
     if cur - prev != 1:
        print("Error: "+str(cur)+" after "+str(prev))
        exit(1)
  prev = cur
  count += 1
print("Tested "+str(count)+ " cases without error")

  
