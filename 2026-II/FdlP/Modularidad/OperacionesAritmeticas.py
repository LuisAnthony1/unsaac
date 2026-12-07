# Universidad Nacional de San Antonio Abad del Cusco
# Departamento Academico de Informatica
# Fundamentos de Programacion
# Luis Anthony Mamani Mescco
# --------------------------------------------------
# Programa: OperacionesAritmeticas.py

import MiLibreria

# Modulo Linea decorativa repetida N veces
def Line(C, N):
    return C * N

# Modulo Presentacion institucional del programa
def Presentacion():
    L = len("Universidad Nacional de San Antonio Abad del Cusco")
    print(Line("-", L + 4))
    print("| Universidad Nacional de San Antonio Abad del Cusco |")
    print(Line("-", L + 4))
    print("| Autor: Luis Anthony Mamani Mescco                  |")
    print(Line("-", L + 4))
    print(f"| {'Programa: Operaciones Aritmeticas'.ljust(L)} |")
    print(Line("-", L + 4))

# Modulo Maximo comun divisor de dos enteros por Euclides
def MCD(A, B):
    A = abs(A)
    B = abs(B)
    while B != 0:
        A, B = B, A % B
    return A

# Modulo Minimo comun multiplo reutilizando MCD
def MCM(A, B):
    if A == 0 or B == 0:
        return 0
    return abs(A * B) // MCD(A, B)

# Modulo Descomponer un entero positivo en factores primos
def FactoresPrimos(N):
    factores = []
    d = 2
    while d * d <= N:
        while N % d == 0:
            factores.append(d)
            N = N // d
        d = d + 1
    if N > 1:
        factores.append(N)
    return factores

# Modulo Verificar si una fraccion es indeterminada
def EsIndeterminado(R):
    return R[1] == 0

# Modulo Simplificar y normalizar una fraccion a su minima expresion
def Simplificar(R):
    N, D = R
    if D == 0:
        return (0, 0)
    if N == 0:
        return (0, 1)
    if D < 0:
        N = -N
        D = -D
    g = MCD(N, D)
    return (N // g, D // g)

# Modulo Sumar dos fracciones y simplificar el resultado
def SumarFracciones(R1, R2):
    if EsIndeterminado(R1) or EsIndeterminado(R2):
        return (0, 0)
    N = R1[0] * R2[1] + R2[0] * R1[1]
    D = R1[1] * R2[1]
    return Simplificar((N, D))

# Modulo Restar dos fracciones reutilizando la suma con el opuesto
def RestarFracciones(R1, R2):
    if EsIndeterminado(R1) or EsIndeterminado(R2):
        return (0, 0)
    return SumarFracciones(R1, (-R2[0], R2[1]))

# Modulo Multiplicar dos fracciones y simplificar el resultado
def MultiplicarFracciones(R1, R2):
    if EsIndeterminado(R1) or EsIndeterminado(R2):
        return (0, 0)
    N = R1[0] * R2[0]
    D = R1[1] * R2[1]
    return Simplificar((N, D))

# Modulo Dividir dos fracciones controlando la division entre cero
def DividirFracciones(R1, R2):
    if EsIndeterminado(R1) or EsIndeterminado(R2) or R2[0] == 0:
        return (0, 0)
    N = R1[0] * R2[1]
    D = R1[1] * R2[0]
    return Simplificar((N, D))

# Modulo Elevar una fraccion a un exponente entero positivo, cero o negativo
def PotenciaFraccion(R, Exponente):
    if EsIndeterminado(R):
        return (0, 0)
    N, D = Simplificar(R)
    if Exponente == 0:
        if N == 0:
            return (0, 0)
        return (1, 1)
    if Exponente < 0:
        if N == 0:
            return (0, 0)
        N, D = D, N
        Exponente = -Exponente
    return Simplificar((N ** Exponente, D ** Exponente))

# Modulo Calcular el inverso multiplicativo de una fraccion
def InversoFraccion(R):
    if EsIndeterminado(R) or R[0] == 0:
        return (0, 0)
    return Simplificar((R[1], R[0]))

# Modulo Comparar dos fracciones devolviendo '<', '=' o '>'
def CompararFracciones(R1, R2):
    if EsIndeterminado(R1) or EsIndeterminado(R2):
        return "Indeterminado"
    N1, D1 = Simplificar(R1)
    N2, D2 = Simplificar(R2)
    izq = N1 * D2
    der = N2 * D1
    if izq < der:
        return "<"
    elif izq > der:
        return ">"
    return "="

# Modulo Convertir una fraccion a texto legible
def ATextoFraccion(R):
    if EsIndeterminado(R):
        return "Indeterminado"
    N, D = Simplificar(R)
    if D == 1:
        return str(N)
    return f"{N}/{D}"

# Modulo Convertir una fraccion impropia a representacion de numero mixto
def AFraccionMixta(R):
    if EsIndeterminado(R):
        return "Indeterminado"
    N, D = Simplificar(R)
    if D == 1:
        return str(N)
    if abs(N) < D:
        return f"{N}/{D}"
    signo = "-" if N < 0 else ""
    absN = abs(N)
    entero = absN // D
    resto = absN % D
    return f"{signo}{entero} {resto}/{D}"

# Modulo Convertir un numero mixto a fraccion impropia simplificada
def DeMixtaAFraccion(Entero, N, D):
    if D == 0:
        return (0, 0)
    if D < 0:
        N = -N
        D = -D
    if Entero < 0:
        num = Entero * D - abs(N)
    else:
        num = Entero * D + N
    return Simplificar((num, D))

# Modulo Leer una fraccion desde teclado y devolverla simplificada
def LeerFraccion(Texto):
    print(Texto)
    N = MiLibreria.LeerEntero(-100000, 100000, "  Numerador  : ")
    D = MiLibreria.LeerEntero(-100000, 100000, "  Denominador: ")
    return Simplificar((N, D))

# Modulo Convertir una fraccion a numero decimal
def FraccionADecimal(R):
    if EsIndeterminado(R):
        return None
    N, D = Simplificar(R)
    return N / D

# Modulo Convertir un numero decimal exacto en texto a fraccion simplificada
def DecimalAFraccion(TextoDecimal):
    s = TextoDecimal.strip().replace(",", ".")
    if s == "" or s in ("-", "+", "."):
        return (0, 0)
    signo = 1
    if s[0] == "-":
        signo = -1
        s = s[1:]
    elif s[0] == "+":
        s = s[1:]
    if s.count(".") > 1:
        return (0, 0)
    if "." not in s:
        if not s.isdigit():
            return (0, 0)
        return Simplificar((signo * int(s), 1))
    parte_ent, parte_dec = s.split(".")
    if parte_ent == "":
        parte_ent = "0"
    if parte_dec == "":
        parte_dec = "0"
    if not parte_ent.isdigit() or not parte_dec.isdigit():
        return (0, 0)
    den = 10 ** len(parte_dec)
    num = signo * int(parte_ent + parte_dec)
    return Simplificar((num, den))

# Modulo Convertir un decimal periodico puro o mixto a fraccion generatriz
def DecimalPeriodicoAFraccion(Signo, ParteEntera, NoPeriodica, Periodica):
    if Periodica == "" or not Periodica.isdigit():
        return (0, 0)
    if NoPeriodica != "" and not NoPeriodica.isdigit():
        return (0, 0)
    m = len(NoPeriodica)
    p = len(Periodica)
    den = int("9" * p + "0" * m)
    num_completo = int(NoPeriodica + Periodica)
    num_no_per = int(NoPeriodica) if NoPeriodica != "" else 0
    num_frac = num_completo - num_no_per
    num_total = abs(ParteEntera) * den + num_frac
    return Simplificar((Signo * num_total, den))

# Modulo Convertir un caracter digito (0-9, A-Z) a su valor entero
def DigitoAValor(Caracter):
    c = Caracter.upper()
    if "0" <= c <= "9":
        return ord(c) - ord("0")
    if "A" <= c <= "Z":
        return ord(c) - ord("A") + 10
    return -1

# Modulo Convertir un valor entero (0-35) a su caracter digito
def ValorADigito(Valor):
    if 0 <= Valor <= 9:
        return chr(ord("0") + Valor)
    return chr(ord("A") + Valor - 10)

# Modulo Validar si una cadena representa un numero valido en la base dada
def EsValidoEnBase(NumeroTexto, Base):
    s = NumeroTexto.strip().upper()
    if s == "":
        return False
    if s[0] in ("-", "+"):
        s = s[1:]
    if s == "":
        return False
    for c in s:
        v = DigitoAValor(c)
        if v < 0 or v >= Base:
            return False
    return True

# Modulo Convertir un numero entero de cualquier base (2-36) a base 10
def BaseADecimal(NumeroTexto, BaseOrigen):
    s = NumeroTexto.strip().upper()
    signo = 1
    if s[0] == "-":
        signo = -1
        s = s[1:]
    elif s[0] == "+":
        s = s[1:]
    acum = 0
    for c in s:
        acum = acum * BaseOrigen + DigitoAValor(c)
    return signo * acum

# Modulo Convertir un numero entero en base 10 a cualquier base (2-36)
def DecimalABase(Numero, BaseDestino):
    if Numero == 0:
        return "0"
    signo = "-" if Numero < 0 else ""
    n = abs(Numero)
    digitos = ""
    while n > 0:
        digitos = ValorADigito(n % BaseDestino) + digitos
        n = n // BaseDestino
    return signo + digitos

# Modulo Convertir un numero de cualquier base origen a cualquier base destino
def CambiarBase(NumeroTexto, BaseOrigen, BaseDestino):
    if not EsValidoEnBase(NumeroTexto, BaseOrigen):
        return None
    valor_decimal = BaseADecimal(NumeroTexto, BaseOrigen)
    return DecimalABase(valor_decimal, BaseDestino)

# Modulo Calcular el complemento aritmetico en base 10 de un entero positivo
def ComplementoAritmetico(N):
    n = abs(N)
    k = len(str(n))
    return (10 ** k) - n

# Modulo Calcular complemento a la base B y complemento disminuido (B-1)
def ComplementoEnBase(NumeroTexto, Base):
    s = NumeroTexto.strip().upper()
    if s == "" or s[0] == "-" or not EsValidoEnBase(s, Base):
        return None
    k = len(s)
    val = BaseADecimal(s, Base)
    pot = Base ** k
    c_menos_1 = (pot - 1) - val
    c_base = pot - val
    txt_c_menos_1 = DecimalABase(c_menos_1, Base).rjust(k, "0")
    txt_c_base = DecimalABase(c_base, Base).rjust(k, "0")
    return (txt_c_base, txt_c_menos_1)

# Modulo Calcular el complemento a 1 de un numero binario
def ComplementoUno(Binario):
    s = Binario.strip()
    if not EsValidoEnBase(s, 2) or s[0] in ("-", "+"):
        return None
    res = ""
    for b in s:
        res = res + ("1" if b == "0" else "0")
    return res

# Modulo Calcular el complemento a 2 de un numero binario
def ComplementoDos(Binario):
    c1 = ComplementoUno(Binario)
    if c1 is None:
        return None
    val = BaseADecimal(c1, 2) + 1
    k = len(c1)
    if val >= 2 ** k:
        return DecimalABase(val, 2)
    return DecimalABase(val, 2).rjust(k, "0")

# Modulo Menu principal de categorias
def MenuPrincipal():
    print("\n========= MENU PRINCIPAL - OPERACIONES ARITMETICAS =========")
    print("1. Operaciones con Fracciones")
    print("2. Conversiones Decimal <-> Fraccion")
    print("3. Cambio de Base (Bases 2 a 36)")
    print("4. Complementos Aritmeticos y Binarios")
    print("5. Teoria de Numeros (MCD, MCM, Factores Primos)")
    print("6. Salir del programa")
    return MiLibreria.LeerEntero(1, 6, "Escoge una categoria: ")

# Modulo Submenu de operaciones con fracciones
def MenuFracciones():
    print("\n--- OPERACIONES CON FRACCIONES ---")
    print("1. Sumar")
    print("2. Restar")
    print("3. Multiplicar")
    print("4. Dividir")
    print("5. Potencia de una fraccion")
    print("6. Inverso multiplicativo")
    print("7. Simplificar fraccion")
    print("8. Comparar dos fracciones")
    print("9. Fraccion impropia a numero mixto")
    print("10. Numero mixto a fraccion")
    print("11. Volver al menu principal")
    op = MiLibreria.LeerEntero(1, 11, "Escoge una opcion: ")
    while op != 11:
        if op == 1:
            r1 = LeerFraccion("Primera fraccion")
            r2 = LeerFraccion("Segunda fraccion")
            print(f"Resultado: {ATextoFraccion(r1)} + {ATextoFraccion(r2)} = {ATextoFraccion(SumarFracciones(r1, r2))}")
        elif op == 2:
            r1 = LeerFraccion("Primera fraccion")
            r2 = LeerFraccion("Segunda fraccion")
            print(f"Resultado: {ATextoFraccion(r1)} - {ATextoFraccion(r2)} = {ATextoFraccion(RestarFracciones(r1, r2))}")
        elif op == 3:
            r1 = LeerFraccion("Primera fraccion")
            r2 = LeerFraccion("Segunda fraccion")
            print(f"Resultado: {ATextoFraccion(r1)} * {ATextoFraccion(r2)} = {ATextoFraccion(MultiplicarFracciones(r1, r2))}")
        elif op == 4:
            r1 = LeerFraccion("Primera fraccion")
            r2 = LeerFraccion("Segunda fraccion")
            print(f"Resultado: {ATextoFraccion(r1)} / {ATextoFraccion(r2)} = {ATextoFraccion(DividirFracciones(r1, r2))}")
        elif op == 5:
            r = LeerFraccion("Fraccion base")
            e = MiLibreria.LeerEntero(-10, 10, "Exponente entero (-10 a 10): ")
            print(f"Resultado: ({ATextoFraccion(r)})^{e} = {ATextoFraccion(PotenciaFraccion(r, e))}")
        elif op == 6:
            r = LeerFraccion("Fraccion")
            print(f"Inverso de {ATextoFraccion(r)} = {ATextoFraccion(InversoFraccion(r))}")
        elif op == 7:
            r = LeerFraccion("Fraccion a simplificar")
            print(f"Forma simplificada: {ATextoFraccion(r)}")
        elif op == 8:
            r1 = LeerFraccion("Primera fraccion")
            r2 = LeerFraccion("Segunda fraccion")
            simbolo = CompararFracciones(r1, r2)
            print(f"Comparacion: {ATextoFraccion(r1)} {simbolo} {ATextoFraccion(r2)}")
        elif op == 9:
            r = LeerFraccion("Fraccion impropia")
            print(f"Numero mixto: {AFraccionMixta(r)}")
        elif op == 10:
            ent = MiLibreria.LeerEntero(-10000, 10000, "Parte entera : ")
            n = MiLibreria.LeerEntero(0, 10000, "Numerador    : ")
            d = MiLibreria.LeerEntero(-10000, 10000, "Denominador  : ")
            print(f"Fraccion simplificada: {ATextoFraccion(DeMixtaAFraccion(ent, n, d))}")
        print("\n--- OPERACIONES CON FRACCIONES ---")
        print("1. Sumar | 2. Restar | 3. Multiplicar | 4. Dividir | 5. Potencia")
        print("6. Inverso | 7. Simplificar | 8. Comparar | 9. A mixto | 10. De mixto | 11. Volver")
        op = MiLibreria.LeerEntero(1, 11, "Escoge una opcion: ")

# Modulo Submenu de conversiones entre decimal y fraccion
def MenuConversiones():
    print("\n--- CONVERSIONES DECIMAL <-> FRACCION ---")
    print("1. Fraccion a decimal")
    print("2. Decimal exacto a fraccion")
    print("3. Decimal periodico a fraccion generatriz")
    print("4. Volver al menu principal")
    op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")
    while op != 4:
        if op == 1:
            r = LeerFraccion("Fraccion a convertir")
            dec = FraccionADecimal(r)
            if dec is None:
                print("Resultado: Indeterminado")
            else:
                print(f"{ATextoFraccion(r)} = {dec}")
        elif op == 2:
            txt = input("Ingrese el numero decimal exacto (ej. 0.75 o -2.5): ")
            res = DecimalAFraccion(txt)
            if EsIndeterminado(res):
                print("Error: formato decimal invalido.")
            else:
                print(f"{txt.strip()} = {ATextoFraccion(res)}")
        elif op == 3:
            signo_txt = input("Signo (+ o -): ").strip()
            signo = -1 if signo_txt == "-" else 1
            ent = MiLibreria.LeerEntero(0, 100000, "Parte entera (sin signo): ")
            no_per = input("Parte decimal no periodica (vacio si es puro): ").strip()
            per = input("Parte decimal periodica (ej. 3 para 0.333...): ").strip()
            res = DecimalPeriodicoAFraccion(signo, ent, no_per, per)
            if EsIndeterminado(res):
                print("Error: datos del periodo invalidos.")
            else:
                pref = "-" if signo == -1 else ""
                print(f"{pref}{ent}.{no_per}({per}) = {ATextoFraccion(res)}")
        print("\n--- CONVERSIONES DECIMAL <-> FRACCION ---")
        print("1. Fraccion a decimal | 2. Decimal a fraccion | 3. Periodico a fraccion | 4. Volver")
        op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")

# Modulo Submenu de conversion entre sistemas de numeracion
def MenuBases():
    print("\n--- CAMBIO DE BASE (BASES 2 A 36) ---")
    print("1. Base 10 a otra base (ej. base 2, 8, 16, etc.)")
    print("2. Otra base a base 10")
    print("3. Cualquier base A a cualquier base B (ej. base 4 a base 17)")
    print("4. Volver al menu principal")
    op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")
    while op != 4:
        if op == 1:
            num = MiLibreria.LeerEntero(-1000000000, 1000000000, "Numero entero en base 10: ")
            b_dest = MiLibreria.LeerEntero(2, 36, "Base destino (2 a 36): ")
            print(f"{num} (base 10) = {DecimalABase(num, b_dest)} (base {b_dest})")
        elif op == 2:
            b_orig = MiLibreria.LeerEntero(2, 36, "Base origen (2 a 36): ")
            num_txt = input(f"Numero en base {b_orig}: ").strip().upper()
            if not EsValidoEnBase(num_txt, b_orig):
                print(f"Error: '{num_txt}' contiene digitos invalidos para base {b_orig}.")
            else:
                print(f"{num_txt} (base {b_orig}) = {BaseADecimal(num_txt, b_orig)} (base 10)")
        elif op == 3:
            b_orig = MiLibreria.LeerEntero(2, 36, "Base origen (2 a 36): ")
            num_txt = input(f"Numero en base {b_orig}: ").strip().upper()
            b_dest = MiLibreria.LeerEntero(2, 36, "Base destino (2 a 36): ")
            res = CambiarBase(num_txt, b_orig, b_dest)
            if res is None:
                print(f"Error: '{num_txt}' no es valido en base {b_orig}.")
            else:
                print(f"{num_txt} (base {b_orig}) = {res} (base {b_dest})")
        print("\n--- CAMBIO DE BASE (BASES 2 A 36) ---")
        print("1. Base 10 -> B | 2. Base B -> 10 | 3. Base A -> Base B | 4. Volver")
        op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")

# Modulo Submenu de complementos aritmeticos y binarios
def MenuComplementos():
    print("\n--- COMPLEMENTOS ARITMETICOS Y BINARIOS ---")
    print("1. Complemento aritmetico en base 10 (CA)")
    print("2. Complemento a la base B y disminuido (B-1)")
    print("3. Complemento a 1 y complemento a 2 (binario)")
    print("4. Volver al menu principal")
    op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")
    while op != 4:
        if op == 1:
            n = MiLibreria.LeerEntero(1, 1000000000, "Entero positivo en base 10: ")
            print(f"CA({n}) = {ComplementoAritmetico(n)}")
        elif op == 2:
            b = MiLibreria.LeerEntero(2, 36, "Base del numero (2 a 36): ")
            num_txt = input(f"Numero positivo en base {b}: ").strip().upper()
            res = ComplementoEnBase(num_txt, b)
            if res is None:
                print(f"Error: '{num_txt}' no es valido en base {b}.")
            else:
                print(f"Complemento a {b - 1} (disminuido): {res[1]} (base {b})")
                print(f"Complemento a {b} (a la base)  : {res[0]} (base {b})")
        elif op == 3:
            b_txt = input("Numero binario (solo 0 y 1): ").strip()
            c1 = ComplementoUno(b_txt)
            c2 = ComplementoDos(b_txt)
            if c1 is None:
                print("Error: ingrese solo digitos 0 y 1.")
            else:
                print(f"Binario       : {b_txt}")
                print(f"Complemento 1 : {c1}")
                print(f"Complemento 2 : {c2}")
        print("\n--- COMPLEMENTOS ARITMETICOS ---")
        print("1. CA base 10 | 2. Complemento base B | 3. C1 y C2 binario | 4. Volver")
        op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")

# Modulo Submenu de teoria de numeros
def MenuTeoriaNumeros():
    print("\n--- TEORIA DE NUMEROS ---")
    print("1. Maximo Comun Divisor (MCD)")
    print("2. Minimo Comun Multiplo (MCM)")
    print("3. Descomposicion en factores primos")
    print("4. Volver al menu principal")
    op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")
    while op != 4:
        if op == 1:
            a = MiLibreria.LeerEntero(-1000000, 1000000, "Primer entero : ")
            b = MiLibreria.LeerEntero(-1000000, 1000000, "Segundo entero: ")
            print(f"MCD({a}, {b}) = {MCD(a, b)}")
        elif op == 2:
            a = MiLibreria.LeerEntero(-1000000, 1000000, "Primer entero : ")
            b = MiLibreria.LeerEntero(-1000000, 1000000, "Segundo entero: ")
            print(f"MCM({a}, {b}) = {MCM(a, b)}")
        elif op == 3:
            n = MiLibreria.LeerEntero(2, 10000000, "Entero mayor o igual a 2: ")
            factores = FactoresPrimos(n)
            texto_factores = " * ".join(str(f) for f in factores)
            print(f"{n} = {texto_factores}")
        print("\n--- TEORIA DE NUMEROS ---")
        print("1. MCD | 2. MCM | 3. Factores primos | 4. Volver")
        op = MiLibreria.LeerEntero(1, 4, "Escoge una opcion: ")

# Modulo Ejecucion del programa principal
def Main():
    Presentacion()
    opcion = MenuPrincipal()
    while opcion != 6:
        if opcion == 1:
            MenuFracciones()
        elif opcion == 2:
            MenuConversiones()
        elif opcion == 3:
            MenuBases()
        elif opcion == 4:
            MenuComplementos()
        elif opcion == 5:
            MenuTeoriaNumeros()
        opcion = MenuPrincipal()
    print("\nHasta luego!")

if __name__ == "__main__":
    Main()
