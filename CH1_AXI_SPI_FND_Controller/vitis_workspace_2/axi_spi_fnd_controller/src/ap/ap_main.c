/* include */
#include "ap_main.h"
#include "service/display/display.h"

/* define */

/* typedef */

/* variable declarations */

/* variable definitions */
static XIntc intc;
static volatile bool uart_rx_flag;

/* function declarations */
static int ap_init(void);
static void ap_task(void);
static void uart_rx_isr(void *callback_ref);
static int uart_interrupt_init(void);

/* function definitions */


void ap_main(void){
    if (ap_init() != XST_SUCCESS) {
        return;
    }
    while (1) {
        ap_task();
    }
}

static int ap_init(void){
	uart_rx_flag = false;
	display_init();
    return uart_interrupt_init();
}

static void ap_task(void)
{
    bool pending;

    microblaze_disable_interrupts();
    pending = uart_rx_flag;
    uart_rx_flag = false;
    microblaze_enable_interrupts();

    if (pending) {
        display_ISR();
    }
}

static void uart_rx_isr(void *callback_ref)
{
    (void)callback_ref;
    uart_rx_flag = true;
}

static int uart_interrupt_init(void)
{
    int status;

    /* 1. Initialize the interrupt controller */
    status = XIntc_Initialize(&intc, XPAR_INTC_0_DEVICE_ID);
    if (status != XST_SUCCESS)
        return status;

    /* 2. Register the UART ISR */
    status = XIntc_Connect(
        &intc,           // Interrupt controller instance
        UART_INTR_ID,    // UART interrupt ID
        uart_rx_isr,     // Interrupt service routine
        NULL             // Callback argument passed to the ISR
    );
    if (status != XST_SUCCESS)
        return status;

    /* 3. Start the interrupt controller */
    status = XIntc_Start(&intc, XIN_REAL_MODE);
    if (status != XST_SUCCESS)
        return status;

    /* 4. Register the INTC handler with the CPU */
    Xil_ExceptionInit();
    Xil_ExceptionRegisterHandler(
        XIL_EXCEPTION_ID_INT,
        (Xil_ExceptionHandler)XIntc_InterruptHandler,
        &intc
    );

    /* 5. Enable the INTC channel, UART interrupt, and CPU interrupts */
    XIntc_Enable(&intc, UART_INTR_ID);
    XUartLite_EnableIntr(XPAR_UARTLITE_0_BASEADDR);
    Xil_ExceptionEnable();

    return XST_SUCCESS;
}
