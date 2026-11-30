; Programa: Lab09_Propuesto1_display_lab.asm
; Compilación: ~$ nasm -f elf64 Lab09_Propuesto1_display_lab.asm
;     Linkeado: ~$ ld Lab09_Propuesto1_display_lab.o -o Lab09_Propuesto1_display_lab
;    Ejecución: ~$ ./Lab09_Propuesto1_display_lab
; Requisito  : ./Lab09_Ejemplo1_display_sim debe estar ejecutándose en otra terminal
; Propuesto 6.1: escribe "ARQUITECTURA" en la tercera fila (offsets 0x28 a 0x33)

; Mapa del dispositivo (pantalla 4x12)
CTRL_REG    equ 0x00                      ; Registro de control
STAT_REG    equ 0x01                      ; Registro de estado
VRAM        equ 0x10                      ; Inicio de la VRAM
COLUMNAS    equ 12
MMIO_SIZE   equ 80                        ; Tamaño mapeado
CMD_RENDER  equ 0x02
MAX_ESPERA  equ 5000                      ; 5000 x 1 ms = 5 s de timeout

section .data
	dev_path      db "/dev/shm/vdisplay_mmio", 0
	msg_err       db "Error: Inicia primero el componente 'display_sim'", 10
	len_err       equ $ - msg_err
	msg_err_map   db "Error: no se pudo mapear la memoria del dispositivo.", 10
	len_err_map   equ $ - msg_err_map
	msg_timeout   db "Error: el dispositivo no respondio (timeout).", 10
	len_timeout   equ $ - msg_timeout
	msg_ok        db "-> Conectado a la Pantalla Virtual por MMIO.", 10
	len_ok        equ $ - msg_ok
	msg_render    db "Enviando comando de renderizado y esperando estado 'Listo'...", 10
	len_render    equ $ - msg_render
	msg_listo     db "-> Renderizado completado. Dispositivo listo.", 10
	len_listo     equ $ - msg_listo
	espera        dq 0, 1000000               ; timespec {0 s, 1 ms}
	txt_arq       db "ARQUITECTURA"
	len_arq       equ $ - txt_arq             ; 12 caracteres

section .bss
	mmio_base     resq 1

section .text
	global _start

_start:
	; 1. ABRIR EL BUS DE VIDEO VIRTUAL
	mov rax, 2                            ; sys_open
	mov rdi, dev_path
	mov rsi, 2                            ; O_RDWR
	xor rdx, rdx
	syscall
	cmp rax, 0
	jl .error_open
	mov rbx, rax                          ; RBX = descriptor

	; 2. MAPEAR LA PANTALLA A NUESTRO ESPACIO DE MEMORIA
	mov rax, 9                            ; sys_mmap
	xor rdi, rdi                          ; dirección elegida por el kernel
	mov rsi, MMIO_SIZE
	mov rdx, 3                            ; PROT_READ | PROT_WRITE
	mov r10, 1                            ; MAP_SHARED
	mov r8, rbx                           ; fd
	xor r9, r9                            ; offset 0
	syscall
	cmp rax, -4096                        ; error si RAX está en [-4095, -1]
	ja .error_map
	mov [mmio_base], rax

	; El descriptor ya no es necesario tras el mapeo
	mov rax, 3                            ; sys_close
	mov rdi, rbx
	syscall

	mov rsi, msg_ok
	mov rdx, len_ok
	call imprimir

	; ======================================================================
	; INTERACCIÓN CON LA PANTALLA (MMIO EXPLÍCITO)
	; ======================================================================
	mov rbx, [mmio_base]                  ; RBX apunta a la base de la pantalla

	; PASO A: REGISTRO DE DATOS / VRAM
	; "HOLA" en la fila 0 (offset 0x10 a 0x13)
	mov byte [rbx + VRAM + 0*COLUMNAS + 0], 'H'
	mov byte [rbx + VRAM + 0*COLUMNAS + 1], 'O'
	mov byte [rbx + VRAM + 0*COLUMNAS + 2], 'L'
	mov byte [rbx + VRAM + 0*COLUMNAS + 3], 'A'

	; "NASM" en la fila 1 (offset 0x10 + 12 = 0x1C a 0x1F)
	mov byte [rbx + VRAM + 1*COLUMNAS + 0], 'N'
	mov byte [rbx + VRAM + 1*COLUMNAS + 1], 'A'
	mov byte [rbx + VRAM + 1*COLUMNAS + 2], 'S'
	mov byte [rbx + VRAM + 1*COLUMNAS + 3], 'M'

	; "ARQUITECTURA" (12 caracteres) en la fila 2:
	; offset 0x10 + 2*12 = 0x28 hasta 0x28 + 11 = 0x33 (fila completa)
	mov rsi, txt_arq                      ; origen: cadena en .data
	lea rdi, [rbx + VRAM + 2*COLUMNAS]    ; destino: fila 2, columna 0
	mov rcx, len_arq                      ; 12 bytes
	cld
	rep movsb                             ; copia byte a byte a la VRAM

	; PASO B: REGISTRO DE CONTROL - comando 0x02 (Renderizar)
	mov rsi, msg_render
	mov rdx, len_render
	call imprimir
	mov byte [rbx + CTRL_REG], CMD_RENDER

	; PASO C: REGISTRO DE ESTADO - Polling
	call esperar_listo
	test rax, rax
	jnz .error_timeout

	mov rsi, msg_listo
	mov rdx, len_listo
	call imprimir

	xor rdi, rdi                          ; código de salida 0
	jmp .exit

.error_open:
	mov rsi, msg_err
	mov rdx, len_err
	jmp .error

.error_map:
	mov rsi, msg_err_map
	mov rdx, len_err_map
	jmp .error

.error_timeout:
	mov rsi, msg_timeout
	mov rdx, len_timeout

.error:
	mov rax, 1                            ; sys_write
	mov rdi, 2                            ; stderr
	syscall
	mov rdi, 1                            ; código de salida 1

.exit:
	mov rax, 60                           ; sys_exit
	syscall

; ----------------------------------------------------------------------------
; Subrutina: esperar_listo (polling del registro de estado)
; Entrada  : RBX = base MMIO
; Salida   : RAX = 0 si el dispositivo terminó, 1 si hubo timeout
; Espera a que el dispositivo consuma el comando (CONTROL = 0x00) y
; quede en estado Listo (STATUS = 0x01). Así se evita leer el STATUS
; antiguo antes de que el simulador haya tomado el comando.
; ----------------------------------------------------------------------------
esperar_listo:
	push r12
	mov r12, MAX_ESPERA
.polling:
	cmp byte [rbx + CTRL_REG], 0          ; ¿comando consumido?
	jne .seguir
	mov al, [rbx + STAT_REG]              ; <<< LEER REGISTRO DE ESTADO
	and al, 1
	cmp al, 1
	je .listo
.seguir:
	mov rax, 35                           ; sys_nanosleep (1 ms)
	mov rdi, espera
	xor rsi, rsi
	syscall
	dec r12
	jnz .polling
	mov rax, 1                            ; timeout
	pop r12
	ret
.listo:
	xor rax, rax
	pop r12
	ret

; ----------------------------------------------------------------------------
; Subrutina: imprimir
; Entradas : RSI = puntero al mensaje, RDX = longitud
; ----------------------------------------------------------------------------
imprimir:
	mov rax, 1                            ; sys_write
	mov rdi, 1                            ; stdout
	syscall
	ret

section .note.GNU-stack noalloc noexec nowrite progbits
