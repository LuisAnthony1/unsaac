N=int(input("DIGITA TU EDAD: "))
if 0<=N<=7:
    print("BEBE")
elif 8<=N<=11:
    print("NIÑO")
elif 11<=N<=13:
    print("PRE ADOLECENTE")
elif 14<=N<=18:
    print("ADOLECENTE")
elif 19<=N<=30:
    print("JOVEN")
elif 31<=N<=50:
    print("ADULTO")
else:
    print("UTILIZA PAÑAL")