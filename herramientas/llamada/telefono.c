// Teléfono de juguete del episodio 009. Recibe «llamadas» por UDP en 127.0.0.1:5060 y las anuncia.
// Paquete: dos bytes con la longitud del nombre de quien llama y, detrás, el nombre.
// El fallo es el de manual: se fía de la longitud que dice el paquete. Con -DPARCHE la comprueba.
#include <arpa/inet.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#define M "\033[36mmóvil │\033[0m "

struct llamada {
    char nombre[32];           // quién llama, para pintarlo en la pantalla
    void (*si_nadie_toca)(void); // qué hace el teléfono cuando deja de sonar
};

void perdida(void) { puts(M "nadie ha tocado la pantalla · llamada perdida"); }
void contestar(void) { puts(M "\033[1;31mLLAMADA CONTESTADA · micrófono encendido\033[0m"); } // lo que pasa al pulsar el botón verde

void rechaza(unsigned largo) { printf(M "\033[32mpaquete descartado\033[0m · %u bytes donde caben 31\n", largo); }

void recibe(const uint8_t *p) {
    struct llamada l = {.si_nadie_toca = perdida};
    uint16_t largo = p[0] | p[1] << 8; // lo dice quien llama
#ifdef PARCHE
    if (largo >= sizeof l.nombre) return rechaza(largo);
#endif
    memcpy(l.nombre, p + 2, largo);
    printf(M "llamada de «%.16s%s» · sonando\n", l.nombre, largo > 17 ? "…" : "");
    fflush(stdout);
    sleep(2);
    l.si_nadie_toca();
}

int main(void) {
    setvbuf(stdout, NULL, _IOLBF, 0);
    int s = socket(AF_INET, SOCK_DGRAM, 0);
    struct sockaddr_in yo = {.sin_family = AF_INET, .sin_port = htons(5060), .sin_addr.s_addr = htonl(INADDR_LOOPBACK)}, quien;
    if (bind(s, (struct sockaddr *)&yo, sizeof yo)) return perror("bind"), 1;
    for (;;) {
        uint8_t paquete[512] = {0};
        socklen_t n = sizeof quien;
        if (recvfrom(s, paquete, sizeof paquete, 0, (struct sockaddr *)&quien, &n) < 2) continue;
        recibe(paquete);
        sendto(s, "fin", 3, 0, (struct sockaddr *)&quien, n); // avisa a quien llamó de que ya ha dejado de sonar
    }
}
