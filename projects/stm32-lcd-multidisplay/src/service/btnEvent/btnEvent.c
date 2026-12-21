/*
 * btnEvent.c
 *
 * Button events are stored in que_buffer and consumed by the application FSM.
 */

#include "btnEvent.h"
#include "../../../driver/button/button.h"
#include "../../../common/queue/que_buffer.h"

#define BUTTON_QUEUE_SIZE  8
#define BUTTON_SCAN_MS    10

static button_t btn_mode;
static button_t btn_run_stop;
static button_t btn_clear;

static btn_evt_t button_storage[BUTTON_QUEUE_SIZE];
static que_buf_t button_queue;

void btnEvent_init(void)
{
	button_init(&btn_mode, GPIOC, GPIO_PIN_0);
	button_init(&btn_run_stop, GPIOC, GPIO_PIN_1);
	button_init(&btn_clear, GPIOC, GPIO_PIN_3);

	que_buf_init(&button_queue, button_storage,
			sizeof(btn_evt_t), BUTTON_QUEUE_SIZE);
}

void btnEvent_task(void)
{
	static uint32_t prevTime = 0;
	btn_evt_t event;

	if (HAL_GetTick() - prevTime < BUTTON_SCAN_MS) {
		return;
	}
	prevTime = HAL_GetTick();

	if (button_getState(&btn_mode) == ACT_RELEASE) {
		event = EVT_MODE;
		que_put(&button_queue, &event);
	}
	if (button_getState(&btn_run_stop) == ACT_RELEASE) {
		event = EVT_RUN_STOP;
		que_put(&button_queue, &event);
	}
	if (button_getState(&btn_clear) == ACT_RELEASE) {
		event = EVT_CLEAR;
		que_put(&button_queue, &event);
	}
}

btn_evt_t btnEvent_get(void)
{
	btn_evt_t event;

	if (que_get(&button_queue, &event) == false) {
		return EVT_NONE;
	}
	return event;
}
