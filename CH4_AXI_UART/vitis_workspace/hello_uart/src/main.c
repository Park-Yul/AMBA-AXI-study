/* include */
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"
#include "xgpio.h"

/* define */
#define GPIO_FND_DEV_ID XPAR_AXI_GPIO_0_DEVICE_ID	//0
#define GPIO_LED_DEV_ID XPAR_AXI_GPIO_1_DEVICE_ID	//1
#define GPIO_BTN_DEV_ID XPAR_AXI_GPIO_2_DEVICE_ID	//2
#define GPIO_SW_DEV_ID XPAR_AXI_GPIO_3_DEVICE_ID	//3


/* typedef */

/* variable declarations */

/* variable definitions */
XGpio GPIO_LED;

/* function declarations */

/* function definitions */
int main(void) {
	// 1. AXI_GPIO init(LED)
	XGpio_Initialize(&GPIO_LED, GPIO_LED_DEV_ID);
	// 2. select direction
	XGpio_SetDataDirection(&GPIO_LED, 1, 0x0000);	// 0:output mode, 1:input mode

	while(1){
		XGpio_DiscreteWrite(&GPIO_LED, 1, 0xFFFF);
		sleep(1);
		XGpio_DiscreteWrite(&GPIO_LED, 1, 0x0000);
		sleep(1);
	}
}
