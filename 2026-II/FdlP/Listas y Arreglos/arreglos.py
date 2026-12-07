# leer un arreglo
def leerArreglo(N):
    print("\nIngrese los valores de la Lista")
    A=[]
    k=0
    while k<N:
        x=int(input("elemento: "))
        A.append(x)
        k+=1
    return A

# escribir arreglo
def escribirArreglo(A):
    k=0
    while k<len(A):
        print(f"Elemento[{k+1}]={A[k]}")
        k+=1
    return

# sumar 2 arreglos
def sumarListas(L1,L2):
    suma=[]
    k=0
    while k<len(L1):
        valor=L1[k]+L2[k]
        suma.append(valor)
        k+=1
    return suma

# multiplicacion escalar de vectores
def multiplicarListas(L1,L2):
    producto=0
    k=0
    while k<len(L1):
        valor=L1[k]*L2[k]
        producto+=valor
        k+=1
    return producto

# escalar por vector
def escalarxVector(x,L):
    producto=[]
    k=0
    while k<len(L):
        valor=x*L[k]
        producto.append(valor)
        k+=1
    return producto
    
# ordenamientos de arreglo ascendente
def ordenarListaAscendente(L):
    arreglo=L
    n=len(arreglo)
    for i in range(n):
        intercambio = False
        for j in range(0,n-i-1):
            if arreglo[j]>arreglo[j+1]:
                arreglo[j],arreglo[j+1]=arreglo[j+1],arreglo[j]
                intercambio = True
            
        if not intercambio:
            break
    return arreglo

def ordenarListaDescendente(L):
    arreglo=L
    n=len(arreglo)
    for i in range(n):
        intercambio = False
        for j in range(0,n-i-1):
            if arreglo[j]<arreglo[j+1]:
                arreglo[j],arreglo[j+1]=arreglo[j+1],arreglo[j]
                intercambio = True
            
        if not intercambio:
            break
    return arreglo
    
# promedio de un arreglo numerico
def promedioLista(L):
    suma=0
    k=0
    while k<len(L):
        suma+=L[k]
        k+=1
    return suma/len(L)

# norma de un arreglo
def norma(L):
    norma=0
    k=0
    while k<len(L):
        norma+=L[k]**2
        k+=1
    return norma**(1/2)

# frecuencia de un arreglo
def frecuencia(L):
    frecuencia={}
    for elemento in L:
        if elemento in frecuencia:
            frecuencia[elemento]+=1
        else:
            frecuencia[elemento] = 1
    return frecuencia

# mayor y menor de una lista
def mayorMenor(L):
    if not L:
        return None,None
    
    mayor=L[0]
    menor=L[0]
    for elemento in L[1:]:
        if elemento > mayor:
            mayor=elemento
        if elemento < menor:
            menor=elemento
    return mayor, menor

# PROGRAMA PRINCIPAL
L1=[1,2,3,4,5,1,5,1,2,3,4,5,1,2,3,4,1,2,3,4,5,1,
    2,1,2,3,4,1,2,3,4,5,1,5,1,2,3,4,5,1,2,3,4,5,
    5,5,1,2,3,4,5,1,1,1,1,1,2,2,2,2,3,3,3,4,4,5]
L2=[9,8,7,6,5]
L3=[1,2,-3,-4,5]

N=10
# print(escribirArreglo(leerArreglo(N)))
# print(escribirArreglo(L2))
# print(multiplicarListas(L2,L3))

n=5
A=leerArreglo(n)
B=leerArreglo(n)
suma=sumarListas(A,B)
multiplicacion=multiplicarListas(A,B)
print("La suma de:")
print(A," y")
print(B," es:")
print(suma)
print()
print("La multiplicacion escalar de:")
print(A," y")
print(B," es:")
print("-> ",multiplicacion)