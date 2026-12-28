# Practica Calificada
# Fundamentos de la programacion
# Luis Anthony Mamani Mescco
# ---------------------------------------------------------------------

# arreglo A relacion de docentes de universidades nacionales 
# arreblo B relacion de docentes de universidades privadas

# MODULOS

def NormalizarArreglo(Arreglo,cantidad):
    ArregloNormalizado = ["profesor"]*cantidad
    CantidadNormalizado = 0
    k = 0
    #print(Arreglo)
    #print()
    while k<cantidad:
        if Arreglo[k] not in ArregloNormalizado:
            ArregloNormalizado[CantidadNormalizado] = Arreglo[k]
            CantidadNormalizado+=1
        k+=1
    return ArregloNormalizado, CantidadNormalizado

def EscribirArreglo(Arreglo, cantidad):
    Arreglo, cantidad = NormalizarArreglo(Arreglo,cantidad)
    k = 0
    while k<cantidad:
        print(f"Arreglo[{k+1}] = {Arreglo[k]}")
        k+=1
    return

# 1. determinar que cantidad de profesionales se dedican a la actividad
# de docencia universitaria

def ContarProfesoresDocencia(Uni1,Cant1, Uni2,Cant2):
    if Cant1>Cant2:
        mayor = Cant1
        menor = Cant2
    else:
        mayor = Cant2
        menor = Cant1
    Docentes = ["profesor"]*mayor
    contador = 0
    k = 0
    j = 0
    while k<Cant1:
        if Uni1[k] not in Docentes:
            Docentes[contador] = Uni1[k] 
            contador+=1
        k+=1
    while j<Cant2:
        if Uni2[j] not in Docentes:
            Docentes[contador] = Uni2[j] 
            contador+=1
        j+=1

    return Docentes, contador
        

# 2. generar un arreglo con la relacion de docentes que enseñan en ambas
# universidades a la vez

def AmbasUniversidades(Uni1,Cant1, Uni2,Cant2):
    DocentesPriYPub = [0]*Cant1
    contador = 0
    k = 0
    while k < Cant1:
        if Uni1[k] in Uni2:
            DocentesPriYPub[k]=Uni1[k]
            contador+=1
        k+=1
    return DocentesPriYPub, contador

# 3. Determinar si hay mas docentes que solo trabajan en universidades
# nacionales o solo universidades privadas

def SoloUnaUniversidad(Uni1,Cant1, Uni2,Cant2):
    SoloUni1 = [0]*Cant1
    cantidadSoloUni1 = 0
    k=0
    while k<Cant1:
        if Uni1[k] not in Uni2:
            SoloUni1[cantidadSoloUni1]=Uni1[k]
            cantidadSoloUni1+=1
        
        k+=1
    return SoloUni1, cantidadSoloUni1
'''
if Uni2[k] not in Uni1:
            SoloUni2[cantidadSoloUni2] = Uni2[k]
            cantidadSoloUni2+=1
            '''
# PROGRAMA PRINCIPAL
ProfesoresPublicos = ["juan", "lucas", "pedro", "juan", "lucas","juan", "lucas", "pedro", "juan", "lucas", "mario", "luis", "arturo"]
cantidadPublicos = 13 # cantidad fija opcional
ProfesoresPrivados = ["pedro", "juan", "lucas","pedro", "juan", "lucas", "mario", "santiago", "felipe"]
cantidadPrivados = len(ProfesoresPrivados) # cantidad fija opcional

ProfesoresPublicos,cantidadPublicos=NormalizarArreglo(ProfesoresPublicos,cantidadPublicos)
ProfesoresPrivados,cantidadPrivados=(ProfesoresPrivados,cantidadPrivados)

print("Arreglo 1 profesores publicos")
EscribirArreglo(ProfesoresPublicos,cantidadPublicos)
print()
print("Arreglo 2 profesores privados")
EscribirArreglo(ProfesoresPrivados,cantidadPrivados)

# ya normalizado las listas
# ejercicio 1: determinar que cantiada de profesioales se dedican a la docencia
print()
print("EJERCICIO 1")
docentes,cantidadDocentes = ContarProfesoresDocencia(ProfesoresPublicos,cantidadPublicos,ProfesoresPrivados,cantidadPrivados)
print("Cantidad de profesionales que se dedican a la docencia",cantidadDocentes)
print("Y ellos son: ")
EscribirArreglo(docentes,cantidadDocentes)

# Ejercicio 2: Docentes que se dedican a ambas docensias en publica y privada
print()
print("EJERCICIO 2")
DocentesEnAmbasUniversidades, cantidadDocentesEnAmbasUniversidades = AmbasUniversidades(ProfesoresPublicos,cantidadPublicos,ProfesoresPrivados,cantidadPrivados)
print("Los docentes que enseñan en ambas universidades son",cantidadDocentesEnAmbasUniversidades)
EscribirArreglo(DocentesEnAmbasUniversidades,cantidadDocentesEnAmbasUniversidades)

# Ejercicio 3: Solo Nacionales y Solo privados
print()
print("EJERCICIO 3")
UniversidadPublica, cantidadUniversidadPublica = SoloUnaUniversidad(ProfesoresPublicos,cantidadPublicos, ProfesoresPrivados,cantidadPrivados)
print("Solo los Docentes que enseñan en universidades Nacionales son", cantidadUniversidadPublica)
EscribirArreglo(UniversidadPublica, cantidadUniversidadPublica)
print()
UniversidadPrivada, cantidadUniversidadPrivada = SoloUnaUniversidad(ProfesoresPrivados,cantidadPrivados,ProfesoresPublicos,cantidadPublicos)
print("Solo los Docentes que enseñan en universidades Privadas son", cantidadUniversidadPublica)
EscribirArreglo(UniversidadPrivada, cantidadUniversidadPrivada)
