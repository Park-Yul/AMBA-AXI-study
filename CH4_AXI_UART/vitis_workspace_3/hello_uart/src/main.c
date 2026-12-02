/* include */
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"
#include "xgpio.h"
#include "driver/my_uart/my_uart.h"
#include <stdint.h>

/* define */
#define GPIO_FND_DEV_ID XPAR_AXI_GPIO_0_DEVICE_ID	//0
#define GPIO_LED_DEV_ID XPAR_AXI_GPIO_1_DEVICE_ID	//1
#define GPIO_SW_DEV_ID XPAR_AXI_GPIO_3_DEVICE_ID	//3

/* typedef */

/* variable declarations */

/* variable definitions */
static XGpio GPIO_LED;
static XGpio GPIO_SW;
static XGpio GPIO_BTN;


/* function declarations */

/* function definitions */
int main(void) {
	uint16_t sw_data;
	uint8_t tx_data = 'a';
	uint8_t rx_data;
	// 1. AXI_GPIO init
	XGpio_Initialize(&GPIO_LED, GPIO_LED_DEV_ID);
	XGpio_Initialize(&GPIO_SW, GPIO_SW_DEV_ID);
	// 2. select direction
	XGpio_SetDataDirection(&GPIO_LED, 1, 0x0000);	// mask -> 0:output mode, 1:input mode
	XGpio_SetDataDirection(&GPIO_SW, 1, 0xFFFF);	// mask -> 0:output mode, 1:input mode

	while(1){
		UART_Transmit(UART0, tx_data);
		if(tx_data == 'z') tx_data = 'a';
		else tx_data++;

		sleep(1);

		if(UART_RxAvailable(UART0)){
			rx_data = UART_Receiver(UART0);
			xil_printf("received %c\n", rx_data);
		}

//		XGpio_DiscreteWrite(&GPIO_LED, 1, 0xFFFF);
//		sleep(1);
//		XGpio_DiscreteWrite(&GPIO_LED, 1, 0x0000);
//		sleep(1);
	}
	return 0;
}
