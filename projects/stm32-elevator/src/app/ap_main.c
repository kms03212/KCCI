/*
 * ap_main.c
 *
 *  Created on: 2026. 11. 5.
 *      Author: kccistc
 */

#include "ap_main.h"
#include "../driver/button/button.h"
#include "../driver/led/led.h"
#include "../driver/photo_inter/photo_inter.h"
#include "../driver/StepMotor/StepMotor.h"
#include "../driver/fnd/fnd.h"
#include "../driver/lcd/lcd.h"
#include "../driver/DS3231/DS3231.h"
#include "../driver/DHT11/DHT11.h"
#include "../driver/light/light.h"
#include "../driver/buzzer/buzzer.h"
#include "../common/queue/que_buffer.h"
#include "service/elevator/elevator.h"
#include <stdio.h>
#include <string.h>

#define MOTOR_STEP_INTERVAL_MS 1
#define CLOCK_UPDATE_INTERVAL_MS 1000
#define DHT11_UPDATE_INTERVAL_MS 2000
#define LIGHT_UPDATE_INTERVAL_MS 100
#define LIGHT_LOW_THRESHOLD 3000
#define LIGHT_HIGH_THRESHOLD 3500
#define LIGHT_TURN_ON_WHEN_LOW false
#define BUTTON_SOUND_FREQUENCY 2000
#define BUTTON_SOUND_TIME_MS 80
#define ARRIVAL_SOUND1_FREQUENCY 1200
#define ARRIVAL_SOUND1_TIME_MS 150
#define ARRIVAL_SOUND_GAP_MS 80
#define ARRIVAL_SOUND2_FREQUENCY 1800
#define ARRIVAL_SOUND2_TIME_MS 250
#define STANDBY_DELAY_MS 10000
#define MORNING_START_HOUR 7
#define DAY_START_HOUR 10
#define EVENING_START_HOUR 17
#define STANDBY_END_HOUR 21
#define UART_STATUS_INTERVAL_MS 500
#define UART_RX_QUEUE_SIZE 64
#define UART_COMMAND_SIZE 32
#define UART_TX_BUFFER_SIZE 160

extern I2C_HandleTypeDef hi2c1;
extern ADC_HandleTypeDef hadc1;
extern TIM_HandleTypeDef htim1;
extern UART_HandleTypeDef huart2;

typedef enum {
	BUZZER_SOUND_IDLE,
	BUZZER_SOUND_BUTTON,
	BUZZER_SOUND_ARRIVAL1,
	BUZZER_SOUND_ARRIVAL_GAP,
	BUZZER_SOUND_ARRIVAL2,
} buzzer_sound_state_t;

static photo_inter_t floor1Sensor;
static photo_inter_t floor2Sensor;
static photo_inter_t floor3Sensor;

static led_t floor1Led;
static led_t floor2Led;
static led_t floor3Led;

static button_t floor1Button;
static button_t floor2Button;
static button_t floor3Button;

static stepMotor_pin_t elevatorMotorPins = {
		.port = {GPIOA, GPIOA, GPIOA, GPIOB},
		.pin = {GPIO_PIN_0, GPIO_PIN_1, GPIO_PIN_4, GPIO_PIN_0},
};

static stepMotor_t elevatorMotor = {
		.pin = &elevatorMotorPins,
		.stepCounter = 0,
};

static elevator_t elevator;
static uint8_t displayedFloor;
static uint8_t arrivalLedFloor;
static uint32_t prevClockUpdateTime;
static uint32_t prevDht11UpdateTime;
static ds3231_time_t currentTime;
static bool clockValid;
static bool dhtValid;
static uint8_t currentTemperature;
static uint8_t currentHumidity;
static uint32_t lastElevatorActivityTime;
static light_t cabinLight;
static uint32_t prevLightUpdateTime;
static buzzer_sound_state_t buzzerSoundState;
static uint32_t buzzerSoundStartTime;
static que_buf_t uartRxQueue;
static uint8_t uartRxStorage[UART_RX_QUEUE_SIZE];
static uint8_t uartRxByte;
static char uartCommand[UART_COMMAND_SIZE];
static uint8_t uartCommandIndex;
static char uartTxBuffer[UART_TX_BUFFER_SIZE];
static volatile bool uartTxBusy;
static uint32_t prevUartStatusTime;

static void ap_startButtonSound(void)
{
	if (buzzerSoundState != BUZZER_SOUND_IDLE) {
		return;
	}

	buzzer_on(BUTTON_SOUND_FREQUENCY);
	buzzerSoundStartTime = HAL_GetTick();
	buzzerSoundState = BUZZER_SOUND_BUTTON;
}

static void ap_startArrivalSound(void)
{
	buzzer_on(ARRIVAL_SOUND1_FREQUENCY);
	buzzerSoundStartTime = HAL_GetTick();
	buzzerSoundState = BUZZER_SOUND_ARRIVAL1;
}

static void ap_updateBuzzer(void)
{
	uint32_t elapsed = HAL_GetTick() - buzzerSoundStartTime;

	if (buzzerSoundState == BUZZER_SOUND_BUTTON
			&& elapsed >= BUTTON_SOUND_TIME_MS) {
		buzzer_off();
		buzzerSoundState = BUZZER_SOUND_IDLE;
	}
	else if (buzzerSoundState == BUZZER_SOUND_ARRIVAL1
			&& elapsed >= ARRIVAL_SOUND1_TIME_MS) {
		buzzer_off();
		buzzerSoundStartTime = HAL_GetTick();
		buzzerSoundState = BUZZER_SOUND_ARRIVAL_GAP;
	}
	else if (buzzerSoundState == BUZZER_SOUND_ARRIVAL_GAP
			&& elapsed >= ARRIVAL_SOUND_GAP_MS) {
		buzzer_on(ARRIVAL_SOUND2_FREQUENCY);
		buzzerSoundStartTime = HAL_GetTick();
		buzzerSoundState = BUZZER_SOUND_ARRIVAL2;
	}
	else if (buzzerSoundState == BUZZER_SOUND_ARRIVAL2
			&& elapsed >= ARRIVAL_SOUND2_TIME_MS) {
		buzzer_off();
		buzzerSoundState = BUZZER_SOUND_IDLE;
	}
}

static void ap_updateLight(void)
{
	uint32_t now = HAL_GetTick();

	if ((now - prevLightUpdateTime) >= LIGHT_UPDATE_INTERVAL_MS) {
		prevLightUpdateTime = now;
		light_update(&cabinLight);
	}
}

static void ap_updateClock(void)
{
	uint32_t now = HAL_GetTick();
	char timeLine[17] = "TIME 00:00:00   ";

	/* Keep the I2C bus quiet while the step motor is running. */
//	if (elevator_getState(&elevator) != ELEVATOR_IDLE) {
//		return;
//	}
	if ((now - prevClockUpdateTime) < CLOCK_UPDATE_INTERVAL_MS) {
		return;
	}
	prevClockUpdateTime = now;

	if (ds3231_getTime(&currentTime) != HAL_OK) {
		clockValid = false;
		Lcd_writeStringXY(0, 0, "TIME --:--:--   ");
		return;
	}
	clockValid = true;
	timeLine[5] = (char)('0' + (currentTime.hour / 10));
	timeLine[6] = (char)('0' + (currentTime.hour % 10));
	timeLine[8] = (char)('0' + (currentTime.min / 10));
	timeLine[9] = (char)('0' + (currentTime.min % 10));
	timeLine[11] = (char)('0' + (currentTime.sec / 10));
	timeLine[12] = (char)('0' + (currentTime.sec % 10));

	Lcd_writeStringXY(0, 0, timeLine);
}

static uint8_t ap_getStandbyFloor(uint8_t hour)
{
	if (hour >= MORNING_START_HOUR && hour < DAY_START_HOUR) {
		return 1;
	}
	if (hour >= DAY_START_HOUR && hour < EVENING_START_HOUR) {
		return 2;
	}
	if (hour >= EVENING_START_HOUR && hour < STANDBY_END_HOUR) {
		return 3;
	}
	return ELEVATOR_FLOOR_UNKNOWN;
}

static void ap_updateStandbyFloor(void)
{
	uint8_t standbyFloor;

	if (!clockValid || elevator_getState(&elevator) != ELEVATOR_IDLE) {
		return;
	}
	if ((HAL_GetTick() - lastElevatorActivityTime) < STANDBY_DELAY_MS) {
		return;
	}

	standbyFloor = ap_getStandbyFloor(currentTime.hour);
	if (standbyFloor == ELEVATOR_FLOOR_UNKNOWN
			|| elevator_getCurrentFloor(&elevator) == standbyFloor) {
		return;
	}

	if (elevator_requestFloor(&elevator, standbyFloor)) {
		arrivalLedFloor = ELEVATOR_FLOOR_UNKNOWN;
		lastElevatorActivityTime = HAL_GetTick();
	}
}

static void ap_updateDht11(void)
{
	uint32_t now = HAL_GetTick();
	dht11_data_t data;
	char dhtLine[17] = "T:00C  H:00%    ";

	if ((now - prevDht11UpdateTime) < DHT11_UPDATE_INTERVAL_MS) {
		return;
	}
	if (elevator_getState(&elevator) != ELEVATOR_IDLE) {
		return;
	}
	prevDht11UpdateTime = now;

	if (dht11_read(&data) != DHT11_OK) {
		dhtValid = false;
		Lcd_writeStringXY(1, 0, "T:--C  H:--%    ");
		return;
	}
	dhtValid = true;
	currentTemperature = data.t_int;
	currentHumidity = data.h_int;

	dhtLine[2] = (char)('0' + (data.t_int / 10));
	dhtLine[3] = (char)('0' + (data.t_int % 10));
	dhtLine[9] = (char)('0' + (data.h_int / 10));
	dhtLine[10] = (char)('0' + (data.h_int % 10));

	Lcd_writeStringXY(1, 0, dhtLine);
}

static void ap_updateFloorLeds(void)
{
	if (arrivalLedFloor == 1) {
		led_on(&floor1Led);
	}
	else {
		led_off(&floor1Led);
	}

	if (arrivalLedFloor == 2) {
		led_on(&floor2Led);
	}
	else {
		led_off(&floor2Led);
	}

	if (arrivalLedFloor == 3) {
		led_on(&floor3Led);
	}
	else {
		led_off(&floor3Led);
	}
}

static void ap_handlePhotoEvent(photo_inter_t *sensor, uint8_t floor)
{
	photo_inter_event_t event = photo_inter_getEvent(sensor);

	if (event == PHOTO_INTER_EVENT_DETECTED) {
		bool targetArrival = (elevator_getState(&elevator) == ELEVATOR_MOVING_UP
				|| elevator_getState(&elevator) == ELEVATOR_MOVING_DOWN)
				&& elevator_getTargetFloor(&elevator) == floor;

		elevator_onFloorDetected(&elevator, floor);
		if (targetArrival && elevator_getState(&elevator) == ELEVATOR_IDLE) {
			arrivalLedFloor = floor;
			lastElevatorActivityTime = HAL_GetTick();
			ap_startArrivalSound();
		}
	}
}

static bool ap_requestFloor(uint8_t floor)
{
	if (elevator_requestFloor(&elevator, floor)) {
		lastElevatorActivityTime = HAL_GetTick();
		ap_startButtonSound();
		if (elevator_getState(&elevator) != ELEVATOR_IDLE) {
			arrivalLedFloor = ELEVATOR_FLOOR_UNKNOWN;
		}
		return true;
	}
	return false;
}

static void ap_handleFloorButtons(void)
{
	if (button_getState(&floor1Button) == ACT_PUSH) {
		ap_requestFloor(1);
	}
	if (button_getState(&floor2Button) == ACT_PUSH) {
		ap_requestFloor(2);
	}
	if (button_getState(&floor3Button) == ACT_PUSH) {
		ap_requestFloor(3);
	}
}

static const char *ap_getStateText(void)
{
	if (elevator_getState(&elevator) == ELEVATOR_MOVING_UP) {
		return "UP";
	}
	if (elevator_getState(&elevator) == ELEVATOR_MOVING_DOWN) {
		return "DOWN";
	}
	if (elevator_getState(&elevator) == ELEVATOR_FAULT) {
		return "FAULT";
	}
	return "IDLE";
}

static void ap_uartSendText(const char *text)
{
	int length;

	if (uartTxBusy) {
		return;
	}
	length = snprintf(uartTxBuffer, UART_TX_BUFFER_SIZE, "%s", text);
	if (length <= 0 || length >= UART_TX_BUFFER_SIZE) {
		return;
	}

	uartTxBusy = true;
	if (HAL_UART_Transmit_IT(&huart2, (uint8_t *)uartTxBuffer, length) != HAL_OK) {
		uartTxBusy = false;
	}
}

static void ap_uartSendStatus(void)
{
	int length;
	int temperature = dhtValid ? currentTemperature : -1;
	int humidity = dhtValid ? currentHumidity : -1;
	int sensor1 = photo_inter_isDetected(&floor1Sensor) ? 1 : 0;
	int sensor2 = photo_inter_isDetected(&floor2Sensor) ? 1 : 0;
	int sensor3 = photo_inter_isDetected(&floor3Sensor) ? 1 : 0;

	if (uartTxBusy) {
		return;
	}

	length = snprintf(uartTxBuffer, UART_TX_BUFFER_SIZE,
			"STATUS,F=%d,T=%d,S=%s,TEMP=%d,HUM=%d,LIGHT=%u,LAMP=%d,LED=%d,SENS=%d%d%d,CLOCK=%d,H=%d,M=%d,SEC=%d\n",
			elevator_getCurrentFloor(&elevator),
			elevator_getTargetFloor(&elevator),
			ap_getStateText(), temperature, humidity,
			(unsigned int)light_getValue(&cabinLight),
			light_isLedOn(&cabinLight) ? 1 : 0,
			arrivalLedFloor, sensor1, sensor2, sensor3,
			clockValid ? 1 : 0, currentTime.hour,
			currentTime.min, currentTime.sec);
	if (length <= 0 || length >= UART_TX_BUFFER_SIZE) {
		return;
	}

	uartTxBusy = true;
	if (HAL_UART_Transmit_IT(&huart2, (uint8_t *)uartTxBuffer, length) != HAL_OK) {
		uartTxBusy = false;
	}
}

static void ap_processUartCommand(void)
{
	if (strcmp(uartCommand, "STOP") == 0) {
		elevator_emergencyStop(&elevator);
		arrivalLedFloor = ELEVATOR_FLOOR_UNKNOWN;
		ap_uartSendText("ACK,STOP\n");
	}
	else if (strcmp(uartCommand, "CALL:1") == 0) {
		ap_uartSendText(ap_requestFloor(1) ? "ACK,CALL=1\n" : "NACK,BUSY\n");
	}
	else if (strcmp(uartCommand, "CALL:2") == 0) {
		ap_uartSendText(ap_requestFloor(2) ? "ACK,CALL=2\n" : "NACK,BUSY\n");
	}
	else if (strcmp(uartCommand, "CALL:3") == 0) {
		ap_uartSendText(ap_requestFloor(3) ? "ACK,CALL=3\n" : "NACK,BUSY\n");
	}
	else if (strcmp(uartCommand, "STATUS?") == 0) {
		ap_uartSendStatus();
	}
	else if (strcmp(uartCommand, "PING") == 0) {
		ap_uartSendText("PONG\n");
	}
	else {
		ap_uartSendText("NACK,CMD\n");
	}
}

static void ap_processUart(void)
{
	uint8_t data;

	while (que_get(&uartRxQueue, &data)) {
		if (data == '\r') {
			continue;
		}
		if (data == '\n') {
			uartCommand[uartCommandIndex] = 0;
			if (uartCommandIndex > 0) {
				ap_processUartCommand();
			}
			uartCommandIndex = 0;
		}
		else if (uartCommandIndex < UART_COMMAND_SIZE - 1) {
			uartCommand[uartCommandIndex] = (char)data;
			uartCommandIndex++;
		}
		else {
			uartCommandIndex = 0;
		}
	}
}

static void ap_updateUartStatus(void)
{
	uint32_t now = HAL_GetTick();

	if ((now - prevUartStatusTime) >= UART_STATUS_INTERVAL_MS) {
		prevUartStatusTime = now;
		ap_uartSendStatus();
	}
}

void ap_init(void)
{
	uint8_t initialFloor = ELEVATOR_FLOOR_UNKNOWN;

	photo_inter_init(&floor1Sensor, GPIOC, GPIO_PIN_10, GPIO_PIN_SET);
	photo_inter_init(&floor2Sensor, GPIOC, GPIO_PIN_11, GPIO_PIN_SET);
	photo_inter_init(&floor3Sensor, GPIOC, GPIO_PIN_12, GPIO_PIN_SET);

	led_init(&floor1Led, GPIOB, GPIO_PIN_13);
	led_init(&floor2Led, GPIOB, GPIO_PIN_14);
	led_init(&floor3Led, GPIOB, GPIO_PIN_15);

	button_init(&floor1Button, GPIOC, GPIO_PIN_0);
	button_init(&floor2Button, GPIOC, GPIO_PIN_1);
	button_init(&floor3Button, GPIOC, GPIO_PIN_3);

	if (photo_inter_isDetected(&floor1Sensor)) {
		initialFloor = 1;
	}
	else if (photo_inter_isDetected(&floor2Sensor)) {
		initialFloor = 2;
	}
	else if (photo_inter_isDetected(&floor3Sensor)) {
		initialFloor = 3;
	}

	elevator_init(&elevator, &elevatorMotor, initialFloor,
			MOTOR_STEP_INTERVAL_MS);
	clockValid = false;
	dhtValid = false;
	lastElevatorActivityTime = HAL_GetTick();
	Lcd_init(&hi2c1);
	ds3231_init(&hi2c1);
	dht11_init(GPIOC, GPIO_PIN_8);
	buzzer_init(&htim1, TIM_CHANNEL_4);
	buzzerSoundState = BUZZER_SOUND_IDLE;
	que_buf_init(&uartRxQueue, uartRxStorage, 1, UART_RX_QUEUE_SIZE);
	uartCommandIndex = 0;
	uartTxBusy = false;
	prevUartStatusTime = HAL_GetTick() - UART_STATUS_INTERVAL_MS;
	HAL_UART_Receive_IT(&huart2, &uartRxByte, 1);
	light_init(&cabinLight, &hadc1, GPIOC, GPIO_PIN_4,
			LIGHT_LOW_THRESHOLD, LIGHT_HIGH_THRESHOLD,
			LIGHT_TURN_ON_WHEN_LOW);
	prevLightUpdateTime = HAL_GetTick() - LIGHT_UPDATE_INTERVAL_MS;
	prevDht11UpdateTime = HAL_GetTick();
	Lcd_writeStringXY(1, 0, "T:--C  H:--%    ");
	prevClockUpdateTime = HAL_GetTick() - CLOCK_UPDATE_INTERVAL_MS;
	ap_updateClock();

	displayedFloor = initialFloor;
	arrivalLedFloor = initialFloor;
	ap_updateFloorLeds();
	if (displayedFloor == ELEVATOR_FLOOR_UNKNOWN) {
		fnd_show_one_digit(FND_DIGIT_3, -1);
	}
	else {
		fnd_show_one_digit(FND_DIGIT_3, displayedFloor);
	}
}

void ap_main(void)
{
	uint8_t currentFloor;
	unsigned sensorCount = photo_inter_isDetected(&floor1Sensor)
			+ photo_inter_isDetected(&floor2Sensor)
			+ photo_inter_isDetected(&floor3Sensor);
	if (sensorCount > 1) {
		elevator_emergencyStop(&elevator);
		arrivalLedFloor = ELEVATOR_FLOOR_UNKNOWN;
	}

	/* A detected floor sensor has priority over a motor command. */
	ap_handlePhotoEvent(&floor1Sensor, 1);
	ap_handlePhotoEvent(&floor2Sensor, 2);
	ap_handlePhotoEvent(&floor3Sensor, 3);
	ap_processUart();
	ap_handleFloorButtons();

	elevator_task(&elevator);
	ap_updateBuzzer();

	currentFloor = elevator_getCurrentFloor(&elevator);
	ap_updateFloorLeds();
	if (currentFloor != displayedFloor) {
		displayedFloor = currentFloor;
		fnd_show_one_digit(FND_DIGIT_3,
				displayedFloor == ELEVATOR_FLOOR_UNKNOWN ? -1 : displayedFloor);
	}

	ap_updateClock();
	ap_updateStandbyFloor();
	ap_updateLight();
	ap_updateDht11();
	ap_updateUartStatus();
}

void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin)
{
	photo_inter_irqHandler(&floor1Sensor, GPIO_Pin);
	photo_inter_irqHandler(&floor2Sensor, GPIO_Pin);
	photo_inter_irqHandler(&floor3Sensor, GPIO_Pin);
}

void HAL_UART_RxCpltCallback(UART_HandleTypeDef *huart)
{
	if (huart->Instance == USART2) {
		que_put(&uartRxQueue, &uartRxByte);
		HAL_UART_Receive_IT(&huart2, &uartRxByte, 1);
	}
}

void HAL_UART_TxCpltCallback(UART_HandleTypeDef *huart)
{
	if (huart->Instance == USART2) {
		uartTxBusy = false;
	}
}

void HAL_UART_ErrorCallback(UART_HandleTypeDef *huart)
{
	if (huart->Instance == USART2) {
		HAL_UART_Receive_IT(&huart2, &uartRxByte, 1);
	}
}
