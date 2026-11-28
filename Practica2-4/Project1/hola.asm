; Materia: Lenguajes de Interfaz 
; Alumno:Perez Rojas Angel Eduardo 
; Horario:10:00-11:00 
; Docente: Dr. José Luis Medina Jiménez 
; Práctica: 2
; Descripción:Realiza el codigo en .asm usando Irvine32 donde se realiza una suma usando la programacion hibrida con lenguaje c
INCLUDE Irvine32.inc

.data
;hace que cuando haga una llamada tiene que estar exactamente como se llama el proc 
option casemap:none

.code
Sumar PROC PUBLIC val1:SDWORD, val2:SDWORD
	mov eax, val1
	add eax, val2

	ret
Sumar ENDP

END