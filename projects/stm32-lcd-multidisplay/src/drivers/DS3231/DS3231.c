/*
 * DS3231.c
 *
 *  Created on: 2026. 10. 21.
 *      Author: kccistc
 */

#include "DS3231.h"

#define DS3231_I2C_ADDR    (0x68 << 1)
#define DS3231_TIMEOUT_MS  10
#define DS3231_REG_SEC      0
#define DS3231_REG_DAY      3

static I2C_HandleTypeDef *ds3231_hi2c;

static uint8_t bcd2bin(uint8_t value)
{
	return (uint8_t)(((value >> 4) * 10) + (value & 0x0f));
}

static uint8_t bin2bcd(uint8_t value)
{
	return (uint8_t)(((value / 10) << 4) | (value % 10));
}

static uint8_t readHour(uint8_t hourData)
{
	uint8_t hour;

	if ((hourData & 0x40) == 0) {
		return bcd2bin(hourData & 0x3f);
	}

	hour = bcd2bin(hourData & 0x1f);
	if ((hourData & 0x20) != 0) {
		if (hour != 12) {
			hour += 12;
		}
	}
	else if (hour == 12) {
		hour = 0;
	}

	return hour;
}

void ds3231_init(I2C_HandleTypeDef *hi2c)
{
	ds3231_hi2c = hi2c;
}

void ds3231_getTime(ds3231_time_t *time)
{
	uint8_t data[3];

	HAL_I2C_Mem_Read(ds3231_hi2c, DS3231_I2C_ADDR, DS3231_REG_SEC,
			I2C_MEMADD_SIZE_8BIT, data, 3, DS3231_TIMEOUT_MS);

	time->sec = bcd2bin(data[0] & 0x7f);
	time->min = bcd2bin(data[1] & 0x7f);
	time->hour = readHour(data[2]);
}

void ds3231_setTime(const ds3231_time_t *time)
{
	uint8_t data[3];

	data[0] = bin2bcd(time->sec);
	data[1] = bin2bcd(time->min);
	data[2] = bin2bcd(time->hour);
	HAL_I2C_Mem_Write(ds3231_hi2c, DS3231_I2C_ADDR, DS3231_REG_SEC,
			I2C_MEMADD_SIZE_8BIT, data, 3, DS3231_TIMEOUT_MS);
}

void ds3231_getDate(ds3231_date_t *date)
{
	uint8_t data[4];

	HAL_I2C_Mem_Read(ds3231_hi2c, DS3231_I2C_ADDR, DS3231_REG_DAY,
			I2C_MEMADD_SIZE_8BIT, data, 4, DS3231_TIMEOUT_MS);

	date->day = bcd2bin(data[0] & 0x0f);
	date->date = bcd2bin(data[1] & 0x3f);
	date->month = bcd2bin(data[2] & 0x1f);
	date->year = bcd2bin(data[3]);
}

void ds3231_setDate(const ds3231_date_t *date)
{
	uint8_t data[4];

	data[0] = bin2bcd(date->day);
	data[1] = bin2bcd(date->date);
	data[2] = bin2bcd(date->month);
	data[3] = bin2bcd(date->year);
	HAL_I2C_Mem_Write(ds3231_hi2c, DS3231_I2C_ADDR, DS3231_REG_DAY,
			I2C_MEMADD_SIZE_8BIT, data, 4, DS3231_TIMEOUT_MS);
}

void ds3231_getDateTime(ds3231_datetime_t *dateTime)
{
	uint8_t data[7];

	HAL_I2C_Mem_Read(ds3231_hi2c, DS3231_I2C_ADDR, DS3231_REG_SEC,
			I2C_MEMADD_SIZE_8BIT, data, 7, DS3231_TIMEOUT_MS);

	dateTime->time.sec = bcd2bin(data[0] & 0x7f);
	dateTime->time.min = bcd2bin(data[1] & 0x7f);
	dateTime->time.hour = readHour(data[2]);
	dateTime->date.day = bcd2bin(data[3] & 0x0f);
	dateTime->date.date = bcd2bin(data[4] & 0x3f);
	dateTime->date.month = bcd2bin(data[5] & 0x1f);
	dateTime->date.year = bcd2bin(data[6]);
}

void ds3231_setDateTime(const ds3231_datetime_t *dateTime)
{
	uint8_t data[7];

	data[0] = bin2bcd(dateTime->time.sec);
	data[1] = bin2bcd(dateTime->time.min);
	data[2] = bin2bcd(dateTime->time.hour);
	data[3] = bin2bcd(dateTime->date.day);
	data[4] = bin2bcd(dateTime->date.date);
	data[5] = bin2bcd(dateTime->date.month);
	data[6] = bin2bcd(dateTime->date.year);
	HAL_I2C_Mem_Write(ds3231_hi2c, DS3231_I2C_ADDR, DS3231_REG_SEC,
			I2C_MEMADD_SIZE_8BIT, data, 7, DS3231_TIMEOUT_MS);
}
