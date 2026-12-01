/*
 * fnd.h
 *
 *  Created on: 2026. 11. 30.
 *      Author: kccistc
 */

#ifndef SRC_DRIVER_SPI_SPI_H_
#define SRC_DRIVER_SPI_SPI_H_

/* include */
#include <stdint.h>
#include "xparameters.h"

/* define */
#define SPI_BASEADDR XPAR_SPI_0_S00_AXI_BASEADDR
#define SPI0	((SPI_TypeDef*)SPI_BASEADDR)
#define CLK_DIV	4U

/* typedef */
typedef struct{
	volatile uint32_t SR;
	volatile uint32_t TDR;
	volatile uint32_t RDR;
	volatile uint32_t BRR;
}SPI_TypeDef;

/* variable declarations */

/* function declarations */
void spi_init(void);
void set_spi_num(uint32_t);
uint32_t get_spi_num(void);
void SPI_Transmit_TDR(SPI_TypeDef *spi, uint32_t data);
void SPI_Transmit_BRR(SPI_TypeDef *spi, uint32_t data);

#endif /* SRC_DRIVER_SPI_SPI_H_ */
