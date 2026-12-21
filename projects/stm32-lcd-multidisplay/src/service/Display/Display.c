/*
 * Display.c
 */

#include "Display.h"
#include "../../../driver/fnd/fnd.h"
#include "../../../driver/lcd/lcd.h"
#include "../../../driver/led/led.h"
#include "../StopWatch/StopWatch.h"
#include "../temp_humid/temp_humid.h"
#include "../TimeClock/TimeClock.h"
#include <stdio.h>

extern I2C_HandleTypeDef hi2c1;

static led_t led_clock;
static led_t led_stopwatch;
static led_t led_run;
static led_t led_stop;

static uint16_t display_distance;
static uint8_t display_distance_state;

static void Disp_led(int mode)
{
	stopWatch_state_t stopwatch_state = StopWatch_getState();

	if (mode == TIME_CLOCK_MODE) {
		led_on(&led_clock);
	}
	else {
		led_off(&led_clock);
	}

	if (mode == STOP_WATCH_MODE) {
		led_on(&led_stopwatch);
		if (stopwatch_state == RUN) {
			led_on(&led_run);
			led_off(&led_stop);
		}
		else {
			led_off(&led_run);
			led_on(&led_stop);
		}
	}
	else {
		led_off(&led_stopwatch);
		led_off(&led_run);
		led_off(&led_stop);
	}
}

static void Disp_fnd(void)
{
	stopWatch_t *time = StopWatch_getTimeData();
	uint16_t number;

	number = (uint16_t)((time->min % 10) * 1000
			+ time->sec * 10
			+ time->msec / 10);
	fnd_set_num(number);
	fnd_set_dp(FND_DIGIT_1, FND_DP_ON);
	fnd_set_dp(FND_DIGIT_2, FND_DP_OFF);
	if (time->msec < 50) {
		fnd_set_dp(FND_DIGIT_3, FND_DP_ON);
	}
	else {
		fnd_set_dp(FND_DIGIT_3, FND_DP_OFF);
	}
}

static void Disp_lcd(int mode)
{
	static uint32_t prevTime = 0;
	TimeClock_t *clock;
	stopWatch_t *stopwatch;
	dht11_data_t temp_humid;
	char line[20];
	const char *day[7] = {"SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"};
	uint8_t day_index;

	if (HAL_GetTick() - prevTime < 100) {
		return;
	}
	prevTime = HAL_GetTick();

	clock = TimeClock_getTimeData();
	stopwatch = StopWatch_getTimeData();

	if (mode == TIME_CLOCK_MODE) {
		sprintf(line, "CLOCK   %02d:%02d:%02d",
				clock->hour, clock->min, clock->sec);
	}
	else if (mode == TEMP_HUMID_MODE) {
		sprintf(line, "TEMP/HUM%02d:%02d:%02d",
				clock->hour, clock->min, clock->sec);
	}
	else if (mode == DISTANCE_MODE) {
		sprintf(line, "DIST    %02d:%02d:%02d",
				clock->hour, clock->min, clock->sec);
	}
	else {
		sprintf(line, "STOPWAT %02d:%02d:%02d",
				clock->hour, clock->min, clock->sec);
	}
	Lcd_writeStringXY(0, 0, line);

	if (mode == TIME_CLOCK_MODE) {
		day_index = 0;
		if ((clock->day >= 1) && (clock->day <= 7)) {
			day_index = clock->day - 1;
		}
		sprintf(line, "20%02d.%02d.%02d %s  ",
				clock->year, clock->month, clock->date, day[day_index]);
	}
	else if (mode == TEMP_HUMID_MODE) {
		TH_getTempHumid(&temp_humid);
		sprintf(line, "T:%2dC  H:%2d%%    ",
				temp_humid.t_int, temp_humid.h_int);
	}
	else if (mode == DISTANCE_MODE) {
		if (display_distance_state == 1) {
			sprintf(line, "MEASURING...    ");
		}
		else {
			sprintf(line, "DIST: %3d cm    ", display_distance);
		}
	}
	else {
		sprintf(line, "%02d:%02d:%02d:%02d     ",
				stopwatch->hour, stopwatch->min,
				stopwatch->sec, stopwatch->msec);
	}
	Lcd_writeStringXY(1, 0, line);
}

void Disp_init(void)
{
	led_init(&led_clock, GPIOB, GPIO_PIN_15);
	led_init(&led_stopwatch, GPIOB, GPIO_PIN_14);
	led_init(&led_stop, GPIOB, GPIO_PIN_13);
	led_init(&led_run, GPIOC, GPIO_PIN_4);
	Lcd_init(&hi2c1);

	display_distance = 0;
	display_distance_state = 0;
}

void Disp_task(int mode)
{
	Disp_led(mode);
	Disp_fnd();
	Disp_lcd(mode);
}

void Disp_setDistance(uint16_t distance, uint8_t state)
{
	display_distance = distance;
	display_distance_state = state;
}

void Disp_ISR(void)
{
	fnd_show_number();
}
