#include "light.h"

static void light_setLed(light_t *light, bool on)
{
	light->ledOn = on;
	HAL_GPIO_WritePin(light->ledGPIOx, light->ledPin,
			on ? GPIO_PIN_SET : GPIO_PIN_RESET);
}

void light_init(light_t *light, ADC_HandleTypeDef *hadc,
		GPIO_TypeDef *ledGPIOx, uint16_t ledPin,
		uint16_t lowThreshold, uint16_t highThreshold,
		bool turnOnWhenLow)
{
	light->hadc = hadc;
	light->ledGPIOx = ledGPIOx;
	light->ledPin = ledPin;
	light->lowThreshold = lowThreshold;
	light->highThreshold = highThreshold;
	light->adcValue = 0;
	light->turnOnWhenLow = turnOnWhenLow;
	light_setLed(light, false);
}

bool light_update(light_t *light)
{
	if (HAL_ADC_Start(light->hadc) != HAL_OK) {
		return false;
	}
	if (HAL_ADC_PollForConversion(light->hadc, 5) != HAL_OK) {
		HAL_ADC_Stop(light->hadc);
		return false;
	}

	light->adcValue = (uint16_t)HAL_ADC_GetValue(light->hadc);
	HAL_ADC_Stop(light->hadc);

	if (light->turnOnWhenLow) {
		if (!light->ledOn && (light->adcValue <= light->lowThreshold)) {
			light_setLed(light, true);
		}
		else if (light->ledOn
				&& (light->adcValue >= light->highThreshold)) {
			light_setLed(light, false);
		}
	}
	else {
		if (!light->ledOn && (light->adcValue >= light->highThreshold)) {
			light_setLed(light, true);
		}
		else if (light->ledOn
				&& (light->adcValue <= light->lowThreshold)) {
			light_setLed(light, false);
		}
	}

	return true;
}

uint16_t light_getValue(const light_t *light)
{
	return light->adcValue;
}

bool light_isLedOn(const light_t *light)
{
	return light->ledOn;
}

