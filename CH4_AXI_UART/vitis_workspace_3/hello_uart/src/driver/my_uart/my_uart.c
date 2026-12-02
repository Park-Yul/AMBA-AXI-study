/* include */
#include "my_uart.h"

/* define */

/* typedef */

/* variable declarations */

/* variable definitions */

/* function declarations */

/* function definitions */

void UART_Transmit(UART_TypeDef *uart, uint8_t data){
	while(uart->SR & (1<<0));
	uart->TDR = data;
}

uint8_t UART_Receiver(UART_TypeDef *uart){
	while(!(uart->SR & (1<<1)));
	return (uint8_t)uart->RDR;

}

uint8_t UART_RxAvailable(UART_TypeDef *uart){
	return (uart->SR & (1<<1)) ? 1 : 0;
}
