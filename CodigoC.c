#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>
#include <windows.h>

/* Buffer global para no saturar la pila de main (evita C6262) */
char salidaCsv[32768] = { 0 };

/* Procedimientos en MASM (__stdcall) */
void __stdcall IniciarPantalla(char* titulo, char* subtitulo);
void __stdcall FinalizarPantalla(void);
void __stdcall MostrarEstado(char* mensaje, int color);
void __stdcall Pausa(int milisegundos);
int  __stdcall TeclaEscPresionada(void);

int  __stdcall ConsultarUnidades(void);
int  __stdcall UnidadPresente(int mascara, char letra);
int  __stdcall BuscarUnidadConPerfil(int mascaraAnterior,
    int mascaraActual,
    char* sitioOut,
    int tamSitio,
    int* intervaloMsOut);

int  __stdcall AbrirLecturasCSV(char letra);
int  __stdcall SiguienteLecturaCSV(char* valorOut, int tamValor);
int  __stdcall GuardarSalidaCSV(char letra, char* contenido);

int main(void) {
    int tamSitio = 64;
    int tamValor = 32;
    int pausaSondeoMs = 500;
    int pausaEstadoMs = 1500;

    /* Colores de consola: texto + fondo * 16 */
    int colorEspera = 7;
    int colorDetectada = 11;
    int colorLeyendo = 31;
    int colorLectura = 10;
    int colorFin = 10;
    int colorError = 12;

    int mascaraAnterior = ConsultarUnidades();
    int mascaraActual = mascaraAnterior;
    char sitio[64] = { 0 };
    char valor[32] = { 0 };
    char msg[160] = { 0 };
    char fila[160] = { 0 };
    int intervaloMs = 1000;
    char letraActiva = 0;

    IniciarPantalla("Estacion de monitoreo (USB)", "Presione ESC para terminar");
    MostrarEstado("Esperando memoria USB...", colorEspera);

    while (!TeclaEscPresionada()) {
        mascaraActual = ConsultarUnidades();

        if (letraActiva != 0) {
            if (!UnidadPresente(mascaraActual, letraActiva)) {
                letraActiva = 0;
                MostrarEstado("Esperando memoria USB...", colorEspera);
            }
        }
        else {
            int letra = BuscarUnidadConPerfil(
                mascaraAnterior, mascaraActual, sitio, tamSitio, &intervaloMs
            );

            if (letra != 0) {
                letraActiva = (char)letra;

                strcpy(msg, "USB detectada: ");
                strcat(msg, sitio);
                MostrarEstado(msg, colorDetectada);
                Pausa(pausaEstadoMs);

                MostrarEstado("Leyendo archivo...", colorLeyendo);
                Pausa(pausaEstadoMs);

                if (!AbrirLecturasCSV(letraActiva)) {
                    MostrarEstado("Error al abrir lecturas.csv", colorError);
                }
                else {
                    int numero = 0;
                    strcpy(salidaCsv, "sitio,numero,temperatura_c\r\n");

                    while (SiguienteLecturaCSV(valor, tamValor)) {
                        numero = numero + 1;

                        snprintf(msg, 160, "Lectura %d: %s C", numero, valor);
                        MostrarEstado(msg, colorLectura);

                        snprintf(fila, 160, "%s,%d,%s\r\n", sitio, numero, valor);
                        if (strlen(salidaCsv) + strlen(fila) < 32768) {
                            strcat(salidaCsv, fila);
                        }

                        Pausa(intervaloMs);
                    }

                    if (numero == 0) {
                        MostrarEstado("Error: lecturas.csv no contiene datos", colorError);
                    }
                    else if (GuardarSalidaCSV(letraActiva, salidaCsv)) {
                        MostrarEstado("Proceso terminado. Puede retirar la USB.", colorFin);
                    }
                    else {
                        MostrarEstado("Error al escribir resultados.csv", colorError);
                    }
                }

                Pausa(pausaEstadoMs);
            }
        }

        mascaraAnterior = mascaraActual;
        Pausa(pausaSondeoMs);
    }

    FinalizarPantalla();
    return 0;
}