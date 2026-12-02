
#ifndef SRC_MY_UART_MY_UART_H_
#define SRC_MY_UART_MY_UART_H_
/* include */
#include "xparameters.h"
#include <stdint.h>

/* define */
#define UART_BASEADDR	XPAR_UART_0_S00_AXI_BASEADDR
#define UART0			((UART_TypeDef *)UART_BASEADDR)

/* typedef */
typedef struct{
	uint32_t SR;
	uint32_t TDR;
	uint32_t RDR;
	uint32_t CR;
}UART_TypeDef;

/* variable declarations */

/* function declarations */
void UART_Transmit(UART_TypeDef *uart, uint8_t data);
uint8_t UART_Receiver(UART_TypeDef *uart);
uint8_t UART_RxAvailable(UART_TypeDef *uart);

#endif /* SRC_MY_UART_MY_UART_H_ */
