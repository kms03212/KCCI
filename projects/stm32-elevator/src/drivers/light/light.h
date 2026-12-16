#ifndef SRC_DRIVER_LIGHT_LIGHT_H_
#define SRC_DRIVER_LIGHT_LIGHT_H_

#include "stm32f4xx_hal.h"
#include <stdbool.h>

typedef struct {
	ADC_HandleTypeDef *hadc;
	GPIO_TypeDef *ledGPIOx;
	uint16_t ledPin;
	uint16_t lowThreshold;
	uint16_t highThreshold;
	uint16_t adcValue;
	bool turnOnWhenLow;
	bool ledOn;
} light_t;

void light_init(light_t *light, ADC_HandleTypeDef *hadc,
		GPIO_TypeDef *ledGPIOx, uint16_t ledPin,
		uint16_t lowThreshold, uint16_t highThreshold,
		bool turnOnWhenLow);
bool light_update(light_t *light);
uint16_t light_getValue(const light_t *light);
bool light_isLedOn(const light_t *light);

#endif /* SRC_DRIVER_LIGHT_LIGHT_H_ */

