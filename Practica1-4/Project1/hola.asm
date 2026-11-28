; Materia: Lenguajes de Interfaz 
; Alumno:Perez Rojas Angel Eduardo 
; Horario:10:00-11:00 
; Docente: Dr. José Luis Medina Jiménez 
; Práctica: 1
; Descripción:Realiza el codigo en .asm usando Irvine32 donde se muetra por pantalla el uso de de atributos de ciertos elementos 

INCLUDE Irvine32.inc

.data
aviso BYTE "Presione una tecla para continuar.", 0
mensajeInicio BYTE "ABCD", 0
reemplazo BYTE "XY", 0

.code
main PROC
    mov eax, blue + (white*16)
    call setTextColor  ; Aplica el color configurado a la consola
    call Clrscr

    mov edx, OFFSET aviso
    call WriteString
    call readChar

    mov dl, 60
    mov dh, 20
    call Gotoxy

    mov edx, OFFSET mensajeInicio
    call WriteString
    call readChar

    mov dl, 61  ; Columna X = 61 apunta a la 'B' de "ABCD"
    mov dh, 20
    call Gotoxy  ; Coloca el cursor sobre la B
    call readChar

    mov eax, 5 + (white*16)
    call setTextColor

    mov edx, OFFSET reemplazo  ; Carga la dirección de "XY" en EDX
    call WriteString

    ; cambiar que al hacer el remplazo al final quede AXYD y solo cambie el color de XY lo demas quede igual

    ; la D desaparece ya que el cursor queda encima de ella y al salir del programa
    ; la consola imprime el texto de salida donde quedo el cursor, luego el setColorText dejo
    ; activo el atributo de color y la terminal lo hereda para el mensaje de cierre

    ; se restaura el color original 
    mov eax, blue + (white*16)
    call SetTextColor

    ; Mover el cursor lejos de la D
    mov dl, 0
    mov dh, 22
    call Gotoxy

    call readChar

    exit
main ENDP

END main