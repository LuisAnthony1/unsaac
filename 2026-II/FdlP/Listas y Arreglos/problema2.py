import random

# leer un arreglo
def leerArreglo(N):
    print("\nIngrese los valores de la Lista")
    A = [0]*100
    k = 0
    while k < N:
        x = int(input("elemento: "))
        A[k] = x
        k += 1
    return A

# escribir arreglo
def escribirArreglo(A, N):
    k = 0
    while k < N:
        print(f"Elemento[{k+1}]={A[k]}")
        k += 1
    return

# sumar 2 arreglos
def sumarListas(L1, L2, N):
    suma = [0]*100
    k = 0
    while k < N:
        suma[k] = L1[k] + L2[k]
        k += 1
    return suma

# multiplicacion escalar de vectores
def multiplicarListas(L1, L2, N):
    producto = 0
    k = 0
    while k < N:
        valor = L1[k] * L2[k]
        producto += valor
        k += 1
    return producto

# escalar por vector
def escalarxVector(x, L, N):
    producto = [0]*100
    k = 0
    while k < N:
        producto[k] = x * L[k]
        k += 1
    return producto

# inicializar arregl con valor
def inicializarArreglo(N,Valor):
    A = [0]*100
    K = 0
    while K<N:
        A[K] = Valor
        K += 1
    return A

# generar arreglo con ramdom
def generarArregloRamdom(N,Valor):
    A = [0]*100
    K = 0
    while K<N:
        A[K] = random.randint(0,Valor)
        K += 1
    return A

# generar arreglo con random con rango min y max
def generarArregloIntervalo(N,vmin,vmax):
    A = [0]*100
    K = 0
    while K<N:
        A[K] = random.randint(vmin,vmax)
        K += 1
    return A

# sumar los valores de un arreglo
def sumarArreglo(N,L):
    suma=0
    k=0
    while k<N:
        suma+=L[k]
        k+=1
    return suma

def promedio(L,N):
    suma=0
    k=0
    while k<N:
        suma+=L[k]
        k+=1
    return suma/N

def promedioredondeado(L,N):
    suma=0
    k=0
    while k<N:
        suma+=L[k]
        k+=1
    return round(suma/N)

def elMayorValor(L,N):
    mayor=L[0]
    k=0
    while k<N:
        if L[k]>mayor:
            mayor = L[k]
        k+=1
    return mayor

# ubicaion del mayor
def elMayorValor(L,N):
    mayor=L[0]
    ubicacion=0
    k=0
    while k<N:
        if L[k]>mayor:
            mayor = L[k]
            ubicacion=k
        k+=1
    return mayor,ubicacion

def busquedaSecuencial(A,N,X):
    Mensaje="No esta"
    k=0
    while k<N:
        if A[k]==X:
            Mensaje="Si esta"
        k+=1
    return Mensaje

def busquedaSecuencial1(A,N,X):
    Mensaje=False
    k=0
    while k<N:
        if A[k]==X:
            Mensaje=True
        k+=1
    return Mensaje

def busquedaSecuencial2(A,N,X):
    poscision=-1
    k=0
    while k<N:
        if A[k]==X:
            poscision=k+1
        k+=1
    return poscision

def contadorDeMayoresAlPromedio(A,N,promedio):
    contadorDeMayores=0
    k=0
    while k<N:
        if promedio<A[k]:
            contadorDeMayores+=1
        k+=1
    return contadorDeMayores

def contadorDeMenoresAlPromedio(A,N,promedio):
    contadorDeMenores=0
    k=0
    while k<N:
        if promedio>A[k]:
            contadorDeMenores+=1
        k+=1
    return contadorDeMenores

def contadorDeIgualesAlPromedio(A,N,promedio):
    contadorDeIguales=0
    k=0
    while k<N:
        if promedio==A[k]:
            contadorDeIguales+=1
        k+=1
    return contadorDeIguales

def contarValores(N,A):
    positivos=0
    negativos=0
    cero=0
    k=0
    while k<N:
        if A[k]<=0:
            if A[k]<0:
                negativos+=1
            else:
                cero+=1
        else:
            positivos+=1
        k+=1
    return positivos,negativos,cero

#falta implementar
def generarArregloIntervaloSinDuplicados(N,vmin,vmax):
    A = [0]*100
    K = 0
    while K<N:
        A[K] = random.randint(vmin,vmax)
        K += 1
    return A

def interseccionArreglos(N,A,M,B):
    interseccion=[]
    return
    

# PROGRAMA PRINCIPAL
N = 20
ValorMinimo = -50
ValorMaximo = 50
A = generarArregloIntervalo(N,ValorMinimo,ValorMaximo)
escribirArreglo(A,N)
positivos,negativos ,cero = contarValores(N,A)
print()
print("Positivos =",positivos)
print("Negativos =",negativos)
print("Ceros =",cero)