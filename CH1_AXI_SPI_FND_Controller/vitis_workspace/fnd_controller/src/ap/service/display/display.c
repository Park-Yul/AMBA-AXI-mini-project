/* include */
#include "display.h"
#include "../../../driver/uart/uart.h"
#include "../../../driver/spi/spi.h"

/* define */

/* typedef */

/* variable declarations */

/* variable definitions */
static uint32_t shared_mem;

/* function declarations */

/* function definitions */
void display_init(void){
	shared_mem = 0;
	uart_init();
	spi_init();
}


void display_ISR(void)
{
    while (!XUartLite_IsReceiveEmpty(UART_BASEADDR)) {
        UART_Receive();
        UART_Transmit();
        shared_mem = get_uart_num();
        SPI_Transmit_TDR(SPI0, shared_mem);
    }
}
