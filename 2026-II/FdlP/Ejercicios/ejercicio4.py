h=int(input("DIGITA LA HORA: "))
m=int(input("DIGITA LOS MINUTOS: "))
s=int(input("DIGITA LOS SEGUNDOS: "))
s=s+1
if s==60:
    s=00
    m=m+1
    if  m==60:
        m=00
        h=h+1
        if h==24:
            h==00
print(h,":",m,":",s)

    


