
#include <stdio.h>
#include <stdint.h>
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

#define GPIOB_BASEADDR 	0x44A10000
#define GPIOB_CR		*(uint32_t)(GPIOB_BASEADDR +  0x00)
#define GPIOB_ODR		*(uint32_t)(GPIOB_BASEADDR +  0x04)
#define GPIOB_IDR		*(uint32_t)(GPIOB_BASEADDR +  0x08)

#define GPIOC_BASEADDR 	0x44A20000
#define GPIOC_CR		*(uint32_t)(GPIOC_BASEADDR +  0x00)
#define GPIOC_ODR		*(uint32_t)(GPIOC_BASEADDR +  0x04)
#define GPIOC_IDR		*(uint32_t)(GPIOC_BASEADDR +  0x08)

#define GPIOD_BASEADDR 	0x44A30000
#define GPIOD_CR		*(uint32_t)(GPIOD_BASEADDR +  0x00)
#define GPIOD_ODR		*(uint32_t)(GPIOD_BASEADDR +  0x04)
#define GPIOD_IDR		*(uint32_t)(GPIOD_BASEADDR +  0x08)

#define GPIOE_BASEADDR 	0x44A40000
#define GPIOE_CR		*(uint32_t)(GPIOE_BASEADDR +  0x00)
#define GPIOE_ODR		*(uint32_t)(GPIOE_BASEADDR +  0x04)
#define GPIOE_IDR		*(uint32_t)(GPIOE_BASEADDR +  0x08)

#define GPIOA		((GPIO_Typedef *)(GPIOA_BASEADDR))
#define GPIOB		((GPIO_Typedef *)(GPIOB_BASEADDR))
#define GPIOC		((GPIO_Typedef *)(GPIOC_BASEADDR))
#define GPIOD		((GPIO_Typedef *)(GPIOD_BASEADDR))
#define GPIOE		((GPIO_Typedef *)(GPIOE_BASEADDR))

typedef enum {
	LED_OFF,
	LED_ON,
	LED_ROUND_LEFT,
	LED_ROUND_RIGHT
}led_state_e;

led_state_e led_state = LED_OFF;
uint32_t led_round[4] = {0x01, 0x00, 0x00, 0x00};
uint32_t * pRound = led_round;

void btn_state(void){
	if(GPIOE->IDR==0x00000001) led_state = LED_ON;
	else if(GPIOE->IDR==0x00000002) led_state = LED_ROUND_LEFT;
	else if(GPIOE->IDR==0x00000004) led_state = LED_ROUND_RIGHT;
	else if(GPIOE->IDR==0x00000008) led_state = LED_OFF;
}

void task_init(void){
//	print("Hello World\n\r");
//	print("Successfully ran Hello World application\n\r");
	led_state = LED_OFF;
	led_round[0] = 0x01;
	led_round[1] = 0x00;
	led_round[2] = 0x00;
	led_round[3] = 0x00;
	pRound = led_round;

	GPIOA->CR = 0x0000000F; // GPIOA_CR 4bit output mode;
	GPIOB->CR = 0x0000000F; // GPIOB_CR 4bit output mode;
	GPIOC->CR = 0x0000000F; // GPIOC_CR 4bit output mode;
	GPIOD->CR = 0x0000000F; // GPIOE_CR 4bit output mode;
	GPIOE->CR = 0x00000000; // GPIOE_CR 4bit input mode;
}

void task_on(void){
	GPIOA->ODR = 0x0000000F;
	GPIOB->ODR = 0x0000000F;
	GPIOC->ODR = 0x0000000F;
	GPIOD->ODR = 0x0000000F;
}

void task_left(void){
	if(pRound == led_round){
		if(*pRound == 0x00000008){
			*pRound = 0x00;
			pRound += 1;
			*pRound = 0x01;
		}
		else *pRound = (*pRound << 1);
	}
	else if(pRound == (led_round + 1)){
		if(*pRound == 0x00000008){
			*pRound = 0x00;
			pRound += 1;
			*pRound = 0x01;
		}
		else *pRound = (*pRound << 1);
	}
	else if(pRound == (led_round + 2)){
		if(*pRound == 0x00000008){
			*pRound = 0x00;
			pRound += 1;
			*pRound = 0x01;
		}
		else *pRound = (*pRound << 1);
	}
	else if(pRound == (led_round + 3)){
		if(*pRound == 0x00000008){
			pRound = led_round;
			led_round[0] = 0x01;
			led_round[1] = 0x00;
			led_round[2] = 0x00;
			led_round[3] = 0x00;
		}
		else *pRound = (*pRound << 1);
	}
	GPIOA->ODR = led_round[0];
	GPIOB->ODR = led_round[1];
	GPIOC->ODR = led_round[2];
	GPIOD->ODR = led_round[3];
	usleep(50000);
}


void task_right(void){
	if(pRound == led_round){
		if(*pRound == 0x00000001){
			pRound = led_round + 3;
			led_round[0] = 0x00;
			led_round[1] = 0x00;
			led_round[2] = 0x00;
			led_round[3] = 0x08;
		}
		else *pRound = (*pRound >> 1);
	}
	else if(pRound == (led_round + 1)){
		if(*pRound == 0x00000001){
			*pRound = 0x00;
			pRound -= 1;
			*pRound = 0x08;
		}
		else *pRound = (*pRound >> 1);
	}
	else if(pRound == (led_round + 2)){
		if(*pRound == 0x00000001){
			*pRound = 0x00;
			pRound -= 1;
			*pRound = 0x08;
		}
		else *pRound = (*pRound >> 1);
	}
	else if(pRound == (led_round + 3)){
		if(*pRound == 0x00000001){
			*pRound = 0x00;
			pRound -= 1;
			*pRound = 0x08;
		}
		else *pRound = (*pRound >> 1);
	}
	GPIOA->ODR = led_round[0];
	GPIOB->ODR = led_round[1];
	GPIOC->ODR = led_round[2];
	GPIOD->ODR = led_round[3];
	usleep(50000);
}

void task_off(void){
	GPIOA->ODR = 0x00000000;
	GPIOB->ODR = 0x00000000;
	GPIOC->ODR = 0x00000000;
	GPIOD->ODR = 0x00000000;
}

int main()
{
	task_init();
	while(1) {
		switch (led_state){
		case LED_OFF:
			btn_state();
			task_off();
			break;
		case LED_ON:
			btn_state();
			task_on();
			break;
		case LED_ROUND_LEFT:
			btn_state();
			task_left();
			break;
		case LED_ROUND_RIGHT:
			btn_state();
			task_right();
			break;
		default:
			break;
		}
	}
	return 0;
}

