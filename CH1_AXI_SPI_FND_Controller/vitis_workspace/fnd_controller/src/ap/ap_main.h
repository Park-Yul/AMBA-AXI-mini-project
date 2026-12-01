/*
 * ap_main.h
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */

#ifndef SRC_AP_AP_MAIN_H_
#define SRC_AP_AP_MAIN_H_

/* include */
#include <stdbool.h>
#include "xintc.h"
#include "xil_exception.h"
#include "xuartlite_l.h"
#include "xstatus.h"

/* define */
#define UART_INTR_ID \
    XPAR_MICROBLAZE_0_AXI_INTC_AXI_UARTLITE_0_INTERRUPT_INTR

/* typedef */

/* variable declarations */

/* function declarations */
void ap_main(void);

#endif /* SRC_AP_AP_MAIN_H_ */
