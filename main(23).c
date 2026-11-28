#include <stdio.h> //es el estandar que permite la entrada y salida de datos

/* llamado del procedimiento de ensamblador */
//stdcall permite reconocer el como se va a llamar a el proc en asm
int _stdcall Sumar(int val1, int val2);

int main(void) {
	int val1 = 40;
	int val2 = 20;

	int resultado = Sumar(val1, val2);

	printf("Resultado: %d", resultado);

	return 0;
}
