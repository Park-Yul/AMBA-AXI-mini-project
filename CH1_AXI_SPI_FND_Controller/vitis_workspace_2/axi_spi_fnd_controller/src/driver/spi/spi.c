/* include */
#include "../spi/spi.h"

/* define */

/* typedef */

/* variable declarations */

/* variable definitions */
static uint32_t fnd_buf;

/* function declarations */

/* function definitions */
void spi_init(void){
	fnd_buf = 0;
	SPI_Transmit_BRR(SPI0, CLK_DIV);
}

void set_spi_num(uint32_t num){
	fnd_buf = num;
}

uint32_t get_spi_num(void){
	return fnd_buf;
}

void SPI_Transmit_TDR(SPI_TypeDef *spi, uint32_t data){
	while(spi->SR & (1<<0));
	spi->TDR = data;
}

void SPI_Transmit_BRR(SPI_TypeDef *spi, uint32_t data){
	while(spi->SR & (1<<0));
	spi->BRR = data;
}
