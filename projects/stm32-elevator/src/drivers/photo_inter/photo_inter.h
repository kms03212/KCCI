/*
 * photo_inter.h
 *
 *  Created on: 2026. 11. 5.
 *      Author: kccistc
 */

#ifndef SRC_DRIVER_PHOTO_INTER_PHOTO_INTER_H_
#define SRC_DRIVER_PHOTO_INTER_PHOTO_INTER_H_

#include "stm32f4xx_hal.h"
#include <stdbool.h>

typedef enum {
	PHOTO_INTER_EVENT_NONE,
	PHOTO_INTER_EVENT_DETECTED,
	PHOTO_INTER_EVENT_RELEASED,
} photo_inter_event_t;

typedef struct {
	GPIO_TypeDef *GPIOx;
	uint16_t GPIO_Pin;
	GPIO_PinState detectedState;
	volatile photo_inter_event_t event;
} photo_inter_t;

void photo_inter_init(photo_inter_t *sensor, GPIO_TypeDef *GPIOx,
		uint16_t GPIO_Pin, GPIO_PinState detectedState);
bool photo_inter_isDetected(const photo_inter_t *sensor);
void photo_inter_irqHandler(photo_inter_t *sensor, uint16_t GPIO_Pin);
photo_inter_event_t photo_inter_getEvent(photo_inter_t *sensor);

#endif /* SRC_DRIVER_PHOTO_INTER_PHOTO_INTER_H_ */

