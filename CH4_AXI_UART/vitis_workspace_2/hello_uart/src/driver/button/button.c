// include
#include "button.h"

// define
#define GPIO_BTN_DEV_ID XPAR_AXI_GPIO_2_DEVICE_ID	//2

// variable declarations

// variable definitions

// function declarations

// function definitions
void button_init(button_t *btn, uint16_t GPIO_Pin)
{
	XGpio_Initialize(btn, GPIO_BTN_DEV_ID);
	XGpio_SetDataDirection(btn, 1, 0xffff);	// 0:output mode, 1:input mode
	btn->GPIOx = GPIOx;
	btn->GPIO_Pin= GPIO_Pin;
	btn->prevState = RELEASED;
}

button_state_t button_getState(button_t *btn)
{
	int curState;

	curState = HAL_GPIO_ReadPin(btn->GPIOx, btn->GPIO_Pin);

	if ((btn->prevState ==  RELEASED) && (curState == PUSHED)){
		btn->prevState = PUSHED;
		HAL_Delay(5);
		return ACT_PUSH;
	}

	else if ((btn->prevState ==  PUSHED) && (curState == RELEASED)){
		btn->prevState = RELEASED;
		HAL_Delay(5);
		return ACT_RELEASE;
	}
	return NO_ACT;
}
