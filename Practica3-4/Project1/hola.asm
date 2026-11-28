; Materia: Lenguajes de Interfaz 
; Alumno:Perez Rojas Angel Eduardo 
; Horario:10:00-11:00 
; Docente: Dr. José Luis Medina Jiménez 
; Práctica: 3
; Descripción:Realiza el codigo en .asm usando Irvine32 donde realice una lectura de puertos USB y asigne un identificador 
INCLUDE Irvine32.inc
GetLogicalDrives PROTO STDCALL

.data
titulo  BYTE "Unidades Disponibles", 0
aviso   BYTE "Conecte o retire una USB y presione una tecla", 0
salir   BYTE "Presione ESC para terminar", 0
error   BYTE "Error al leer las unidades", 0
unidad  BYTE "A:\", 0
mascara DWORD ?

.code
main PROC
Actualizar:
    call Clrscr

    mov edx, OFFSET titulo
    call WriteString
    call Crlf

    INVOKE GetLogicalDrives  ; Llama a GetLogicalDrives y devuelve la máscara de bits en EAX (bit 0 = A:, bit 1 = B:

    cmp eax, 0
    je ErrorLectura  ; Salta a ErrorLectura si EAX == 0

    mov mascara, eax   ; Guarda la máscara de unidades devuelta en memoria
    mov unidad, 'A'
    ; Bucle que evalúa cada letra de unidad desde 'A' hasta 'Z'
Revisar:
    test mascara, 1   ; Comprueba si el bit menos significativo bit 0 está en 1 unidad activa
    jz Siguiente

    mov edx, OFFSET unidad
    call WriteString
    call Crlf

Siguiente:
    shr mascara, 1   ; Desplaza la máscara 1 bit a la derecha para colocar la siguiente unidad en el bit 0
    inc unidad

    cmp unidad, 'Z'  ; Compara la letra actual con 'Z' (ASCII 90)
    jbe Revisar

    jmp Esperar

ErrorLectura:
; Manejo de error cuando GetLogicalDrives falla
    mov edx, OFFSET error
    call WriteString
    call Crlf

Esperar:
    mov edx, OFFSET aviso
    call WriteString
    call Crlf

    mov edx, OFFSET salir
    call WriteString
    call Crlf

    call ReadChar

    cmp al, 27          ; 27 = Código ASCII de la tecla ESC
    jne Actualizar
    exit

main ENDP
END main