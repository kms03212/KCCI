#include "distance_task.h"
#include "cmsis_os.h"
#include "tim.h"
#include "../../../driver/hcsr04/hcsr04.h"
#include "../../message.h"

#define FRONT_LIMIT_CM        32
#define TURN_DECIDE_CM        17
#define BACK_LIMIT_CM         10
#define SIDE_LIMIT_CM         15
#define SIDE_DANGER_CM        14
#define TURN_SAMPLE_COUNT      3
#define TURN_TOTAL_DIFF_CM    12
#define SENSOR_ERROR_COUNT     4
#define NO_ECHO_DISTANCE_CM  400
#define SENSOR_GAP_MS         15

typedef enum {
	FRONT_REQUEST,
	FRONT_WAIT,
	LEFT_REQUEST,
	LEFT_WAIT,
	RIGHT_REQUEST,
	RIGHT_WAIT,
	DISTANCE_DECIDE
} distance_state_t;

static distance_state_t distance_state;
static uint16_t FrontDistanceCm;
static uint16_t LeftDistanceCm;
static uint16_t RightDistanceCm;
static uint32_t echo_us;
static uint8_t FrontValid;
static uint8_t LeftValid;
static uint8_t RightValid;
static uint8_t FrontErrorCount;
static uint8_t LeftErrorCount;
static uint8_t RightErrorCount;
static uint32_t FrontSequence;
static uint32_t FrontSampleTick;
static uint8_t SideAvoidWait;
static uint32_t TurnLeftTotal;
static uint32_t TurnRightTotal;
static uint8_t TurnMeasureCount;
static motor_command_t SavedTurnCommand;
static uint8_t SavedTurnCount;

static void DistanceTask_ResetTurnMeasure(void)
{
	TurnLeftTotal = 0;
	TurnRightTotal = 0;
	TurnMeasureCount = 0;
	SavedTurnCommand = MOTOR_CMD_STOP;
	SavedTurnCount = 0;
}

uint8_t DistanceTask_GetFrontSample(uint16_t *front_cm, uint32_t *sequence)
{
	*front_cm = FrontDistanceCm;
	*sequence = FrontSequence;

	if ((FrontValid == 1) && (FrontSequence != 0) &&
			((HAL_GetTick() - FrontSampleTick) <= 300)) {
		return 1;
	}
	return 0;
}

static motor_command_t DistanceTask_Decide(void)
{
	if (FrontValid == 0) {
		DistanceTask_ResetTurnMeasure();
		return MOTOR_CMD_STOP;
	}

	if (FrontDistanceCm <= BACK_LIMIT_CM) {
		SideAvoidWait = 0;
		DistanceTask_ResetTurnMeasure();
		if ((LeftValid == 1) && (RightValid == 1) &&
				(RightDistanceCm > LeftDistanceCm)) {
			return MOTOR_CMD_BACK_TURN_RIGHT;
		}
		else if (LeftValid == 1) {
			return MOTOR_CMD_BACK_TURN_LEFT;
		}
		else if (RightValid == 1) {
			return MOTOR_CMD_BACK_TURN_RIGHT;
		}
		else {
			return MOTOR_CMD_STOP;
		}
	}

	if (FrontDistanceCm <= FRONT_LIMIT_CM) {
		SideAvoidWait = 0;
		if (FrontDistanceCm > TURN_DECIDE_CM) {
			DistanceTask_ResetTurnMeasure();
			return MOTOR_CMD_FORWARD;
		}

		if (SavedTurnCount > 0) {
			SavedTurnCount--;
			return SavedTurnCommand;
		}

		if ((LeftValid == 1) && (RightValid == 1)) {
			TurnLeftTotal = TurnLeftTotal + LeftDistanceCm;
			TurnRightTotal = TurnRightTotal + RightDistanceCm;
			TurnMeasureCount++;

			if (TurnMeasureCount < TURN_SAMPLE_COUNT) {
				return MOTOR_CMD_STOP;
			}

			if ((TurnRightTotal >= TurnLeftTotal + TURN_TOTAL_DIFF_CM) &&
					(TurnRightTotal > SIDE_LIMIT_CM * TURN_SAMPLE_COUNT)) {
				SavedTurnCommand = MOTOR_CMD_TURN_RIGHT;
			}
			else if ((TurnLeftTotal >= TurnRightTotal + TURN_TOTAL_DIFF_CM) &&
					(TurnLeftTotal > SIDE_LIMIT_CM * TURN_SAMPLE_COUNT)) {
				SavedTurnCommand = MOTOR_CMD_TURN_LEFT;
			}
			else {
				DistanceTask_ResetTurnMeasure();
				return MOTOR_CMD_STOP;
			}

			TurnLeftTotal = 0;
			TurnRightTotal = 0;
			TurnMeasureCount = 0;
			SavedTurnCount = 1;
			return SavedTurnCommand;
		}

		DistanceTask_ResetTurnMeasure();
		if ((RightValid == 1) && (RightDistanceCm > SIDE_LIMIT_CM)) {
			return MOTOR_CMD_TURN_RIGHT;
		}
		if ((LeftValid == 1) && (LeftDistanceCm > SIDE_LIMIT_CM)) {
			return MOTOR_CMD_TURN_LEFT;
		}
		if (LeftValid == 1) {
			return MOTOR_CMD_BACK_TURN_LEFT;
		}
		if (RightValid == 1) {
			return MOTOR_CMD_BACK_TURN_RIGHT;
		}
		return MOTOR_CMD_STOP;
	}

	DistanceTask_ResetTurnMeasure();

	if (SideAvoidWait > 0) {
		SideAvoidWait--;
		return MOTOR_CMD_FORWARD;
	}

	if ((LeftValid == 1) && (RightValid == 1) &&
			(LeftDistanceCm <= SIDE_DANGER_CM) &&
			(RightDistanceCm <= SIDE_DANGER_CM)) {
		SideAvoidWait = 2;
		if (LeftDistanceCm > RightDistanceCm) {
			return MOTOR_CMD_LEFT;
		}
		return MOTOR_CMD_RIGHT;
	}
	if ((RightValid == 1) && (RightDistanceCm <= SIDE_DANGER_CM)) {
		SideAvoidWait = 2;
		return MOTOR_CMD_LEFT;
	}
	if ((LeftValid == 1) && (LeftDistanceCm <= SIDE_DANGER_CM)) {
		SideAvoidWait = 2;
		return MOTOR_CMD_RIGHT;
	}

	return MOTOR_CMD_FORWARD;
}

void DistanceTask_Init(void)
{
	FrontSequence = 0;
	FrontSampleTick = 0;
	SideAvoidWait = 0;
	DistanceTask_ResetTurnMeasure();
	FrontDistanceCm = NO_ECHO_DISTANCE_CM;
	LeftDistanceCm = NO_ECHO_DISTANCE_CM;
	RightDistanceCm = NO_ECHO_DISTANCE_CM;
	FrontValid = 0;
	LeftValid = 0;
	RightValid = 0;
	FrontErrorCount = 0;
	LeftErrorCount = 0;
	RightErrorCount = 0;
	distance_state = FRONT_REQUEST;
}

void DistanceTask_Run(void)
{
	hcsr04_status_t status;
	motor_command_t command;

	switch (distance_state) {
	case FRONT_REQUEST:
		HCSR04_init(GPIOB, GPIO_PIN_5, GPIOB, GPIO_PIN_4, &htim2);
		status = HCSR04_start();
		if (status == HCSR04_OK) {
			distance_state = FRONT_WAIT;
		}
		else {
			if (FrontErrorCount < SENSOR_ERROR_COUNT) {
				FrontErrorCount++;
			}
			if (FrontErrorCount >= SENSOR_ERROR_COUNT) {
				FrontDistanceCm = NO_ECHO_DISTANCE_CM;
				FrontValid = 0;
			}
			distance_state = LEFT_REQUEST;
		}
		break;

	case FRONT_WAIT:
		status = HCSR04_getResult(&echo_us);
		if (status == HCSR04_OK) {
			FrontDistanceCm = echo_us * 17 / 1000;
			FrontValid = 1;
			FrontErrorCount = 0;
			FrontSequence++;
			FrontSampleTick = HAL_GetTick();
			osDelay(SENSOR_GAP_MS);
			distance_state = LEFT_REQUEST;
		}
		else if (status != HCSR04_IN_PROGRESS) {
			if (FrontErrorCount < SENSOR_ERROR_COUNT) {
				FrontErrorCount++;
			}
			if (FrontErrorCount >= SENSOR_ERROR_COUNT) {
				FrontDistanceCm = NO_ECHO_DISTANCE_CM;
				FrontValid = 0;
			}
			osDelay(SENSOR_GAP_MS);
			distance_state = LEFT_REQUEST;
		}
		break;

	case LEFT_REQUEST:
		HCSR04_init(GPIOA, GPIO_PIN_10, GPIOB, GPIO_PIN_3, &htim2);
		status = HCSR04_start();
		if (status == HCSR04_OK) {
			distance_state = LEFT_WAIT;
		}
		else {
			if (LeftErrorCount < SENSOR_ERROR_COUNT) {
				LeftErrorCount++;
			}
			if (LeftErrorCount >= SENSOR_ERROR_COUNT) {
				LeftDistanceCm = NO_ECHO_DISTANCE_CM;
				LeftValid = 0;
			}
			distance_state = RIGHT_REQUEST;
		}
		break;

	case LEFT_WAIT:
		status = HCSR04_getResult(&echo_us);
		if (status == HCSR04_OK) {
			LeftDistanceCm = echo_us * 17 / 1000;
			LeftValid = 1;
			LeftErrorCount = 0;
			osDelay(SENSOR_GAP_MS);
			distance_state = RIGHT_REQUEST;
		}
		else if (status != HCSR04_IN_PROGRESS) {
			if (LeftErrorCount < SENSOR_ERROR_COUNT) {
				LeftErrorCount++;
			}
			if (LeftErrorCount >= SENSOR_ERROR_COUNT) {
				LeftDistanceCm = NO_ECHO_DISTANCE_CM;
				LeftValid = 0;
			}
			osDelay(SENSOR_GAP_MS);
			distance_state = RIGHT_REQUEST;
		}
		break;

	case RIGHT_REQUEST:
		HCSR04_init(GPIOB, GPIO_PIN_10, GPIOA, GPIO_PIN_8, &htim2);
		status = HCSR04_start();
		if (status == HCSR04_OK) {
			distance_state = RIGHT_WAIT;
		}
		else {
			if (RightErrorCount < SENSOR_ERROR_COUNT) {
				RightErrorCount++;
			}
			if (RightErrorCount >= SENSOR_ERROR_COUNT) {
				RightDistanceCm = NO_ECHO_DISTANCE_CM;
				RightValid = 0;
			}
			distance_state = DISTANCE_DECIDE;
		}
		break;

	case RIGHT_WAIT:
		status = HCSR04_getResult(&echo_us);
		if (status == HCSR04_OK) {
			RightDistanceCm = echo_us * 17 / 1000;
			RightValid = 1;
			RightErrorCount = 0;
			osDelay(SENSOR_GAP_MS);
			distance_state = DISTANCE_DECIDE;
		}
		else if (status != HCSR04_IN_PROGRESS) {
			if (RightErrorCount < SENSOR_ERROR_COUNT) {
				RightErrorCount++;
			}
			if (RightErrorCount >= SENSOR_ERROR_COUNT) {
				RightDistanceCm = NO_ECHO_DISTANCE_CM;
				RightValid = 0;
			}
			osDelay(SENSOR_GAP_MS);
			distance_state = DISTANCE_DECIDE;
		}
		break;

	case DISTANCE_DECIDE:
		command = DistanceTask_Decide();
		osMessagePut(distanceQueueHandle, command, 0);
		distance_state = FRONT_REQUEST;
		break;

	default:
		distance_state = FRONT_REQUEST;
		break;
	}
}

void DistanceTask_GetValues(uint16_t *front_cm,
		uint16_t *left_cm,
		uint16_t *right_cm)
{
	*front_cm = FrontDistanceCm;
	*left_cm = LeftDistanceCm;
	*right_cm = RightDistanceCm;
}

void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin)
{
	if ((distance_state == FRONT_WAIT) && (GPIO_Pin == GPIO_PIN_4)) {
		HCSR04_echoISR();
	}
	else if ((distance_state == LEFT_WAIT) && (GPIO_Pin == GPIO_PIN_3)) {
		HCSR04_echoISR();
	}
	else if ((distance_state == RIGHT_WAIT) && (GPIO_Pin == GPIO_PIN_8)) {
		HCSR04_echoISR();
	}
}

