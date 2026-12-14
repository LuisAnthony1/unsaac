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

# PROGRAMA PRINCIPAL
N = int(input("Numero de elementos del arreglo: "))
ValorMinimo = int(input("Valor minimo: "))
ValorMaximo = int(input("Valor maximo: "))
A= generarArregloIntervalo(N,ValorMinimo,ValorMaximo)
escribirArreglo(A,N)
print("La suma es ",sumarArreglo(N,A))
valorMayor,posicion=elMayorValor(A,N)
print("El mayor elemento del arreglo es:",valorMayor)
print("En la posicion",posicion)