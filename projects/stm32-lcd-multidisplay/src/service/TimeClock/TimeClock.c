/*
 * TimeClock.c
 */

#include "TimeClock.h"
#include "../../../driver/DS3231/DS3231.h"

extern I2C_HandleTypeDef hi2c1;

static TimeClock_t timeClockData;

void TimeClock_init(void)
{
	ds3231_init(&hi2c1);
	timeClockData.msec = 0;
	TimeClock_task();
}

TimeClock_t *TimeClock_getTimeData(void)
{
	return &timeClockData;
}

void TimeClock_ISR(void)
{
	if (timeClockData.msec < 99) {
		timeClockData.msec++;
	}
	else {
		timeClockData.msec = 0;
	}
}

void TimeClock_task(void)
{
	static uint32_t prevTime = 0;
	ds3231_datetime_t rtcTime;

	if ((prevTime != 0) && (HAL_GetTick() - prevTime < 1000)) {
		return;
	}
	prevTime = HAL_GetTick();

	ds3231_getDateTime(&rtcTime);
	timeClockData.year = rtcTime.date.year;
	timeClockData.month = rtcTime.date.month;
	timeClockData.date = rtcTime.date.date;
	timeClockData.day = rtcTime.date.day;
	timeClockData.hour = rtcTime.time.hour;
	timeClockData.min = rtcTime.time.min;
	timeClockData.sec = rtcTime.time.sec;
}

void TimeClock_hourUp(void)
{
	ds3231_time_t rtcTime;

	ds3231_getTime(&rtcTime);
	rtcTime.hour++;
	if (rtcTime.hour > 23) {
		rtcTime.hour = 0;
	}
	ds3231_setTime(&rtcTime);
	timeClockData.hour = rtcTime.hour;
}

void TimeClock_minUp(void)
{
	ds3231_time_t rtcTime;

	ds3231_getTime(&rtcTime);
	rtcTime.min++;
	if (rtcTime.min > 59) {
		rtcTime.min = 0;
	}
	rtcTime.sec = 0;
	ds3231_setTime(&rtcTime);
	timeClockData.min = rtcTime.min;
	timeClockData.sec = 0;
}
