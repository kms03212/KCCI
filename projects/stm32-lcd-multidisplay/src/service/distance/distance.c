/*
 * distance.c
 */

#include "distance.h"

extern TIM_HandleTypeDef htim10;

static uint32_t echo_us;
static uint8_t request_state;
static hcsr04_status_t sensor_state;

void dist_init(void)
{
	HCSR04_init(GPIOC, GPIO_PIN_5, GPIOC, GPIO_PIN_6, &htim10);
	echo_us = 0;
	request_state = 0;
	sensor_state = HCSR04_ERR_NOT_STARTED;
}

void dist_task(void)
{
	if (request_state == 1) {
		sensor_state = HCSR04_getResult(&echo_us);
	}
}

uint8_t dist_request(void)
{
	if (HCSR04_start() == HCSR04_OK) {
		request_state = 1;
		sensor_state = HCSR04_IN_PROGRESS;
		return 1;
	}
	return 0;
}

distance_status_t distance_get(uint16_t *distance_cm)
{
	if (request_state == 0) {
		return DISTANCE_NOT_READY;
	}

	if (sensor_state == HCSR04_IN_PROGRESS) {
		return DISTANCE_IN_PROGRESS;
	}

	request_state = 0;
	if (sensor_state == HCSR04_OK) {
		*distance_cm = (uint16_t)(echo_us * 17 / 1000);
		return DISTANCE_OK;
	}

	return DISTANCE_ERROR;
}

void dist_ISR(void)
{
	HCSR04_echoISR();
}
