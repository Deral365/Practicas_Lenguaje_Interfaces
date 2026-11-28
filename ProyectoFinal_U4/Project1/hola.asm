; ============================================================
; Proyecto Unidad 4: Estacion de monitoreo (simulado con USB)
; Lenguajes de Interfaz (SCC-1014) - TecNM Campus Culiacan
; Modulo MASM x86 (32 bits) - Programacion hibrida con C
; ============================================================
INCLUDE Irvine32.inc
option casemap:none

GetLogicalDrives PROTO STDCALL

FILA_ESTADO     EQU 3
ANCHO_CAMPO     EQU 60
TAM_INI         EQU 1024
TAM_CSV         EQU 8192
COLOR_BASE      EQU lightGray + (black * 16)

; Dos macros basicas sin FOR, VARARG ni OPATTR
AgregarTexto MACRO destino, texto
    INVOKE CatCad, destino, texto
ENDM

AgregarNum MACRO destino, numero
    INVOKE CatNum, destino, numero
ENDM

.data
lineaBlanca     BYTE ANCHO_CAMPO DUP(' '), 0
claveSitio      BYTE "SITIO", 0
claveIntervalo  BYTE "INTERVALO_MS", 0
rutaIni         BYTE "X:\sensor.ini", 0
rutaLecturas    BYTE "X:\lecturas.csv", 0
rutaResultados  BYTE "X:\resultados.csv", 0
posCsv          DWORD 0

.data?
bufIni          BYTE TAM_INI DUP(?)
bufCsv          BYTE TAM_CSV DUP(?)

.code
; --- Helpers internos ---
LongCad PROC USES esi, cad:PTR BYTE
    mov  esi, cad
    xor  eax, eax
ContarChar:
    cmp  BYTE PTR [esi+eax], 0
    je   FinContarChar
    inc  eax
    jmp  ContarChar
FinContarChar:
    ret
LongCad ENDP

CatCad PROC USES eax ecx esi edi, dst:PTR BYTE, src:PTR BYTE
    INVOKE LongCad, dst
    mov  edi, dst
    add  edi, eax
    mov  esi, src
CopiarChar:
    mov  al, [esi]
    mov  [edi], al
    inc  esi
    inc  edi
    test al, al
    jnz  CopiarChar
    ret
CatCad ENDP

CatNum PROC USES eax ebx ecx edx edi, dst:PTR BYTE, num:DWORD
    INVOKE LongCad, dst
    mov  edi, dst
    add  edi, eax
    mov  eax, num
    mov  ebx, 10
    xor  ecx, ecx
ExtraerDigitos:
    xor  edx, edx
    div  ebx
    add  dl, '0'
    push edx
    inc  ecx
    test eax, eax
    jnz  ExtraerDigitos
EscribirDigitos:
    pop  edx
    mov  [edi], dl
    inc  edi
    loop EscribirDigitos
    mov  BYTE PTR [edi], 0
    ret
CatNum ENDP

LeerTxt PROC USES ebx ecx edx, ruta:PTR BYTE, buf:PTR BYTE, tam:DWORD
    LOCAL leidos:DWORD
    mov  edx, ruta
    call OpenInputFile
    cmp  eax, INVALID_HANDLE_VALUE
    je   LeerTxtError
    mov  ebx, eax
    mov  edx, buf
    mov  ecx, tam
    dec  ecx
    call ReadFromFile
    mov  leidos, eax
    jc   LeerTxtCerrarError
    mov  eax, ebx
    call CloseFile
    mov  edx, buf
    mov  ecx, leidos
    mov  BYTE PTR [edx+ecx], 0
    mov  eax, leidos
    ret
LeerTxtCerrarError:
    mov  eax, ebx
    call CloseFile
LeerTxtError:
    mov  eax, -1
    ret
LeerTxt ENDP

BuscarClave PROC USES ebx ecx edx esi edi, txt:PTR BYTE, clave:PTR BYTE, outVal:PTR BYTE, maxLen:DWORD
    LOCAL pos:DWORD
    mov  esi, txt
    mov  edi, clave
    xor  ebx, ebx
BuscarSiguienteLinea:
    cmp  BYTE PTR [esi+ebx], 0
    je   ClaveNoEncontrada
    mov  ecx, ebx
    xor  edx, edx
CompararNombreClave:
    mov  al, [edi+edx]
    test al, al
    jz   VerificarIgual
    cmp  al, [esi+ecx]
    jne  AvanzarLinea
    inc  ecx
    inc  edx
    jmp  CompararNombreClave
VerificarIgual:
    cmp  BYTE PTR [esi+ecx], '='
    jne  AvanzarLinea
    inc  ecx
    mov  pos, 0
CopiarContenidoValor:
    mov  al, [esi+ecx]
    test al, al
    jz   LimpiarEspaciosFinal
    cmp  al, 13
    je   LimpiarEspaciosFinal
    cmp  al, 10
    je   LimpiarEspaciosFinal
    mov  edx, maxLen
    dec  edx
    cmp  pos, edx
    jae  LimpiarEspaciosFinal
    mov  edx, outVal
    add  edx, pos
    mov  [edx], al
    inc  pos
    inc  ecx
    jmp  CopiarContenidoValor
LimpiarEspaciosFinal:
    cmp  pos, 0
    je   TerminarCopiaValor
    mov  edx, outVal
    add  edx, pos
    cmp  BYTE PTR [edx-1], ' '
    jne  TerminarCopiaValor
    dec  pos
    jmp  LimpiarEspaciosFinal
TerminarCopiaValor:
    mov  edx, outVal
    add  edx, pos
    mov  BYTE PTR [edx], 0
    cmp  pos, 0
    je   ClaveNoEncontrada
    mov  eax, 1
    ret
AvanzarLinea:
    cmp  BYTE PTR [esi+ebx], 0
    je   BuscarSiguienteLinea
    cmp  BYTE PTR [esi+ebx], 10
    je   SaltarSaltoLinea
    inc  ebx
    jmp  AvanzarLinea
SaltarSaltoLinea:
    inc  ebx
    jmp  BuscarSiguienteLinea
ClaveNoEncontrada:
    xor  eax, eax
    ret
BuscarClave ENDP

; --- Procedimientos exportados para C (__stdcall) ---
IniciarPantalla PROC PUBLIC titulo:PTR BYTE, subtitulo:PTR BYTE
    call Clrscr
    mov  eax, COLOR_BASE
    call SetTextColor
    mov  dl, 0
    mov  dh, 0
    call Gotoxy
    mov  edx, titulo
    call WriteString
    mov  dl, 0
    mov  dh, 1
    call Gotoxy
    mov  edx, subtitulo
    call WriteString
    ret
IniciarPantalla ENDP

FinalizarPantalla PROC PUBLIC
    mov  eax, COLOR_BASE
    call SetTextColor
    mov  dl, 0
    mov  dh, FILA_ESTADO + 2
    call Gotoxy
    ret
FinalizarPantalla ENDP

MostrarEstado PROC PUBLIC mensaje:PTR BYTE, color:DWORD
    mov  eax, color
    call SetTextColor
    mov  dl, 0
    mov  dh, FILA_ESTADO
    call Gotoxy
    mov  edx, OFFSET lineaBlanca
    call WriteString
    mov  dl, 0
    mov  dh, FILA_ESTADO
    call Gotoxy
    mov  edx, mensaje
    call WriteString
    ret
MostrarEstado ENDP

Pausa PROC PUBLIC milisegundos:DWORD
    mov  eax, milisegundos
    call Delay
    ret
Pausa ENDP

TeclaEscPresionada PROC PUBLIC
    call ReadKey
    jz   SinTeclaEsc
    cmp  al, 27
    jne  SinTeclaEsc
    mov  eax, 1
    ret
SinTeclaEsc:
    xor  eax, eax
    ret
TeclaEscPresionada ENDP

ConsultarUnidades PROC PUBLIC
    INVOKE GetLogicalDrives
    ret
ConsultarUnidades ENDP

UnidadPresente PROC PUBLIC mascara:DWORD, letra:DWORD
    mov  ecx, letra
    sub  ecx, 'A'
    cmp  ecx, 25
    ja   UnidadNoPresente
    mov  eax, mascara
    shr  eax, cl
    and  eax, 1
    ret
UnidadNoPresente:
    xor  eax, eax
    ret
UnidadPresente ENDP

BuscarUnidadConPerfil PROC PUBLIC USES ebx ecx edx esi edi,
    maskAnt:DWORD, maskAct:DWORD, sitioOut:PTR BYTE, tamSitio:DWORD, pIntervalo:PTR DWORD
    LOCAL tmpInt[16]:BYTE, nuevas:DWORD

    mov  eax, maskAnt
    not  eax
    and  eax, maskAct
    mov  nuevas, eax

    mov  eax, 'A'
RevisarLetraUnidad:
    test nuevas, 1
    jnz  ProbarPerfilUnidad
SiguienteLetraUnidad:
    shr  nuevas, 1
    inc  eax
    cmp  eax, 'Z'
    jbe  RevisarLetraUnidad
    xor  eax, eax
    ret

ProbarPerfilUnidad:
    push eax
    mov  rutaIni, al
    INVOKE LeerTxt, OFFSET rutaIni, OFFSET bufIni, TAM_INI
    cmp  eax, 0
    jl   UnidadSinIni

    INVOKE BuscarClave, OFFSET bufIni, OFFSET claveSitio, sitioOut, tamSitio
    test eax, eax
    jz   UnidadSinIni

    mov  esi, pIntervalo
    mov  DWORD PTR [esi], 1000
    INVOKE BuscarClave, OFFSET bufIni, OFFSET claveIntervalo, ADDR tmpInt, 16
    test eax, eax
    jz   PerfilValidoEncontrado

    lea  edx, tmpInt
    xor  ecx, ecx
ConvertirIntervaloLoop:
    movzx eax, BYTE PTR [edx]
    cmp  al, '0'
    jb   FinConversionIntervalo
    cmp  al, '9'
    ja   FinConversionIntervalo
    imul ecx, ecx, 10
    sub  al, '0'
    movzx eax, al
    add  ecx, eax
    inc  edx
    jmp  ConvertirIntervaloLoop
FinConversionIntervalo:
    cmp  ecx, 0
    jle  PerfilValidoEncontrado
    mov  [esi], ecx

PerfilValidoEncontrado:
    pop  eax
    ret

UnidadSinIni:
    pop  eax
    jmp  SiguienteLetraUnidad
BuscarUnidadConPerfil ENDP

AbrirLecturasCSV PROC PUBLIC USES ebx ecx edx esi, letra:DWORD
    mov  eax, letra
    mov  rutaLecturas, al
    INVOKE LeerTxt, OFFSET rutaLecturas, OFFSET bufCsv, TAM_CSV
    cmp  eax, 0
    jl   ErrorAbrirCsv

    mov  esi, OFFSET bufCsv
    xor  eax, eax
BuscarFinEncabezado:
    cmp  BYTE PTR [esi+eax], 0
    je   EncabezadoListo
    cmp  BYTE PTR [esi+eax], 10
    je   AvanzarEncabezado
    inc  eax
    jmp  BuscarFinEncabezado
AvanzarEncabezado:
    inc  eax
EncabezadoListo:
    mov  posCsv, eax
    mov  eax, 1
    ret

ErrorAbrirCsv:
    xor  eax, eax
    ret
AbrirLecturasCSV ENDP

SiguienteLecturaCSV PROC PUBLIC USES ebx ecx edx esi, valorOut:PTR BYTE, tamValor:DWORD
    mov  esi, OFFSET bufCsv
    mov  ebx, posCsv

SaltarBlancosCsv:
    mov  al, [esi+ebx]
    cmp  al, ' '
    je   AvanzarBlanco
    cmp  al, 9
    je   AvanzarBlanco
    cmp  al, 13
    je   AvanzarBlanco
    cmp  al, 10
    je   AvanzarBlanco
    jmp  RevisarFinCsv
AvanzarBlanco:
    inc  ebx
    jmp  SaltarBlancosCsv

RevisarFinCsv:
    cmp  BYTE PTR [esi+ebx], 0
    je   NoHayMasLecturas

    xor  ecx, ecx
CopiarLecturaCsv:
    mov  al, [esi+ebx]
    test al, al
    jz   LecturaLista
    cmp  al, 13
    je   LecturaLista
    cmp  al, 10
    je   LecturaLista
    mov  edx, tamValor
    dec  edx
    cmp  ecx, edx
    jae  AvanzarCharLectura
    mov  edx, valorOut
    add  edx, ecx
    mov  [edx], al
    inc  ecx
AvanzarCharLectura:
    inc  ebx
    jmp  CopiarLecturaCsv

LecturaLista:
    mov  edx, valorOut
    add  edx, ecx
    mov  BYTE PTR [edx], 0
    mov  posCsv, ebx
    mov  eax, 1
    ret

NoHayMasLecturas:
    mov  posCsv, ebx
    xor  eax, eax
    ret
SiguienteLecturaCSV ENDP

GuardarSalidaCSV PROC PUBLIC USES ebx ecx edx esi, letra:DWORD, contenido:PTR BYTE
    LOCAL escritos:DWORD, lon:DWORD

    mov  esi, contenido
    test esi, esi
    jz   ErrorGuardarSalida

    mov  eax, letra
    mov  rutaResultados, al

    INVOKE LongCad, esi
    mov  lon, eax
    cmp  lon, 0
    je   ErrorGuardarSalida

    mov  edx, OFFSET rutaResultados
    call CreateOutputFile
    cmp  eax, INVALID_HANDLE_VALUE
    je   ErrorGuardarSalida
    mov  ebx, eax

    mov  edx, contenido
    mov  ecx, lon
    call WriteToFile
    mov  escritos, eax
    jc   ErrorGuardarCerrar

    mov  eax, ebx
    call CloseFile

    mov  eax, escritos
    cmp  eax, lon
    jne  ErrorGuardarSalida

    mov  eax, 1
    ret

ErrorGuardarCerrar:
    mov  eax, ebx
    call CloseFile

ErrorGuardarSalida:
    xor  eax, eax
    ret
GuardarSalidaCSV ENDP
END