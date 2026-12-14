; Programa: Lab11_Propuesto1.asm
; Compilación: ~$ nasm -f elf64 Lab11_Propuesto1.asm
;     Linkeado: ~$ ld Lab11_Propuesto1.o -o Lab11_Propuesto1
;     Ejecución: ~$ ./Lab11_Propuesto1

default rel

section .data
	msj_entrada  db "Ingrese un entero positivo: "
	len_entrada  equ $ - msj_entrada
	msj_menor    db "Tiene que entrar un valor igual o más-grande que 1", 10
	len_menor    equ $ - msj_menor
	msj_res1     db "La más grande potencia de 2 que cabe en "
	len_res1     equ $ - msj_res1
	msj_res2     db " es "
	len_res2     equ $ - msj_res2
	msj_err      db "Error: ingrese un numero entero valido de 64 bits.", 10
	len_err      equ $ - msj_err
	nl           db 10

section .bss
	valor_x      resq 1
	potencia_y   resq 1
	buf_in       resb 64
	buf_out      resb 32

section .text
	global _start

_start:
	; 1. Solicitar y leer el entero X desde consola
	lea rsi, [msj_entrada]
	mov rdx, len_entrada
	call imprimir

	call leer_entero
	; RDX: 0 = entero positivo (>= 1), 1 = menor que 1 (<= 0), 2 = error de formato/overflow
	cmp rdx, 2
	je .error_entrada
	cmp rdx, 1
	je .menor_que_uno

	mov [valor_x], rax

	; 2. Calcular la mayor potencia Y tal que 2^Y <= X (floor(log2(X)))
	;    Se desplaza X a la derecha (SHR) contando cuántas divisiones entre 2 caben
	xor rcx, rcx                          ; RCX = Y = 0
.calc_potencia:
	shr rax, 1
	jz .fin_potencia                      ; si RAX == 0, RCX contiene el mayor exponente Y
	inc rcx
	jmp .calc_potencia

.fin_potencia:
	mov [potencia_y], rcx

	; 3. Imprimir: "La más grande potencia de 2 que cabe en X es Y"
	lea rsi, [msj_res1]
	mov rdx, len_res1
	call imprimir

	mov rax, [valor_x]
	call imprimir_uint64

	lea rsi, [msj_res2]
	mov rdx, len_res2
	call imprimir

	mov rax, [potencia_y]
	call imprimir_uint64

	lea rsi, [nl]
	mov rdx, 1
	call imprimir
	jmp .salir_ok

.menor_que_uno:
	lea rsi, [msj_menor]
	mov rdx, len_menor
	call imprimir
	jmp .salir_ok

.error_entrada:
	mov rax, 1                            ; sys_write
	mov rdi, 2                            ; stderr
	lea rsi, [msj_err]
	mov rdx, len_err
	syscall
	mov rax, 60                           ; sys_exit
	mov rdi, 1
	syscall

.salir_ok:
	mov rax, 60                           ; sys_exit
	xor rdi, rdi
	syscall

; ----------------------------------------------------------------------------
; Subrutina: leer_entero
; Lee una línea de stdin y analiza un entero con signo opcional.
; Salida   : RAX = magnitud (si RDX = 0)
;            RDX = 0 si el entero es >= 1 (hasta 2^64 - 1)
;                  1 si el entero es < 1 (0 o negativo válido)
;                  2 si hay error de formato o desbordamiento
; ----------------------------------------------------------------------------
leer_entero:
	push rbx
	push rcx
	push rsi
	push rdi
	push r8
	push r9

	mov rax, 0                            ; sys_read
	mov rdi, 0                            ; stdin
	lea rsi, [buf_in]
	mov rdx, 63
	syscall
	cmp rax, 0
	jle .formato_err

	mov rcx, rax
	lea rsi, [buf_in]
	mov byte [rsi + rcx], 0               ; terminador nulo

.saltar_ini:
	mov bl, [rsi]
	cmp bl, ' '
	je .avanzar_ini
	cmp bl, 9
	je .avanzar_ini
	jmp .leer_signo
.avanzar_ini:
	inc rsi
	jmp .saltar_ini

.leer_signo:
	xor r9, r9                            ; R9 = 0 (positivo), 1 (negativo)
	mov bl, [rsi]
	cmp bl, '-'
	je .es_neg
	cmp bl, '+'
	je .es_pos
	jmp .parsear
.es_neg:
	mov r9, 1
.es_pos:
	inc rsi

.parsear:
	xor rax, rax                          ; acumulador de 64 bits
	xor rdi, rdi                          ; indicador de al menos un dígito
	mov r8, 10                            ; base 10

.bucle_dig:
	movzx rcx, byte [rsi]
	cmp cl, '0'
	jb .fin_dig
	cmp cl, '9'
	ja .fin_dig
	sub cl, '0'
	mov rdi, 1

	mul r8                                ; RDX:RAX = RAX * 10
	jc .formato_err                       ; desbordamiento de 64 bits
	add rax, rcx
	jc .formato_err                       ; desbordamiento de 64 bits

	inc rsi
	jmp .bucle_dig

.fin_dig:
	test rdi, rdi
	jz .formato_err

.saltar_fin:
	mov bl, [rsi]
	cmp bl, 0
	je .clasificar
	cmp bl, 10
	je .avanzar_fin
	cmp bl, 13
	je .avanzar_fin
	cmp bl, ' '
	je .avanzar_fin
	cmp bl, 9
	je .avanzar_fin
	jmp .formato_err
.avanzar_fin:
	inc rsi
	jmp .saltar_fin

.clasificar:
	test r9, r9
	jnz .es_menor                         ; cualquier entero negativo es < 1
	test rax, rax
	jz .es_menor                          ; 0 es < 1
	xor rdx, rdx                          ; RDX = 0 (>= 1 válido)
	jmp .fin_leer

.es_menor:
	xor rax, rax
	mov rdx, 1                            ; RDX = 1 (< 1)
	jmp .fin_leer

.formato_err:
	xor rax, rax
	mov rdx, 2                            ; RDX = 2 (error)

.fin_leer:
	pop r9
	pop r8
	pop rdi
	pop rsi
	pop rcx
	pop rbx
	ret

; ----------------------------------------------------------------------------
; Subrutina: imprimir_uint64
; Convierte un entero sin signo de 64 bits en RAX a ASCII y lo imprime.
; ----------------------------------------------------------------------------
imprimir_uint64:
	push rbx
	push rcx
	push rdx
	push rsi
	push rdi

	lea rdi, [buf_out + 31]
	xor rcx, rcx
	mov rbx, 10

	test rax, rax
	jnz .conv_loop
	dec rdi
	mov byte [rdi], '0'
	mov rcx, 1
	jmp .escribir

.conv_loop:
	xor rdx, rdx
	div rbx                               ; RAX = cociente, RDX = residuo
	add dl, '0'
	dec rdi
	mov [rdi], dl
	inc rcx
	test rax, rax
	jnz .conv_loop

.escribir:
	mov rsi, rdi
	mov rdx, rcx
	mov rax, 1                            ; sys_write
	mov rdi, 1                            ; stdout
	syscall

	pop rdi
	pop rsi
	pop rdx
	pop rcx
	pop rbx
	ret

; ----------------------------------------------------------------------------
; Subrutina: imprimir
; Entradas : RSI = puntero a cadena, RDX = longitud en bytes
; ----------------------------------------------------------------------------
imprimir:
	mov rax, 1                            ; sys_write
	mov rdi, 1                            ; stdout
	syscall
	ret

section .note.GNU-stack noalloc noexec nowrite progbits
