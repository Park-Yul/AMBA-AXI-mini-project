/*
 * uart.h
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */

#ifndef SRC_DRIVER_UART_UART_H_
#define SRC_DRIVER_UART_UART_H_

/* include */
#include <stdint.h>
#include "xparameters.h"
#include "xuartlite_l.h"


/* define */
#define UART_BASEADDR 	XPAR_UARTLITE_0_BASEADDR
#define UART_LITE		((UART_TypeDef *)UART_BASEADDR)

/* typedef */

/* variable declarations */

/* function declarations */
void uart_init(void);
void set_uart_num(uint32_t num);
uint32_t get_uart_num(void);
void UART_Transmit(void);
void UART_Receive(void);

#endif /* SRC_DRIVER_UART_UART_H_ */
