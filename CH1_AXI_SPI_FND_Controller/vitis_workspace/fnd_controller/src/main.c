/* include */
#include "xparameters.h"
#include "xil_io.h"
#include "xil_exception.h"
#include "xil_printf.h"
#include "xintc.h"
#include "xuartlite_l.h"
#include "xstatus.h"

/* define */
#define UART_BASEADDR XPAR_AXI_UARTLITE_0_BASEADDR
#define SPI_BASEADDR  XPAR_SPI_0_S00_AXI_BASEADDR
#define SPI_SR        0x00U
#define SPI_TDR       0x04U
#define SPI_RDR       0x08U
#define SPI_BRR       0x0CU
#define SPI_BUSY      0x01U
#define SPI_RX_DONE   0x02U
/* 100 MHz / (2 * (49 + 1)) = 1 MHz, mode 0, MSB first. */
#define SPI_CLK_DIV   49U
#define RX_BUFFER_SIZE 256U
#define SPI_POLL_LIMIT 1000000U

/* Generated only after UART interrupt is connected and BSP regenerated. */
#if defined(XPAR_INTC_0_UARTLITE_0_VEC_ID)
#define UART_INTR_ID XPAR_INTC_0_UARTLITE_0_VEC_ID
#elif defined(XPAR_MICROBLAZE_0_AXI_INTC_AXI_UARTLITE_0_INTERRUPT_INTR)
#define UART_INTR_ID XPAR_MICROBLAZE_0_AXI_INTC_AXI_UARTLITE_0_INTERRUPT_INTR
#endif

/* typedef */

/* variable declarations */

/* variable definitions */
static XIntc interrupt_controller;
/* .bss is mapped to local BRAM by lscript.ld; no external SRAM in XSA. */
static volatile u8 fnd_buffer[RX_BUFFER_SIZE];
static volatile u32 rx_head;
static volatile u32 rx_tail;
static volatile u32 spi_write_pending;
static volatile u32 uart_rx_count;
static volatile u32 uart_overflow_count;
static volatile u32 uart_error_count;
static volatile u32 spi_tx_count;
static volatile u32 spi_timeout_count;
static volatile u8 spi_rx_data;

/* function declarations */
static void uart_rx_isr(void *callback_ref);
static int interrupt_init(void);
static int spi_transfer(u8 data);

/* function definitions */
int main(void){
    u8 data;
    int status;

    XUartLite_DisableIntr(UART_BASEADDR);
    XUartLite_WriteReg(UART_BASEADDR, XUL_CONTROL_REG_OFFSET,
                      XUL_CR_FIFO_RX_RESET | XUL_CR_FIFO_TX_RESET);
    Xil_Out32(SPI_BASEADDR + SPI_BRR, SPI_CLK_DIV);

    status = interrupt_init();
    if (status != XST_SUCCESS) {
        xil_printf("ERROR: UART RX interrupt setup failed.\r\n");
        return XST_FAILURE;
    }

    /* UART: 9600 baud, 8 data bits, no parity, 1 stop bit (XSA). */
    XUartLite_EnableIntr(UART_BASEADDR);
    while (1) {
        /* Protect buffer removal and pending flag from ISR updates. */
        microblaze_disable_interrupts();
        if (spi_write_pending == 0U) {
            microblaze_enable_interrupts();
            continue;
        }
        data = fnd_buffer[rx_tail];
        rx_tail = (rx_tail + 1U) % RX_BUFFER_SIZE;
        spi_write_pending = (rx_tail != rx_head);
        microblaze_enable_interrupts();

        /* Forward the raw byte: ASCII '1' remains 0x31. */
        if (spi_transfer(data) != XST_SUCCESS) {
            ++spi_timeout_count;
            XUartLite_DisableIntr(UART_BASEADDR);
            xil_printf("ERROR: SPI transfer timed out.\r\n");
            return XST_FAILURE;
        }
        ++spi_tx_count;
    }
}

static void uart_rx_isr(void *callback_ref)
{
    u32 status;
    u32 next;
    u8 data;
    (void)callback_ref;

    /* Drain FIFO so the next incoming byte can raise a new interrupt. */
    while (1) {
        status = XUartLite_ReadReg(UART_BASEADDR, XUL_STATUS_REG_OFFSET);
        if ((status & (XUL_SR_OVERRUN_ERROR | XUL_SR_FRAMING_ERROR |
                       XUL_SR_PARITY_ERROR)) != 0U) {
            ++uart_error_count;
        }
        if ((status & XUL_SR_RX_FIFO_VALID_DATA) == 0U) {
            break;
        }
        data = (u8)XUartLite_ReadReg(UART_BASEADDR, XUL_RX_FIFO_OFFSET);
        ++uart_rx_count;
        next = (rx_head + 1U) % RX_BUFFER_SIZE;
        if (next == rx_tail) {
            ++uart_overflow_count;
        } else {
            fnd_buffer[rx_head] = data;
            rx_head = next;
            spi_write_pending = 1U;
        }
    }
}

static int interrupt_init(void)
{
#ifdef UART_INTR_ID
    int status;
    status = XIntc_Initialize(&interrupt_controller, XPAR_INTC_0_DEVICE_ID);
    if (status != XST_SUCCESS) {
        return status;
    }
    status = XIntc_Connect(&interrupt_controller, UART_INTR_ID,
                          uart_rx_isr, 0);
    if (status != XST_SUCCESS) {
        return status;
    }
    status = XIntc_Start(&interrupt_controller, XIN_REAL_MODE);
    if (status != XST_SUCCESS) {
        return status;
    }
    Xil_ExceptionInit();
    Xil_ExceptionRegisterHandler(XIL_EXCEPTION_ID_INT,
        (Xil_ExceptionHandler)XIntc_InterruptHandler, &interrupt_controller);
    XIntc_Enable(&interrupt_controller, UART_INTR_ID);
    Xil_ExceptionEnable();
    return XST_SUCCESS;
#else
    /* Current XSA: xlconcat In0/In1 are unconnected. Do not guess an ID. */
    (void)interrupt_controller;
    (void)uart_rx_isr;
    xil_printf("Connect axi_uartlite_0/interrupt to INTC; export XSA and regenerate BSP.\r\n");
    return XST_FAILURE;
#endif
}

static int spi_transfer(u8 data)
{
    u32 timeout = SPI_POLL_LIMIT;
    while ((Xil_In32(SPI_BASEADDR + SPI_SR) & SPI_BUSY) != 0U) {
        if (--timeout == 0U) {
            return XST_FAILURE;
        }
    }
    /* RDR read clears the sticky completion flag from the previous frame. */
    (void)Xil_In32(SPI_BASEADDR + SPI_RDR);
    /* Custom SPI IP starts automatically on a write to TDR. */
    Xil_Out32(SPI_BASEADDR + SPI_TDR, (u32)data);
    timeout = SPI_POLL_LIMIT;
    while ((Xil_In32(SPI_BASEADDR + SPI_SR) & SPI_RX_DONE) == 0U) {
        if (--timeout == 0U) {
            return XST_FAILURE;
        }
    }
    spi_rx_data = (u8)Xil_In32(SPI_BASEADDR + SPI_RDR);
    return XST_SUCCESS;
}
