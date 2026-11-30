// Programa: Lab09_Propuesto2_display_sim.c
// Compilación: gcc Lab09_Propuesto2_display_sim.c -o Lab09_Propuesto2_display_sim -lrt
//   Ejecución: ./Lab09_Propuesto2_display_sim

#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>
#include <string.h>

#define FILAS 8
#define COLUMNAS 20
#define TOTAL_BYTES (FILAS * COLUMNAS)

typedef struct {
    volatile unsigned char control;     // Offset 0x00 - Registro de control
    volatile unsigned char status;      // Offset 0x01 - Registro de estado
    unsigned char reserved[14];         // Relleno hasta el offset 0x10
    volatile char vram[TOTAL_BYTES];    // Offset 0x10 - Memoria de video (8x20 = 160 bytes)
} MMIODisplay;

void dibujar_pantalla(MMIODisplay *vdev) {
    system("clear");                    // Limpiar la terminal para simular el monitor
    printf("=== MONITOR VIRTUAL MMIO ===\n");
    printf("+");
    for (int j = 0; j < COLUMNAS; j++) printf("-");
    printf("+\n");
    for (int i = 0; i < FILAS; i++) {
        printf("|");
        for (int j = 0; j < COLUMNAS; j++) {
            char c = vdev->vram[i * COLUMNAS + j];
            // Si el byte no es imprimible (ej. 0), se muestra un espacio
            printf("%c", c >= 32 && c <= 126 ? c : ' ');
        }
        printf("|\n");
    }
    printf("+");
    for (int j = 0; j < COLUMNAS; j++) printf("-");
    printf("+\n");
    fflush(stdout);
}

int main() {
    int fd = shm_open("/vdisplay_mmio", O_CREAT | O_RDWR, 0666);
    if (fd == -1) {
        perror("shm_open");
        return 1;
    }
    if (ftruncate(fd, sizeof(MMIODisplay)) == -1) {
        perror("ftruncate");
        return 1;
    }
    MMIODisplay *vdev = mmap(NULL, sizeof(MMIODisplay), PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (vdev == MAP_FAILED) {
        perror("mmap");
        return 1;
    }

    // Inicializar pantalla con espacios y registros
    memset((void *)vdev->vram, ' ', TOTAL_BYTES);
    vdev->control = 0x00;
    vdev->status = 0x01;                // Listo

    dibujar_pantalla(vdev);

    while (1) {
        if (vdev->control == 0x01) {            // Comando: Limpiar
            vdev->status = 0x00;                // Ocupado
            usleep(300000);                     // Simular retardo físico de borrado
            memset((void *)vdev->vram, ' ', TOTAL_BYTES);
            vdev->control = 0x00;
            vdev->status = 0x01;                // Listo
            dibujar_pantalla(vdev);
        }
        else if (vdev->control == 0x02) {       // Comando: Renderizar / Refrescar
            vdev->status = 0x00;                // Ocupado
            usleep(500000);                     // Simular retardo de refresco de pantalla
            vdev->control = 0x00;
            vdev->status = 0x01;                // Listo
            dibujar_pantalla(vdev);
        }
        usleep(50000);
    }
    return 0;
}
