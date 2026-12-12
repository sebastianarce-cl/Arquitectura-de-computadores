#include <stdio.h>

// 1. Sentencias declarativas
int pin_ok = 1234;
int saldo = 100000;

// 6. Función invocada
void realizar_giro(int monto) {
    // 4. Selecciones
    if (monto <= 0 || monto > saldo) {
        printf("Error en la operacion o PIN.\n");
        return;
    }
    // 3. Operación matemática y 2. Asignación
    saldo = saldo - monto;
    printf("Giro exitoso.\n");
}

int main() {
    int pin, opcion, monto;

    printf("\nIngrese PIN (1234): ");
    scanf("%d", &pin);

    // 4. Selección
    if (pin != pin_ok) {
        printf("Error en la operacion o PIN.\n");
        return 0;
    }

    // 5. Repetición
    while (1) {
        printf("\n1. Ver Saldo\n2. Girar Dinero\n3. Salir\nOpcion: ");
        scanf("%d", &opcion);

        if (opcion == 1) {
            printf("Saldo disponible: $%d\n", saldo);
        } else if (opcion == 2) {
            printf("Monto a girar: $");
            scanf("%d", &monto);
            realizar_giro(monto);
        } else if (opcion == 3) {
            break;
        }
    }
    return 0;
}