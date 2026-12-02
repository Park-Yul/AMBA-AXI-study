#ifndef SRC_DRIVER_BUTTON_BUTTON_H_
#define SRC_DRIVER_BUTTON_BUTTON_H_

// include
#include "xgpio.h"
#include "xparameters.h"
#include "sleep.h"
#include <stdint.h>

// define
#define GPIO_BTN_DEV_ID XPAR_AXI_GPIO_2_DEVICE_ID	//2

// typedef
typedef struct{
	XGpio* GPIOx;
	uint16_t GPIO_Pin;
	int prevState;
} button_t;

typedef enum{
	NO_ACT=0,
	ACT_PUSH,
	ACT_RELEASE
} button_state_t;

typedef enum {
	RELEASED=0,
	PUSHED
} button_act_t;

// variable declarations

// function declarations
//void button_init(button_t *btn, GPIO_TypeDef * GPIOx, uint16_t GPIO_Pin);
void button_init(button_t *btn, XGpio *gpiox, uint16_t GPIO_Pin);
button_state_t button_getState(button_t *btn);


#endif /* SRC_DRIVER_BUTTON_BUTTON_H_ */
