/*
 * elevator.c
 *
 *  Created on: 2026. 11. 6.
 *      Author: kccistc
 */

#include "elevator.h"

static bool elevator_isValidFloor(uint8_t floor)
{
	return (floor >= ELEVATOR_MIN_FLOOR) && (floor <= ELEVATOR_MAX_FLOOR);
}

void elevator_init(elevator_t *elevator, stepMotor_t *motor,
		uint8_t initialFloor, uint32_t stepIntervalMs)
{
	elevator->motor = motor;
	elevator->state = ELEVATOR_IDLE;
	elevator->currentFloor = initialFloor;
	elevator->targetFloor = ELEVATOR_FLOOR_UNKNOWN;
	elevator->prevStepTime = HAL_GetTick();
	elevator->moveStartTime = HAL_GetTick();
	elevator->stepIntervalMs = (stepIntervalMs == 0) ? 1 : stepIntervalMs;

	StepMotor_release(elevator->motor);
}

bool elevator_requestFloor(elevator_t *elevator, uint8_t floor)
{
	if (!elevator_isValidFloor(floor)) {
		return false;
	}

	if (elevator->currentFloor == ELEVATOR_FLOOR_UNKNOWN) {
		return false;
	}

	if (elevator->state != ELEVATOR_IDLE) {
		return false;
	}

	if (floor == elevator->currentFloor) {
		return true;
	}

	elevator->targetFloor = floor;
	elevator->prevStepTime = HAL_GetTick();
	elevator->moveStartTime = HAL_GetTick();

	if (floor > elevator->currentFloor) {
		elevator->state = ELEVATOR_MOVING_UP;
	}
	else {
		elevator->state = ELEVATOR_MOVING_DOWN;
	}

	return true;
}

void elevator_onFloorDetected(elevator_t *elevator, uint8_t floor)
{
	if (elevator->state == ELEVATOR_FAULT) return;
	if (!elevator_isValidFloor(floor)) {
		return;
	}

	/* Stop immediately if the detected floor contradicts the command. */
	if ((elevator->state == ELEVATOR_MOVING_UP
			&& ((elevator->currentFloor != ELEVATOR_FLOOR_UNKNOWN
					&& floor < elevator->currentFloor)
					|| floor > elevator->targetFloor))
			|| (elevator->state == ELEVATOR_MOVING_DOWN
					&& ((elevator->currentFloor != ELEVATOR_FLOOR_UNKNOWN
							&& floor > elevator->currentFloor)
							|| floor < elevator->targetFloor))) {
		StepMotor_release(elevator->motor);
		elevator->currentFloor = ELEVATOR_FLOOR_UNKNOWN;
		elevator->targetFloor = ELEVATOR_FLOOR_UNKNOWN;
		elevator->state = ELEVATOR_FAULT;
		return;
	}

	elevator->currentFloor = floor;
	elevator->moveStartTime = HAL_GetTick();

	if ((elevator->state != ELEVATOR_IDLE)
			&& (floor == elevator->targetFloor)) {
		/* Keep the last phase energized to hold the carriage at arrival. */
		elevator->state = ELEVATOR_IDLE;
		elevator->targetFloor = ELEVATOR_FLOOR_UNKNOWN;
	}
}

void elevator_stop(elevator_t *elevator)
{
	elevator->state = ELEVATOR_IDLE;
	elevator->targetFloor = ELEVATOR_FLOOR_UNKNOWN;
	StepMotor_release(elevator->motor);
}

void elevator_emergencyStop(elevator_t *elevator)
{
	StepMotor_release(elevator->motor);
	elevator->currentFloor = ELEVATOR_FLOOR_UNKNOWN;
	elevator->targetFloor = ELEVATOR_FLOOR_UNKNOWN;
	elevator->state = ELEVATOR_FAULT;
}

void elevator_task(elevator_t *elevator)
{
	uint32_t now;

	if (elevator->state == ELEVATOR_IDLE || elevator->state == ELEVATOR_FAULT) {
		return;
	}

	now = HAL_GetTick();
	if ((now - elevator->moveStartTime) >= ELEVATOR_MOVE_TIMEOUT_MS) {
		elevator_emergencyStop(elevator);
		return;
	}

	/* Start gently, including after a direction reversal. */
	uint32_t interval = elevator->stepIntervalMs;
	uint32_t elapsed = now - elevator->moveStartTime;
	if (elapsed < 400) interval += 4 - elapsed / 100;
	if ((now - elevator->prevStepTime) < interval) {
		return;
	}
	elevator->prevStepTime = now;

	if (elevator->state == ELEVATOR_MOVING_UP) {
		StepMotor_setPhase(elevator->motor, STEP_MOTOR_DIR_CW);
	}
	else {
		StepMotor_setPhase(elevator->motor, STEP_MOTOR_DIR_CCW);
	}
}

uint8_t elevator_getCurrentFloor(const elevator_t *elevator)
{
	return elevator->currentFloor;
}

uint8_t elevator_getTargetFloor(const elevator_t *elevator)
{
	return elevator->targetFloor;
}

elevator_state_t elevator_getState(const elevator_t *elevator)
{
	return elevator->state;
}

