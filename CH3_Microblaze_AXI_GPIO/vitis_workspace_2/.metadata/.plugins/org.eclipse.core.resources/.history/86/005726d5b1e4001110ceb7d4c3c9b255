
#include <stdio.h>
#include <stdint.h>
#include "platform.h"
#include "xil_printf.h"
#include "sleep.h"

typedef struct{
	uint32_t CR;
	uint32_t ODR;
	uint32_t IDR;
}GPIO_Typedef;

#define GPIOA_BASEADDR 	0x44A00000
#define GPIOA_CR		*(uint32_t)(GPIOA_BASEADDR +  0x00)
#define GPIOA_ODR		*(uint32_t)(GPIOA_BASEADDR +  0x04)
#define GPIOA_IDR		*(uint32_t)(GPIOA_BASEADDR +  0x08)

#define GPIOA		((GPIO_Typedef *)(GPIOA_BASEADDR))

int main()
{
    init_platform();

    print("Hello World\n\r");
    print("Successfully ran Hello World application\n\r");
    cleanup_platform();

    GPIOA->CR = 0x0000000F; // CR 4bit output mode;

    while(1) {
    	GPIOA->ODR= 0x0F;
    	usleep(200000);
    	GPIOA->ODR = 0x00;
    	usleep(200000);
    }
    return 0;
}

