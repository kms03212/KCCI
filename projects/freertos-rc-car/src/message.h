#ifndef SRC_AP_MESSAGE_H_
#define SRC_AP_MESSAGE_H_

#include "cmsis_os.h"

typedef enum {
  BTN_RUN_STOP = 1
} btn_status_t;

typedef enum {
  MOTOR_CMD_STOP = 0,
  MOTOR_CMD_FORWARD,
  MOTOR_CMD_BACKWARD,
  MOTOR_CMD_LEFT,
  MOTOR_CMD_RIGHT,
  MOTOR_CMD_TURN_LEFT,
  MOTOR_CMD_TURN_RIGHT,
  MOTOR_CMD_BACK_TURN_LEFT,
  MOTOR_CMD_BACK_TURN_RIGHT,
  MOTOR_CMD_AUTO
} motor_command_t;

extern osMessageQId btnQueHandle;
extern osMessageQId commQueueHandle;
extern osMessageQId distanceQueueHandle;

#endif /* SRC_AP_MESSAGE_H_ */

