/*
 * ap_main.c
 *
 * Top-level application FSM.
 */

#include "ap_main.h"
#include "service/btnEvent/btnEvent.h"
#include "service/Display/Display.h"
#include "service/distance/distance.h"
#include "service/sound/sound.h"
#include "service/StopWatch/StopWatch.h"
#include "service/temp_humid/temp_humid.h"
#include "service/TimeClock/TimeClock.h"

extern TIM_HandleTypeDef htim3;
extern TIM_HandleTypeDef htim4;

static int modeState = TIME_CLOCK_MODE;
static uint16_t distance_cm;
static uint8_t distance_state;

void HAL_TIM_PeriodElapsedCallback(TIM_HandleTypeDef *htim)
{
	if (htim->Instance == TIM3) {
		Disp_ISR();
	}
	else if (htim->Instance == TIM4) {
		TimeClock_ISR();
		StopWatch_ISR();
	}
}

void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin)
{
	if (GPIO_Pin == GPIO_PIN_6) {
		dist_ISR();
	}
}

static void ap_init(void)
{
	TimeClock_init();
	StopWatch_init();
	TH_init();
	dist_init();
	Disp_init();
	sound_init();
	btnEvent_init();

	distance_cm = 0;
	distance_state = 0;

	HAL_TIM_Base_Start_IT(&htim3);
	HAL_TIM_Base_Start_IT(&htim4);
}

static void ap_timeClockMode(btn_evt_t event)
{
	if (event == EVT_MODE) {
		modeState = TEMP_HUMID_MODE;
		sound_mode();
	}
	else if (event == EVT_RUN_STOP) {
		TimeClock_hourUp();
		sound_run();
	}
	else if (event == EVT_CLEAR) {
		TimeClock_minUp();
		sound_clear();
	}
}

static void ap_tempHumidMode(btn_evt_t event)
{
	if (event == EVT_MODE) {
		modeState = DISTANCE_MODE;
		sound_mode();
	}
}

static void ap_distanceMode(btn_evt_t event)
{
	distance_status_t status;

	if (event == EVT_MODE) {
		modeState = STOP_WATCH_MODE;
		distance_state = 0;
		sound_mode();
		return;
	}

	if ((event == EVT_RUN_STOP) && (distance_state == 0)) {
		if (dist_request() == 1) {
			distance_state = 1;
			sound_run();
		}
		else {
			sound_error();
		}
	}

	status = distance_get(&distance_cm);
	if (status == DISTANCE_OK) {
		distance_state = 0;
		sound_stop();
	}
	else if (status == DISTANCE_ERROR) {
		distance_state = 0;
		sound_error();
	}

	Disp_setDistance(distance_cm, distance_state);
}

static void ap_stopWatchMode(btn_evt_t event)
{
	stopWatch_state_t prevState;
	stopWatch_state_t currentState;

	if (event == EVT_MODE) {
		modeState = TIME_CLOCK_MODE;
		sound_mode();
		return;
	}

	prevState = StopWatch_getState();
	StopWatch_task(event);
	currentState = StopWatch_getState();

	if (event == EVT_RUN_STOP) {
		if (currentState == RUN) {
			sound_run();
		}
		else {
			sound_stop();
		}
	}
	else if (event == EVT_CLEAR) {
		if (prevState == RUN) {
			sound_error();
		}
		else {
			sound_clear();
		}
	}
}

int ap_main(void)
{
	btn_evt_t event;

	ap_init();

	while (1) {
		TimeClock_task();
		TH_task();
		dist_task();
		btnEvent_task();
		sound_task();

		event = btnEvent_get();

		switch (modeState) {
		case TIME_CLOCK_MODE:
			ap_timeClockMode(event);
			break;
		case TEMP_HUMID_MODE:
			ap_tempHumidMode(event);
			break;
		case DISTANCE_MODE:
			ap_distanceMode(event);
			break;
		case STOP_WATCH_MODE:
			ap_stopWatchMode(event);
			break;
		default:
			modeState = TIME_CLOCK_MODE;
			break;
		}

		Disp_task(modeState);
	}
}
