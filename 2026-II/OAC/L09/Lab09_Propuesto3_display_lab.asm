; Programa: Lab09_Propuesto3_display_lab.asm
; Compilación: ~$ nasm -f elf64 Lab09_Propuesto3_display_lab.asm
;     Linkeado: ~$ ld Lab09_Propuesto3_display_lab.o -o Lab09_Propuesto3_display_lab
;    Ejecución: ~$ ./Lab09_Propuesto3_display_lab
; Requisito  : ./Lab09_Propuesto2_display_sim (pantalla 8x20) en otra terminal
; Propuesto 6.3: animación "INFO" con scrolling infinito de izquierda a derecha.
;                Al llegar al borde derecho, cada carácter que sale reaparece
;                por la izquierda. Escribir la secuencia "fin" para terminar.

; Mapa del dispositivo (pantalla 8x20)
CTRL_REG    equ 0x00                      ; Registro de control
STAT_REG    equ 0x01                      ; Registro de estado
VRAM        equ 0x10                      ; Inicio de la VRAM
COLUMNAS    equ 20
MMIO_SIZE   equ 0x10 + 8*COLUMNAS         ; 16 + 160 = 176 bytes
FILA_ANIM   equ 0                         ; Fila donde se desplaza el texto
CMD_LIMPIAR equ 0x01
CMD_RENDER  equ 0x02
MAX_ESPERA  equ 5000                      ; 5000 x 1 ms = 5 s de timeout

; Terminal (termios del kernel)
TCGETS      equ 0x5401
TCSETS      equ 0x5402
ICANON      equ 0x0002
ECHO        equ 0x0008
OFF_LFLAG   equ 12                        ; offset de c_lflag
OFF_VTIME   equ 17 + 5                    ; c_cc[VTIME]
OFF_VMIN    equ 17 + 6                    ; c_cc[VMIN]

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
	msg_inicio    db "Scrolling en curso... escriba 'fin' para terminar.", 10
	len_inicio    equ $ - msg_inicio
	msg_fin       db 10, "el scrolling ha terminado", 10
	len_fin       equ $ - msg_fin
	texto         db "INFO"
	len_texto     equ $ - texto
	secuencia     db "fin"                    ; Secuencia de teclas de salida
	len_sec       equ $ - secuencia
	espera        dq 0, 1000000               ; timespec {0 s, 1 ms}

section .bss
	mmio_base     resq 1
	tty_orig      resb 64                     ; termios original
	tty_raw       resb 64                     ; termios modificado
	tty_ok        resb 1                      ; 1 si stdin es una terminal
	tecla         resb 1
	pollfd        resb 8                      ; struct pollfd {fd, events, revents}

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
	mov rbx, rax

	; 2. MAPEAR LA PANTALLA
	mov rax, 9                            ; sys_mmap
	xor rdi, rdi
	mov rsi, MMIO_SIZE
	mov rdx, 3                            ; PROT_READ | PROT_WRITE
	mov r10, 1                            ; MAP_SHARED
	mov r8, rbx
	xor r9, r9
	syscall
	cmp rax, -4096
	ja .error_map
	mov [mmio_base], rax

	mov rax, 3                            ; sys_close
	mov rdi, rbx
	syscall

	mov rsi, msg_ok
	mov rdx, len_ok
	call imprimir

	mov rbx, [mmio_base]                  ; RBX = base MMIO

	; 3. LIMPIAR LA PANTALLA (comando 0x01) y esperar estado Listo
	mov byte [rbx + CTRL_REG], CMD_LIMPIAR
	call esperar_listo
	test rax, rax
	jnz .error_timeout

	; 4. Terminal en modo no canónico para leer teclas sin bloquear
	call terminal_raw

	mov rsi, msg_inicio
	mov rdx, len_inicio
	call imprimir

	xor r12, r12                          ; R12 = columna inicial del texto (0..19)
	xor r13, r13                          ; R13 = caracteres acertados de la secuencia

.frame:
	; PASO A: borrar la fila de animación (20 espacios)
	lea rdi, [rbx + VRAM + FILA_ANIM*COLUMNAS]
	mov al, ' '
	mov rcx, COLUMNAS
	cld
	rep stosb

	; PASO B: escribir "INFO" en columnas (pos + i) mod 20 -> scrolling circular
	xor rcx, rcx                          ; RCX = i
.escribir:
	mov rax, r12
	add rax, rcx
	cmp rax, COLUMNAS
	jb .col_ok
	sub rax, COLUMNAS                     ; envolver hacia la izquierda
.col_ok:
	mov dl, [texto + rcx]
	mov [rbx + VRAM + FILA_ANIM*COLUMNAS + rax], dl
	inc rcx
	cmp rcx, len_texto
	jb .escribir

	; PASO C: comando de renderizado (0x02) + polling del registro de estado
	mov byte [rbx + CTRL_REG], CMD_RENDER
	call esperar_listo
	test rax, rax
	jnz .timeout_restaurar

	; PASO D: revisar teclado (sin bloquear)
.leer_teclas:
	call hay_tecla
	test rax, rax
	jz .avanzar
	mov rax, 0                            ; sys_read
	mov rdi, 0
	mov rsi, tecla
	mov rdx, 1
	syscall
	cmp rax, 1
	jne .avanzar
	mov al, [tecla]
	cmp al, [secuencia + r13]
	je .acierto
	xor r13, r13                          ; reiniciar la secuencia
	cmp al, [secuencia]                   ; ¿empieza una nueva secuencia?
	jne .leer_teclas
.acierto:
	inc r13
	cmp r13, len_sec
	je .terminar
	jmp .leer_teclas

.avanzar:
	; PASO E: siguiente posición (0..19, circular)
	inc r12
	cmp r12, COLUMNAS
	jb .frame
	xor r12, r12
	jmp .frame

.terminar:
	; Limpiar la pantalla virtual al finalizar
	mov byte [rbx + CTRL_REG], CMD_LIMPIAR
	call esperar_listo
	call terminal_restaurar
	mov rsi, msg_fin
	mov rdx, len_fin
	call imprimir
	xor rdi, rdi
	jmp .exit

.timeout_restaurar:
	call terminal_restaurar
.error_timeout:
	mov rsi, msg_timeout
	mov rdx, len_timeout
	jmp .error

.error_open:
	mov rsi, msg_err
	mov rdx, len_err
	jmp .error

.error_map:
	mov rsi, msg_err_map
	mov rdx, len_err_map

.error:
	mov rax, 1                            ; sys_write
	mov rdi, 2                            ; stderr
	syscall
	mov rdi, 1

.exit:
	mov rax, 60                           ; sys_exit
	syscall

; ----------------------------------------------------------------------------
; Subrutina: esperar_listo (polling del registro de estado)
; Entrada  : RBX = base MMIO
; Salida   : RAX = 0 si el dispositivo terminó, 1 si hubo timeout
; ----------------------------------------------------------------------------
esperar_listo:
	push r14
	mov r14, MAX_ESPERA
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
	dec r14
	jnz .polling
	mov rax, 1
	pop r14
	ret
.listo:
	xor rax, rax
	pop r14
	ret

; ----------------------------------------------------------------------------
; Subrutina: hay_tecla
; Salida   : RAX = 1 si hay datos para leer en stdin, 0 si no (sys_poll, timeout 0)
; ----------------------------------------------------------------------------
hay_tecla:
	mov dword [pollfd], 0                 ; fd = stdin
	mov word [pollfd + 4], 1              ; events = POLLIN
	mov word [pollfd + 6], 0              ; revents = 0
	mov rax, 7                            ; sys_poll
	mov rdi, pollfd
	mov rsi, 1                            ; nfds
	xor rdx, rdx                          ; timeout = 0 ms
	syscall
	cmp rax, 1
	jne .no
	test word [pollfd + 6], 1             ; revents & POLLIN
	jz .no
	mov rax, 1
	ret
.no:
	xor rax, rax
	ret

; ----------------------------------------------------------------------------
; Subrutina: terminal_raw (desactiva ICANON y ECHO en stdin)
; ----------------------------------------------------------------------------
terminal_raw:
	mov byte [tty_ok], 0
	mov rax, 16                           ; sys_ioctl
	mov rdi, 0
	mov rsi, TCGETS
	mov rdx, tty_orig
	syscall
	test rax, rax
	jnz .fin                              ; stdin no es una terminal
	mov byte [tty_ok], 1
	mov rsi, tty_orig                     ; copiar termios
	mov rdi, tty_raw
	mov rcx, 64
	cld
	rep movsb
	and dword [tty_raw + OFF_LFLAG], ~(ICANON | ECHO)
	mov byte [tty_raw + OFF_VMIN], 0
	mov byte [tty_raw + OFF_VTIME], 0
	mov rax, 16                           ; sys_ioctl
	mov rdi, 0
	mov rsi, TCSETS
	mov rdx, tty_raw
	syscall
.fin:
	ret

; ----------------------------------------------------------------------------
; Subrutina: terminal_restaurar (restaura la configuración original)
; ----------------------------------------------------------------------------
terminal_restaurar:
	cmp byte [tty_ok], 1
	jne .fin
	mov rax, 16                           ; sys_ioctl
	mov rdi, 0
	mov rsi, TCSETS
	mov rdx, tty_orig
	syscall
.fin:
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
