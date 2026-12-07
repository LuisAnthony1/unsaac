; Programa: Lab10_Propuesto1.asm
; Compilación: ~$ nasm -f elf64 Lab10_Propuesto1.asm
;     Linkeado: ~$ ld Lab10_Propuesto1.o -o Lab10_Propuesto1
;     Ejecución: ~$ ./Lab10_Propuesto1

default rel

section .data
	msj_n1        db "Ingrese n1 (entero positivo 64-bit): "
	len_n1        equ $ - msj_n1
	msj_n2        db "Ingrese n2 (entero positivo 64-bit): "
	len_n2        equ $ - msj_n2
	msj_res       db "Enteros con los 4 bits menos significativos SET (1111b):", 10
	len_res       equ $ - msj_res
	msj_ninguno   db "No se encontraron enteros con los 4 bits menos significativos SET.", 10
	len_ninguno   equ $ - msj_ninguno
	msj_total     db "Total encontrados: "
	len_total     equ $ - msj_total
	msj_err_num   db "Error: ingrese un entero positivo valido de 64 bits.", 10
	len_err_num   equ $ - msj_err_num
	msj_err_rango db "Error: debe cumplirse que n1 < n2.", 10
	len_err_rango equ $ - msj_err_rango

section .bss
	n1            resq 1
	n2            resq 1
	buf_in        resb 64
	buf_out       resb 32

section .text
	global _start

_start:
	; 1. Leer n1 (entero positivo de 64 bits)
	lea rsi, [msj_n1]
	mov rdx, len_n1
	call imprimir
	call leer_uint64
	test rdx, rdx
	jnz .error_num
	mov [n1], rax

	; 2. Leer n2 (entero positivo de 64 bits)
	lea rsi, [msj_n2]
	mov rdx, len_n2
	call imprimir
	call leer_uint64
	test rdx, rdx
	jnz .error_num
	mov [n2], rax

	; 3. Validar n1 < n2 (comparación sin signo de 64 bits)
	mov r12, [n1]                         ; R12 = entero actual
	mov r13, [n2]                         ; R13 = límite superior
	cmp r12, r13
	jae .error_rango

	; 4. Recorrer [n1, n2] e imprimir los que tengan los 4 LSB en 1 (0x0F)
	lea rsi, [msj_res]
	mov rdx, len_res
	call imprimir

	xor r14, r14                          ; R14 = contador de encontrados

.bucle:
	mov rax, r12
	and rax, 0x0F                         ; Aislar los 4 bits menos significativos
	cmp rax, 0x0F                         ; ¿Todos los 4 LSB están SET (1111b)?
	jne .siguiente

	mov rax, r12
	call imprimir_uint64_nl
	inc r14

.siguiente:
	cmp r12, r13                          ; Evita desbordamiento si n2 = 2^64 - 1
	je .fin_bucle
	inc r12
	jmp .bucle

.fin_bucle:
	test r14, r14
	jz .sin_resultados

	lea rsi, [msj_total]
	mov rdx, len_total
	call imprimir
	mov rax, r14
	call imprimir_uint64_nl
	jmp .salir_ok

.sin_resultados:
	lea rsi, [msj_ninguno]
	mov rdx, len_ninguno
	call imprimir

.salir_ok:
	mov rax, 60                           ; sys_exit
	xor rdi, rdi                          ; código de salida 0
	syscall

.error_num:
	lea rsi, [msj_err_num]
	mov rdx, len_err_num
	jmp .salir_error

.error_rango:
	lea rsi, [msj_err_rango]
	mov rdx, len_err_rango

.salir_error:
	mov rax, 1                            ; sys_write
	mov rdi, 2                            ; stderr
	syscall
	mov rax, 60                           ; sys_exit
	mov rdi, 1                            ; código de salida 1
	syscall

; ----------------------------------------------------------------------------
; Subrutina: leer_uint64
; Lee una línea de stdin y la convierte en un entero positivo de 64 bits.
; Salida   : RAX = valor entero, RDX = 0 si es válido o 1 si hay error
; ----------------------------------------------------------------------------
leer_uint64:
	push rbx
	push rcx
	push rsi
	push rdi

	mov rax, 0                            ; sys_read
	mov rdi, 0                            ; stdin
	lea rsi, [buf_in]
	mov rdx, 63
	syscall
	cmp rax, 0
	jle .invalido

	mov rcx, rax
	lea rsi, [buf_in]
	mov byte [rsi + rcx], 0               ; terminador nulo

.saltar_ini:
	mov bl, [rsi]
	cmp bl, ' '
	je .avanzar_ini
	cmp bl, 9
	je .avanzar_ini
	jmp .parsear
.avanzar_ini:
	inc rsi
	jmp .saltar_ini

.parsear:
	xor rax, rax                          ; acumulador sin signo de 64 bits
	xor rdi, rdi                          ; indicador de al menos un dígito
	mov r8, 10                            ; base decimal

.bucle_dig:
	movzx rcx, byte [rsi]
	cmp cl, '0'
	jb .fin_dig
	cmp cl, '9'
	ja .fin_dig
	sub cl, '0'
	mov rdi, 1

	mul r8                                ; RDX:RAX = RAX * 10
	jc .invalido                          ; desbordamiento de 64 bits
	add rax, rcx
	jc .invalido                          ; desbordamiento de 64 bits

	inc rsi
	jmp .bucle_dig

.fin_dig:
	test rdi, rdi
	jz .invalido

.saltar_fin:
	mov bl, [rsi]
	cmp bl, 0
	je .validar_pos
	cmp bl, 10
	je .avanzar_fin
	cmp bl, 13
	je .avanzar_fin
	cmp bl, ' '
	je .avanzar_fin
	cmp bl, 9
	je .avanzar_fin
	jmp .invalido
.avanzar_fin:
	inc rsi
	jmp .saltar_fin

.validar_pos:
	test rax, rax
	jz .invalido                          ; debe ser estrictamente positivo (> 0)
	xor rdx, rdx
	pop rdi
	pop rsi
	pop rcx
	pop rbx
	ret

.invalido:
	xor rax, rax
	mov rdx, 1
	pop rdi
	pop rsi
	pop rcx
	pop rbx
	ret

; ----------------------------------------------------------------------------
; Subrutina: imprimir_uint64_nl
; Convierte un entero sin signo de 64 bits en RAX a ASCII e imprime con '\n'.
; ----------------------------------------------------------------------------
imprimir_uint64_nl:
	push rbx
	push rcx
	push rdx
	push rsi
	push rdi

	lea rdi, [buf_out + 31]
	mov byte [rdi], 10                    ; salto de línea
	mov rcx, 1
	mov rbx, 10

	test rax, rax
	jnz .conv_loop
	dec rdi
	mov byte [rdi], '0'
	inc rcx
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
