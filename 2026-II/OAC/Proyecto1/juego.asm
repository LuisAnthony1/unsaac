; Programa: juego.asm
; Compilación: ~$ nasm -f elf64 juego.asm
;      Linkeado: ~$ ld juego.o -o juego
;     Ejecución: ~$ ./juego

default rel

%define RESET    27,"[0m"
%define ROJO     27,"[1;31m"
%define VERDE    27,"[1;32m"
%define AMARILLO 27,"[1;33m"
%define AZUL     27,"[1;34m"
%define MAGENTA  27,"[1;35m"
%define CIAN     27,"[1;36m"

SYS_READ         equ 0
SYS_WRITE        equ 1
SYS_OPEN         equ 2
SYS_CLOSE        equ 3
SYS_POLL         equ 7
SYS_RT_SIGACTION equ 13
SYS_IOCTL        equ 16
SYS_NANOSLEEP    equ 35
SYS_FORK         equ 57
SYS_EXECVE       equ 59
SYS_TIME         equ 201
SYS_CLOCK_GET    equ 228
SYS_EXIT_GROUP   equ 231

O_CREAT_APPEND   equ 0x441              ; O_WRONLY | O_CREAT | O_APPEND
PERMISOS         equ 420                ; 0644
ZONA_HORARIA     equ -18000             ; Perú UTC-5

GUARDAR_DERROTAS equ 1                  ; 1 = también registra partidas perdidas

INBUF_TAM        equ 512
LINEA_TAM        equ 64
ARCH_TAM         equ 65536
MAX_LINEAS       equ 1000

%macro PRINT 1
    lea rsi, [%1]
    call imprimir_cad
%endmacro

%macro PRINTN 1
    mov rdi, %1
    call imprimir_numero
%endmacro

section .data
    cls             db 27,"[2J",27,"[H",0
    nl              db 10,0

    menu_txt        db CIAN,"╔═════════════════════════════╗",10
                    db "║",AMARILLO,"      ADIVINA EL NÚMERO      ",CIAN,"║",10
                    db "╠═════════════════════════════╣",10
                    db "║",RESET,"  1. Modo Clásico            ",CIAN,"║",10
                    db "║",RESET,"  2. Modo Contrarreloj       ",CIAN,"║",10
                    db "║",RESET,"  3. Modo Desafío            ",CIAN,"║",10
                    db "║",RESET,"  4. Mostrar Puntuaciones    ",CIAN,"║",10
                    db "║",RESET,"  5. Salir                   ",CIAN,"║",10
                    db "╚═════════════════════════════╝",RESET,10,10,0
    msg_seleccione  db VERDE,"Seleccione: ",RESET,0
    msg_opcion_inv  db ROJO,"Opción inválida. Elija un número del 1 al 5.",RESET,10,0
    msg_adios       db VERDE,"¡Gracias por jugar!",RESET,10,0

    tit_clasico     db CIAN,"══════════════ MODO CLÁSICO ══════════════",RESET,10,10,0
    tit_contra      db CIAN,"════════════ MODO CONTRARRELOJ ════════════",RESET,10,10,0
    tit_desafio     db CIAN,"══════════════ MODO DESAFÍO ══════════════",RESET,10,10,0
    tit_puntos      db CIAN,"══════════════ PUNTUACIONES ══════════════",RESET,10,10,0

    msg_inf         db AMARILLO,"Ingresar el número del límite inferior: ",RESET,0
    msg_sup         db AMARILLO,"Ingresar el número del límite superior: ",RESET,0
    msg_semilla     db AMARILLO,"Ingrese un número para mejorar la aleatoriedad: ",RESET,0
    msg_tiempo_lim  db AMARILLO,"Ingresar el límite de tiempo en segundos: ",RESET,0
    msg_num_int     db AMARILLO,"Ingresar el Número de Intentos permitido: ",RESET,0

    msg_intento     db 10,CIAN,"Intento: ",0
    msg_tiempo      db MAGENTA,"Tiempo restante: ",0
    msg_segundos    db " segundos",RESET,10,0
    msg_seg_sn      db " segundos",RESET,0
    col_magenta     db MAGENTA,0
    msg_restantes   db " intentos restantes",RESET,10,0
    msg_entre1      db "Entre un número (entre ",0
    msg_y           db " y ",0
    msg_entre2      db "): ",0
    msg_mayor       db AZUL,"El número es Mayor",RESET,10,0
    msg_menor       db AZUL,"El número es Menor",RESET,10,0

    msg_invalido    db ROJO,"Entrada inválida. Ingrese solo números enteros positivos.",RESET,10,0
    msg_rango_inv   db ROJO,"El límite superior debe ser mayor que el límite inferior.",RESET,10,0
    msg_fuera       db ROJO,"El número está fuera del rango.",RESET,10,0
    msg_cero        db ROJO,"El valor debe ser mayor que cero.",RESET,10,0

    msg_exito       db 10,VERDE,"¡FELICIDADES! Adivinaste el número.",RESET,10,0
    msg_yerro       db 10,ROJO,"¡FALLASTE! Se agotaron los intentos.",RESET,10,0
    msg_sin_tiempo  db 10,ROJO,"¡FALLASTE! Se acabó el tiempo.",RESET,10,0
    msg_generado    db "Número aleatorio generado: ",0
    msg_total       db "Total de intentos: ",0
    msg_puntaje     db "Puntaje: ",0
    msg_puntos      db " puntos",10,0
    msg_tiempo_fin  db "Tiempo restante: ",0
    msg_seg_fin     db " segundos",10,0
    msg_enter       db 10,AMARILLO,"Presione ENTER para continuar",RESET,0

    msg_mejor       db VERDE,"MEJOR PUNTAJE: ",0
    msg_peor        db ROJO,"PEOR PUNTAJE: ",0
    col_amarillo    db AMARILLO,0
    col_reset       db RESET,10,0
    msg_sin_puntos  db AMARILLO,"No hay puntuaciones registradas todavía.",RESET,10,0

    esc_subir       db 27,"7",27,"[1A",13,27,"[2K",0
    esc_volver      db 27,"8",0

    nom_clasico     db "Modo Clásico",0
    nom_contra      db "Modo Contrarreloj",0
    nom_desafio     db "Modo Desafío",0
    tabla_modos     dq nom_clasico, nom_contra, nom_desafio

    s_intentos      db " - Intentos: ",0
    s_promedio      db " - Promedio: ",0
    s_fecha         db " - Fecha: ",0
    s_rango         db " - Rango: ",0
    archivo         db "puntos.txt",0
    str_buscar      db "Intentos: "

    bel             db 7,0
    ts_corto        dq 0, 120000000
    ts_largo        dq 0, 600000000
    sa_ignorar      dq 1, 0, 0, 0
    pfd             dd 0
                    dw 1, 0

    ruta_player     db "/usr/bin/canberra-gtk-play",0
    arg_player      db "canberra-gtk-play",0
    arg_f           db "-f",0
    snd_exito       db "/usr/share/sounds/freedesktop/stereo/complete.oga",0
    snd_error       db "/usr/share/sounds/freedesktop/stereo/suspend-error.oga",0
    argv_snd        dq arg_player, arg_f, 0, 0

section .bss
    inbuf           resb INBUF_TAM
    inpos           resq 1
    inlen           resq 1
    linea           resb LINEA_TAM + 1
    numbuf          resb 32
    salida          resb 256
    envp            resq 1

    limite_inf      resq 1
    limite_sup      resq 1
    semilla         resq 1
    secreto         resq 1
    intentos        resq 1
    permitidos      resq 1
    tiempo_limite   resq 1
    ultimo_seg      resq 1
    ts_inicio       resq 2
    ts_ahora        resq 2

    arch_buf        resb ARCH_TAM
    arch_len        resq 1
    lin_ptr         resq MAX_LINEAS
    lin_len         resq MAX_LINEAS
    lin_int         resq MAX_LINEAS

section .text
    global _start

_start:
    mov rax, [rsp]
    lea rbx, [rsp + rax*8 + 16]
    mov [envp], rbx

    mov eax, SYS_RT_SIGACTION           ; SIGCHLD ignorado: sin procesos zombie
    mov edi, 17
    lea rsi, [sa_ignorar]
    xor edx, edx
    mov r10d, 8
    syscall

; ================================ MENÚ ===================================
menu_principal:
    call limpiar_pantalla
    PRINT menu_txt
.leer:
    PRINT msg_seleccione
    call leer_numero
    cmp rax, 1
    je .clasico
    cmp rax, 2
    je .contrarreloj
    cmp rax, 3
    je .desafio
    cmp rax, 4
    je .puntuaciones
    cmp rax, 5
    je .salir
    PRINT msg_opcion_inv
    jmp .leer
.clasico:
    call modo_clasico
    jmp menu_principal
.contrarreloj:
    call modo_contrarreloj
    jmp menu_principal
.desafio:
    call modo_desafio
    jmp menu_principal
.puntuaciones:
    call mostrar_puntuaciones
    jmp menu_principal
.salir:
    PRINT msg_adios
salir:
    mov eax, SYS_EXIT_GROUP
    xor edi, edi
    syscall

; ============================ MODO CLÁSICO ===============================
modo_clasico:
    call limpiar_pantalla
    PRINT tit_clasico
    call pedir_rango
    call generar_aleatorio
    mov qword [intentos], 0
.ciclo:
    call mostrar_num_intento
    call leer_intento
    inc qword [intentos]
    call dar_pista
    test eax, eax
    jnz .ciclo

    PRINT msg_exito
    call sonido_exito
    call mostrar_resumen
    call mostrar_puntaje
    xor edi, edi
    mov rsi, [intentos]
    mov rdx, [intentos]
    mov ecx, 'i'
    call guardar_puntaje
    call esperar_enter
    ret

; ========================== MODO CONTRARRELOJ ============================
modo_contrarreloj:
    push rbx
    push r12
    call limpiar_pantalla
    PRINT tit_contra
    call pedir_rango
    lea rdi, [msg_tiempo_lim]
    call pedir_positivo
    mov [tiempo_limite], rax
    call generar_aleatorio
    mov qword [intentos], 0

    mov eax, SYS_CLOCK_GET
    mov edi, 1                          ; CLOCK_MONOTONIC
    lea rsi, [ts_inicio]
    syscall

.ciclo:
    call restante_ms
    cmp rax, 0
    jle .sin_tiempo
    call ms_a_seg
    mov [ultimo_seg], rax
    call mostrar_num_intento
    PRINT msg_tiempo
    PRINTN [ultimo_seg]
    PRINT msg_segundos
    call imprimir_prompt

.esperar:
    mov rax, [inpos]                    ; ¿ya hay datos en el buffer?
    cmp rax, [inlen]
    jb .hay_entrada
    call restante_ms
    cmp rax, 0
    jle .agotado
    mov rbx, rax
    call ms_a_seg
    mov r12, rax
    cmp rax, [ultimo_seg]
    je .poll
    mov [ultimo_seg], rax
    mov rdi, rax
    call actualizar_tiempo
.poll:
    lea rax, [r12 - 1]                  ; espera hasta el siguiente cambio de segundo
    imul rax, rax, 1000
    mov rdx, rbx
    sub rdx, rax
    mov eax, SYS_POLL
    lea rdi, [pfd]
    mov esi, 1
    syscall
    cmp rax, 0
    jg .hay_entrada
    jmp .esperar

.hay_entrada:
    call leer_numero
    mov rbx, rax
    call restante_ms
    cmp rax, 0
    jle .sin_tiempo
    cmp rbx, -1
    je .invalido
    cmp rbx, [limite_inf]
    jb .fuera
    cmp rbx, [limite_sup]
    ja .fuera
    inc qword [intentos]
    mov rax, rbx
    call dar_pista
    test eax, eax
    jnz .ciclo

    call restante_ms
    call ms_a_seg
    mov rbx, rax
    PRINT msg_exito
    call sonido_exito
    call mostrar_resumen
    PRINT msg_tiempo_fin
    PRINTN rbx
    PRINT msg_seg_fin
    call mostrar_puntaje
    mov edi, 1
    mov rsi, [intentos]
    mov rdx, rbx
    mov ecx, 's'
    call guardar_puntaje
    jmp .fin

.invalido:
    PRINT msg_invalido
    jmp .ciclo
.fuera:
    PRINT msg_fuera
    jmp .ciclo

.agotado:
    xor edi, edi
    call actualizar_tiempo
.sin_tiempo:
    call vaciar_entrada
    PRINT nl
    PRINT msg_sin_tiempo
    call sonido_error
    call mostrar_resumen
    PRINT msg_tiempo_fin
    PRINTN 0
    PRINT msg_seg_fin
%if GUARDAR_DERROTAS
    mov edi, 1
    mov rsi, [intentos]
    xor edx, edx
    mov ecx, 's'
    call guardar_puntaje
%endif
.fin:
    call esperar_enter
    pop r12
    pop rbx
    ret

; ============================ MODO DESAFÍO ===============================
modo_desafio:
    call limpiar_pantalla
    PRINT tit_desafio
    call pedir_rango
    lea rdi, [msg_num_int]
    call pedir_positivo
    mov [permitidos], rax
    call generar_aleatorio
    mov qword [intentos], 0
.ciclo:
    mov rax, [intentos]
    cmp rax, [permitidos]
    jae .fallo
    call mostrar_num_intento
    PRINT col_magenta
    mov rdi, [permitidos]
    sub rdi, [intentos]
    call imprimir_numero
    PRINT msg_restantes
    call leer_intento
    inc qword [intentos]
    call dar_pista
    test eax, eax
    jnz .ciclo

    PRINT msg_exito
    call sonido_exito
    call mostrar_resumen
    call mostrar_puntaje
    mov edi, 2
    mov rsi, [intentos]
    mov rdx, [intentos]
    mov ecx, 'i'
    call guardar_puntaje
    jmp .fin
.fallo:
    PRINT msg_yerro
    call sonido_error
    call mostrar_resumen
%if GUARDAR_DERROTAS
    mov edi, 2
    mov rsi, [intentos]
    mov rdx, [intentos]
    mov ecx, 'i'
    call guardar_puntaje
%endif
.fin:
    call esperar_enter
    ret

; ======================== RUTINAS DE LOS MODOS ===========================
; pedir_rango: lee límite inferior, superior (inf < sup) y la semilla
pedir_rango:
.otra:
    lea rdi, [msg_inf]
    call pedir_numero
    mov [limite_inf], rax
    lea rdi, [msg_sup]
    call pedir_numero
    mov [limite_sup], rax
    cmp rax, [limite_inf]
    ja .ok
    PRINT msg_rango_inv
    jmp .otra
.ok:
    lea rdi, [msg_semilla]
    call pedir_numero
    mov [semilla], rax
    ret

; generar_aleatorio: secreto = inf + (mezcla(rdtsc, semilla) mod (sup-inf+1))
generar_aleatorio:
    rdtsc
    shl rdx, 32
    or rax, rdx
    mov rcx, [semilla]
    mov rdx, 0x9E3779B97F4A7C15
    imul rcx, rdx
    xor rax, rcx
    mov rcx, rax
    shr rcx, 30
    xor rax, rcx
    mov rdx, 0xBF58476D1CE4E5B9
    imul rax, rdx
    mov rcx, rax
    shr rcx, 27
    xor rax, rcx
    mov rdx, 0x94D049BB133111EB
    imul rax, rdx
    mov rcx, rax
    shr rcx, 31
    xor rax, rcx
    mov rcx, [limite_sup]
    sub rcx, [limite_inf]
    inc rcx
    xor edx, edx
    div rcx
    add rdx, [limite_inf]
    mov [secreto], rdx
    ret

mostrar_num_intento:
    PRINT msg_intento
    mov rdi, [intentos]
    inc rdi
    call imprimir_numero
    PRINT col_reset
    ret

imprimir_prompt:
    PRINT msg_entre1
    PRINTN [limite_inf]
    PRINT msg_y
    PRINTN [limite_sup]
    PRINT msg_entre2
    ret

; leer_intento: devuelve en rax un número válido dentro del rango
leer_intento:
.otra:
    call imprimir_prompt
    call leer_numero
    cmp rax, -1
    je .invalido
    cmp rax, [limite_inf]
    jb .fuera
    cmp rax, [limite_sup]
    ja .fuera
    ret
.invalido:
    PRINT msg_invalido
    jmp .otra
.fuera:
    PRINT msg_fuera
    jmp .otra

; dar_pista: rax = número del jugador. Devuelve eax = 0 si acertó
dar_pista:
    cmp rax, [secreto]
    je .igual
    jb .mayor
    PRINT msg_menor
    mov eax, 1
    ret
.mayor:
    PRINT msg_mayor
    mov eax, 1
    ret
.igual:
    xor eax, eax
    ret

mostrar_resumen:
    PRINT msg_generado
    PRINTN [secreto]
    PRINT nl
    PRINT msg_total
    PRINTN [intentos]
    PRINT nl
    ret

; puntaje = 110 - 10 * intentos (mínimo 10): menos intentos = más puntos
mostrar_puntaje:
    PRINT msg_puntaje
    mov rax, [intentos]
    imul rax, rax, 10
    mov rdi, 110
    sub rdi, rax
    cmp rdi, 10
    jge .ok
    mov rdi, 10
.ok:
    call imprimir_numero
    PRINT msg_puntos
    ret

; restante_ms: rax = tiempo_limite*1000 - milisegundos transcurridos
restante_ms:
    mov eax, SYS_CLOCK_GET
    mov edi, 1
    lea rsi, [ts_ahora]
    syscall
    mov r8, [ts_ahora]
    sub r8, [ts_inicio]
    imul r8, r8, 1000
    mov rax, [ts_ahora + 8]
    sub rax, [ts_inicio + 8]
    cqo
    mov rcx, 1000000
    idiv rcx
    add rax, r8
    mov rcx, [tiempo_limite]
    imul rcx, rcx, 1000
    sub rcx, rax
    mov rax, rcx
    ret

; ms_a_seg: rax = ceil(rax / 1000)
ms_a_seg:
    add rax, 999
    xor edx, edx
    mov ecx, 1000
    div rcx
    ret

; actualizar_tiempo: rdi = segundos. Reescribe la línea "Tiempo restante"
actualizar_tiempo:
    push rbx
    mov rbx, rdi
    PRINT esc_subir
    PRINT msg_tiempo
    PRINTN rbx
    PRINT msg_seg_sn
    PRINT esc_volver
    pop rbx
    ret

; vaciar_entrada: descarta lo tecleado pendiente (ioctl TCFLSH)
vaciar_entrada:
    mov eax, SYS_IOCTL
    xor edi, edi
    mov esi, 0x540B
    xor edx, edx
    syscall
    mov qword [inpos], 0
    mov qword [inlen], 0
    ret

; ============================== SONIDOS ==================================
sonido_exito:
    push rbx
    lea rdi, [snd_exito]
    call reproducir
    mov ebx, 3
.l:
    PRINT bel
    lea rdi, [ts_corto]
    call dormir
    dec ebx
    jnz .l
    pop rbx
    ret

sonido_error:
    push rbx
    lea rdi, [snd_error]
    call reproducir
    mov ebx, 2
.l:
    PRINT bel
    lea rdi, [ts_largo]
    call dormir
    dec ebx
    jnz .l
    pop rbx
    ret

dormir:
    mov eax, SYS_NANOSLEEP
    xor esi, esi
    syscall
    ret

; reproducir: rdi = ruta del sonido. Proceso hijo con fork + execve
reproducir:
    push rbx
    mov rbx, rdi
    mov eax, SYS_FORK
    syscall
    test rax, rax
    jnz .padre
    mov eax, SYS_CLOSE
    mov edi, 1
    syscall
    mov eax, SYS_CLOSE
    mov edi, 2
    syscall
    lea rax, [argv_snd]
    mov [rax + 16], rbx
    mov eax, SYS_EXECVE
    lea rdi, [ruta_player]
    lea rsi, [argv_snd]
    mov rdx, [envp]
    syscall
    mov eax, SYS_EXIT_GROUP
    xor edi, edi
    syscall
.padre:
    pop rbx
    ret

; ======================== ARCHIVO DE PUNTAJES ============================
; guardar_puntaje: rdi = modo (0,1,2), rsi = intentos, rdx = promedio, rcx = unidad
guardar_puntaje:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    lea rax, [tabla_modos]
    mov rsi, [rax + rdi*8]
    lea rdi, [salida]
    call copiar_cad
    lea rsi, [s_intentos]
    call copiar_cad
    mov rax, r12
    call utoa
    lea rsi, [s_promedio]
    call copiar_cad
    mov rax, r13
    call utoa
    mov [rdi], r14b
    inc rdi
    lea rsi, [s_fecha]
    call copiar_cad
    call formatear_fecha
    lea rsi, [s_rango]
    call copiar_cad
    mov rax, [limite_inf]
    call utoa
    mov byte [rdi], '-'
    inc rdi
    mov rax, [limite_sup]
    call utoa
    mov byte [rdi], 10
    inc rdi
    lea rax, [salida]
    sub rdi, rax
    mov r15, rdi

    mov eax, SYS_OPEN
    lea rdi, [archivo]
    mov esi, O_CREAT_APPEND
    mov edx, PERMISOS
    syscall
    test rax, rax
    js .fin
    mov rbx, rax
    mov eax, SYS_WRITE
    mov rdi, rbx
    lea rsi, [salida]
    mov rdx, r15
    syscall
    mov eax, SYS_CLOSE
    mov rdi, rbx
    syscall
.fin:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; formatear_fecha: escribe "dd/mm/aaaa hh:mm:ss" en rdi (rdi queda al final)
formatear_fecha:
    push rbx
    push r12
    push r13
    push r14
    push r15
    push rdi
    mov eax, SYS_TIME
    xor edi, edi
    syscall
    add rax, ZONA_HORARIA
    xor edx, edx
    mov ecx, 86400
    div rcx
    mov r12, rax                        ; días desde 1970
    mov r13, rdx                        ; segundos del día

    lea rax, [r12 + 719468]             ; días -> año/mes/día (calendario civil)
    xor edx, edx
    mov ecx, 146097
    div rcx
    mov r14, rax                        ; era
    mov rbx, rdx                        ; día de la era
    mov rax, rbx
    xor edx, edx
    mov ecx, 1460
    div rcx
    mov r8, rbx
    sub r8, rax
    mov rax, rbx
    xor edx, edx
    mov ecx, 36524
    div rcx
    add r8, rax
    mov rax, rbx
    xor edx, edx
    mov ecx, 146096
    div rcx
    sub r8, rax
    mov rax, r8
    xor edx, edx
    mov ecx, 365
    div rcx
    mov r8, rax                         ; año de la era
    imul r9, r14, 400
    add r9, r8                          ; año
    imul r10, r8, 365
    mov rax, r8
    shr rax, 2
    add r10, rax
    mov rax, r8
    xor edx, edx
    mov ecx, 100
    div rcx
    sub r10, rax
    mov rax, rbx
    sub rax, r10
    mov r10, rax                        ; día del año
    lea rax, [r10*4 + r10 + 2]
    xor edx, edx
    mov ecx, 153
    div rcx
    mov r11, rax                        ; mes desplazado
    imul rax, r11, 153
    add rax, 2
    xor edx, edx
    mov ecx, 5
    div rcx
    mov r14, r10
    sub r14, rax
    inc r14                             ; día
    mov r15, r11
    add r15, 3
    cmp r11, 10
    jb .mes_ok
    sub r15, 12
.mes_ok:                                ; mes
    cmp r15, 2
    ja .anio_ok
    inc r9
.anio_ok:
    mov r12, r9

    pop rdi
    mov rax, r14
    call dos_digitos
    mov byte [rdi], '/'
    inc rdi
    mov rax, r15
    call dos_digitos
    mov byte [rdi], '/'
    inc rdi
    mov rax, r12
    call utoa
    mov byte [rdi], ' '
    inc rdi
    mov rax, r13
    xor edx, edx
    mov ecx, 3600
    div rcx
    mov rbx, rdx
    call dos_digitos
    mov byte [rdi], ':'
    inc rdi
    mov rax, rbx
    xor edx, edx
    mov ecx, 60
    div rcx
    mov r13, rdx
    call dos_digitos
    mov byte [rdi], ':'
    inc rdi
    mov rax, r13
    call dos_digitos
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ========================= MOSTRAR PUNTUACIONES ==========================
mostrar_puntuaciones:
    push rbx
    push r12
    push r13
    push r14
    push r15
    call limpiar_pantalla
    PRINT tit_puntos
    mov qword [arch_len], 0
    mov eax, SYS_OPEN
    lea rdi, [archivo]
    xor esi, esi
    xor edx, edx
    syscall
    test rax, rax
    js .vacio
    mov rbx, rax
.leer:
    mov rdx, ARCH_TAM
    sub rdx, [arch_len]
    jz .cerrar
    mov eax, SYS_READ
    mov rdi, rbx
    lea rsi, [arch_buf]
    add rsi, [arch_len]
    syscall
    test rax, rax
    jle .cerrar
    add [arch_len], rax
    jmp .leer
.cerrar:
    mov eax, SYS_CLOSE
    mov rdi, rbx
    syscall

    lea r12, [arch_buf]                 ; separar en líneas
    mov r13, r12
    add r13, [arch_len]
    xor r14d, r14d
.linea:
    cmp r12, r13
    jae .ordenar
    cmp r14, MAX_LINEAS
    jae .ordenar
    mov r15, r12
.busca_fin:
    cmp r12, r13
    jae .fin_linea
    cmp byte [r12], 10
    je .fin_linea
    inc r12
    jmp .busca_fin
.fin_linea:
    mov rcx, r12
    sub rcx, r15
    inc r12
    test rcx, rcx
    jz .linea
    cmp byte [r15 + rcx - 1], 13
    jne .guardar_linea
    dec rcx
    jz .linea
.guardar_linea:
    lea rax, [lin_ptr]
    mov [rax + r14*8], r15
    lea rax, [lin_len]
    mov [rax + r14*8], rcx
    mov rdi, r15
    mov rsi, rcx
    call extraer_intentos
    lea rdx, [lin_int]
    mov [rdx + r14*8], rax
    inc r14
    jmp .linea

.ordenar:                               ; burbuja por número de intentos
    test r14, r14
    jz .vacio
    mov r8, r14
    dec r8
.externo:
    test r8, r8
    jz .mostrar
    xor r9d, r9d
.interno:
    cmp r9, r8
    jae .sig_externo
    lea r10, [lin_int]
    mov rax, [r10 + r9*8]
    mov rdx, [r10 + r9*8 + 8]
    cmp rax, rdx
    jbe .sin_cambio
    mov [r10 + r9*8], rdx
    mov [r10 + r9*8 + 8], rax
    lea r10, [lin_ptr]
    mov rax, [r10 + r9*8]
    mov rdx, [r10 + r9*8 + 8]
    mov [r10 + r9*8], rdx
    mov [r10 + r9*8 + 8], rax
    lea r10, [lin_len]
    mov rax, [r10 + r9*8]
    mov rdx, [r10 + r9*8 + 8]
    mov [r10 + r9*8], rdx
    mov [r10 + r9*8 + 8], rax
.sin_cambio:
    inc r9
    jmp .interno
.sig_externo:
    dec r8
    jmp .externo

.mostrar:
    xor ebx, ebx
.ml:
    cmp rbx, r14
    jae .fin
    test rbx, rbx
    jnz .no_primera
    PRINT msg_mejor
    jmp .imprime
.no_primera:
    lea rax, [r14 - 1]
    cmp rbx, rax
    jne .medio
    PRINT msg_peor
    jmp .imprime
.medio:
    PRINT col_amarillo
.imprime:
    lea rax, [lin_ptr]
    mov rsi, [rax + rbx*8]
    lea rax, [lin_len]
    mov rdx, [rax + rbx*8]
    call imprimir
    PRINT col_reset
    inc rbx
    jmp .ml
.vacio:
    PRINT msg_sin_puntos
.fin:
    call esperar_enter
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; extraer_intentos: rdi = línea, rsi = longitud. rax = número tras "Intentos: "
extraer_intentos:
    xor ecx, ecx
.busca:
    lea rax, [rcx + 10]
    cmp rax, rsi
    ja .no_hay
    xor edx, edx
    lea r8, [str_buscar]
.compara:
    lea r9, [rdi + rcx]
    mov al, [r9 + rdx]
    cmp al, [r8 + rdx]
    jne .siguiente
    inc edx
    cmp edx, 10
    jb .compara
    lea r8, [rdi + rcx + 10]
    lea r9, [rdi + rsi]
    xor eax, eax
.digito:
    cmp r8, r9
    jae .listo
    movzx edx, byte [r8]
    sub edx, '0'
    cmp edx, 9
    ja .listo
    imul rax, rax, 10
    add rax, rdx
    inc r8
    jmp .digito
.listo:
    ret
.siguiente:
    inc rcx
    jmp .busca
.no_hay:
    mov rax, 999999999
    ret

; ========================== ENTRADA / SALIDA =============================
limpiar_pantalla:
    PRINT cls
    ret

esperar_enter:
    PRINT msg_enter
    lea rdi, [linea]
    mov esi, LINEA_TAM
    call leer_linea
    ret

; imprimir: rsi = texto, rdx = longitud
imprimir:
    mov eax, SYS_WRITE
    mov edi, 1
    syscall
    ret

; imprimir_cad: rsi = cadena terminada en 0
imprimir_cad:
    mov rdx, rsi
.l:
    cmp byte [rdx], 0
    je .f
    inc rdx
    jmp .l
.f:
    sub rdx, rsi
    mov eax, SYS_WRITE
    mov edi, 1
    syscall
    ret

; imprimir_numero: rdi = valor sin signo
imprimir_numero:
    mov rax, rdi
    lea rdi, [numbuf]
    call utoa
    lea rsi, [numbuf]
    mov rdx, rdi
    sub rdx, rsi
    mov eax, SYS_WRITE
    mov edi, 1
    syscall
    ret

; utoa: rax = valor, rdi = destino. rdi queda después del último dígito
utoa:
    mov r8, 10
    xor ecx, ecx
.div:
    xor edx, edx
    div r8
    push rdx
    inc ecx
    test rax, rax
    jnz .div
.esc:
    pop rdx
    add dl, '0'
    mov [rdi], dl
    inc rdi
    dec ecx
    jnz .esc
    ret

; dos_digitos: rax = valor (0-99), rdi = destino
dos_digitos:
    xor edx, edx
    mov ecx, 10
    div rcx
    add al, '0'
    add dl, '0'
    mov [rdi], al
    mov [rdi + 1], dl
    add rdi, 2
    ret

; copiar_cad: copia la cadena rsi (terminada en 0) a rdi
copiar_cad:
    mov al, [rsi]
    test al, al
    jz .f
    mov [rdi], al
    inc rsi
    inc rdi
    jmp copiar_cad
.f:
    ret

; pedir_numero: rdi = mensaje. Repite hasta recibir un número válido (rax)
pedir_numero:
    push rbx
    mov rbx, rdi
.otra:
    mov rsi, rbx
    call imprimir_cad
    call leer_numero
    cmp rax, -1
    jne .ok
    PRINT msg_invalido
    jmp .otra
.ok:
    pop rbx
    ret

; pedir_positivo: igual que pedir_numero pero exige un valor mayor que 0
pedir_positivo:
    push rbx
    mov rbx, rdi
.otra:
    mov rdi, rbx
    call pedir_numero
    test rax, rax
    jnz .ok
    PRINT msg_cero
    jmp .otra
.ok:
    pop rbx
    ret

; leer_numero: lee una línea y la convierte a entero. rax = -1 si no es válida
leer_numero:
    lea rdi, [linea]
    mov esi, LINEA_TAM
    call leer_linea
    test rdx, rdx
    jnz .error
    lea rsi, [linea]
.espacios1:
    mov al, [rsi]
    cmp al, ' '
    je .salta1
    cmp al, 9
    jne .numero
.salta1:
    inc rsi
    jmp .espacios1
.numero:
    xor eax, eax
    xor ecx, ecx
.digito:
    movzx edx, byte [rsi]
    cmp dl, '0'
    jb .fin_digitos
    cmp dl, '9'
    ja .fin_digitos
    cmp ecx, 18
    jae .error
    imul rax, rax, 10
    sub edx, '0'
    add rax, rdx
    inc ecx
    inc rsi
    jmp .digito
.fin_digitos:
    test ecx, ecx
    jz .error
.espacios2:
    mov dl, [rsi]
    cmp dl, ' '
    je .salta2
    cmp dl, 9
    jne .fin
.salta2:
    inc rsi
    jmp .espacios2
.fin:
    test dl, dl
    jnz .error
    ret
.error:
    mov rax, -1
    ret

; leer_linea: rdi = destino, rsi = capacidad. rax = longitud, rdx = 1 si excedió
leer_linea:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    xor ebx, ebx
    xor r14d, r14d
.siguiente:
    mov rax, [inpos]
    cmp rax, [inlen]
    jb .hay
.rellenar:
    mov eax, SYS_READ
    xor edi, edi
    lea rsi, [inbuf]
    mov edx, INBUF_TAM
    syscall
    cmp rax, -4
    je .rellenar
    test rax, rax
    jle .fin_entrada
    mov [inlen], rax
    mov qword [inpos], 0
    jmp .siguiente
.hay:
    lea rcx, [inbuf]
    movzx edx, byte [rcx + rax]
    inc rax
    mov [inpos], rax
    cmp dl, 10
    je .listo
    cmp dl, 13
    je .siguiente
    cmp rbx, r13
    jae .exceso
    mov [r12 + rbx], dl
    inc rbx
    jmp .siguiente
.exceso:
    mov r14d, 1
    jmp .siguiente
.fin_entrada:
    mov qword [inpos], 0
    mov qword [inlen], 0
    test rbx, rbx
    jnz .listo
    test r14, r14
    jnz .listo
    PRINT nl
    jmp salir
.listo:
    mov byte [r12 + rbx], 0
    mov rax, rbx
    mov rdx, r14
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
