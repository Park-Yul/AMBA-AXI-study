// include
#include "button.h"

// define

// variable declarations

// variable definitions

// function declarations

// function definitions
void button_init(button_t *btn, XGpio *gpiox, uint16_t GPIO_Pin)
{
	btn->GPIOx = gpiox;
	btn->GPIO_Pin= GPIO_Pin;
	btn->prevState = RELEASED;

	XGpio_Initialize(btn->GPIOx, GPIO_BTN_DEV_ID);
	uint32_t dirData = XGpio_GetDataDirection(btn->GPIOx, 1);
	dirData |= (1<<GPIO_Pin);
	XGpio_SetDataDirection(btn, 1, dirData);
}

button_state_t button_getState(button_t *btn)
{
	int curState;

	curState = (XGpio_DiscreteRead(btn->GPIOx, 1) & (1<<btn->GPIO_Pin)) == 0 ? 0 : 1;

	if ((btn->prevState ==  RELEASED) && (curState == PUSHED)){
		btn->prevState = PUSHED;
//		HAL_Delay(5);
		usleep(5000);
		return ACT_PUSH;
	}

	else if ((btn->prevState ==  PUSHED) && (curState == RELEASED)){
		btn->prevState = RELEASED;
//		HAL_Delay(5);
		usleep(5000);
		return ACT_RELEASE;
	}
	return NO_ACT;
}
