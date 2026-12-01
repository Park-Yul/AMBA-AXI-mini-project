/* include */
#include "uart.h"

/* define */

/* typedef */

/* variable declarations */

/* variable definitions */
static uint32_t uart_buf;

/* function declarations */

/* function definitions */
void uart_init(void){
	uart_buf = 0;
}

void set_uart_num(uint32_t num){
	uart_buf = num;
}

uint32_t get_uart_num(void){
	return uart_buf;
}

void UART_Transmit(void){
	 XUartLite_SendByte(UART_BASEADDR, (uint8_t)uart_buf);
}

void UART_Receive(void){
	uart_buf = (uint8_t)XUartLite_RecvByte(UART_BASEADDR);
}
