"""
En una base Militar en el desierto hay un Jeep y n bidones de gasolina.
El tanque de gasolina del Jeep tiene la capacidad para un bidón  y además
puede cargar otro bidón. El Jeep puede recorrer D Km con un bidón de
gasolina. Escribir un subprograma que calcule la distancia máxima que
puede recorrer el Jeep.
"""

# Universidad Nacional de San Antonio Abad del Cusco
# Departamento Academico de Informatica
# Luis Anthony Mamani Mescco - 194522
# --------------------------------------------------
# Base Militar
# --------------------------------------------------

def jeep(N,D):
    if N==1:
        return D
    elif N==2:
        return 2*D
    else:
        return jeep(N-1,D)+D/(2*N-1)
    
# Programa principal
N=int(input("Numero de galones de gasolina: "))
D=int(input("La distancia por un galon: "))
print("La distancia maxima recorrida es: ", jeep(N,D))