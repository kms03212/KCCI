/*
 * photo_inter.c
 *
 *  Created on: 2026. 11. 5.
 *      Author: kccistc
 */

#include "photo_inter.h"

void photo_inter_init(photo_inter_t *sensor, GPIO_TypeDef *GPIOx,
		uint16_t GPIO_Pin, GPIO_PinState detectedState)
{
	sensor->GPIOx = GPIOx;
	sensor->GPIO_Pin = GPIO_Pin;
	sensor->detectedState = detectedState;
	sensor->event = PHOTO_INTER_EVENT_NONE;
}

bool photo_inter_isDetected(const photo_inter_t *sensor)
{
	return HAL_GPIO_ReadPin(sensor->GPIOx, sensor->GPIO_Pin)
			== sensor->detectedState;
}

void photo_inter_irqHandler(photo_inter_t *sensor, uint16_t GPIO_Pin)
{
	if (sensor->GPIO_Pin != GPIO_Pin) {
		return;
	}

	if (photo_inter_isDetected(sensor)) {
		sensor->event = PHOTO_INTER_EVENT_DETECTED;
	}
	else if (sensor->event != PHOTO_INTER_EVENT_DETECTED) {
		sensor->event = PHOTO_INTER_EVENT_RELEASED;
	}
}

photo_inter_event_t photo_inter_getEvent(photo_inter_t *sensor)
{
	uint32_t mask = __get_PRIMASK();
	__disable_irq();
	photo_inter_event_t event = sensor->event;

	sensor->event = PHOTO_INTER_EVENT_NONE;
	__set_PRIMASK(mask);
	return event;
}


