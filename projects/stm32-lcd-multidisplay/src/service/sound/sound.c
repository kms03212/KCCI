/*
 * sound.c
 *
 * Non-blocking short button sounds. sound_task() turns the buzzer off later,
 * so the application can continue to scan buttons and update the displays.
 */

#include "sound.h"
#include "../../../driver/buzzer/buzzer.h"

#define MODE_FREQ_HZ   1047
#define RUN_FREQ_HZ    1319
#define STOP_FREQ_HZ    784
#define CLEAR_FREQ_HZ   523
#define ERROR_FREQ_HZ   262

#define BUTTON_SOUND_MS  50
#define ERROR_SOUND_MS   80

extern TIM_HandleTypeDef htim1;

static uint8_t sound_state;
static uint32_t sound_start_time;
static uint32_t sound_duration;

static void sound_start(uint32_t frequency, uint32_t duration)
{
	buzzer_on(frequency);
	sound_start_time = HAL_GetTick();
	sound_duration = duration;
	sound_state = 1;
}

void sound_init(void)
{
	buzzer_init(&htim1, TIM_CHANNEL_4);
	sound_state = 0;
}

void sound_task(void)
{
	if (sound_state == 0) {
		return;
	}

	if (HAL_GetTick() - sound_start_time >= sound_duration) {
		buzzer_off();
		sound_state = 0;
	}
}

void sound_mode(void)
{
	sound_start(MODE_FREQ_HZ, BUTTON_SOUND_MS);
}

void sound_run(void)
{
	sound_start(RUN_FREQ_HZ, BUTTON_SOUND_MS);
}

void sound_stop(void)
{
	sound_start(STOP_FREQ_HZ, BUTTON_SOUND_MS);
}

void sound_clear(void)
{
	sound_start(CLEAR_FREQ_HZ, BUTTON_SOUND_MS);
}

void sound_error(void)
{
	sound_start(ERROR_FREQ_HZ, ERROR_SOUND_MS);
}
