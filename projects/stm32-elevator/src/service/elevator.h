/*
 * elevator.h
 *
 *  Created on: 2026. 11. 6.
 *      Author: kccistc
 */

#ifndef SRC_AP_MAIN_SERVICE_ELEVATOR_ELEVATOR_H_
#define SRC_AP_MAIN_SERVICE_ELEVATOR_ELEVATOR_H_

#include "../../../driver/StepMotor/StepMotor.h"
#include <stdbool.h>

#define ELEVATOR_FLOOR_UNKNOWN 0
#define ELEVATOR_MIN_FLOOR     1
#define ELEVATOR_MAX_FLOOR     3
#define ELEVATOR_MOVE_TIMEOUT_MS 15000

typedef enum {
	ELEVATOR_IDLE,
	ELEVATOR_MOVING_UP,
	ELEVATOR_MOVING_DOWN,
	ELEVATOR_FAULT,
} elevator_state_t;

typedef struct {
	stepMotor_t *motor;
	elevator_state_t state;
	uint8_t currentFloor;
	uint8_t targetFloor;
	uint32_t prevStepTime;
	uint32_t moveStartTime;
	uint32_t stepIntervalMs;
} elevator_t;

void elevator_init(elevator_t *elevator, stepMotor_t *motor,
		uint8_t initialFloor, uint32_t stepIntervalMs);
bool elevator_requestFloor(elevator_t *elevator, uint8_t floor);
void elevator_onFloorDetected(elevator_t *elevator, uint8_t floor);
void elevator_stop(elevator_t *elevator);
void elevator_emergencyStop(elevator_t *elevator);
void elevator_task(elevator_t *elevator);

uint8_t elevator_getCurrentFloor(const elevator_t *elevator);
uint8_t elevator_getTargetFloor(const elevator_t *elevator);
elevator_state_t elevator_getState(const elevator_t *elevator);

#endif /* SRC_AP_MAIN_SERVICE_ELEVATOR_ELEVATOR_H_ */

