time = 0
x1 = 0
x2 = 0
out = 0
x3 = -1 

voltage = -0.5
while time < 10:
    print(f"{time}\t{x1}\t{x2}\t{out}\t{x3}") 
    x1 = voltage - x3
    x2 += x1
    if x2 > 0:
        out = 1
        x3 = 1
    else:
        out = 0
        x3 = -1
    time += 1
