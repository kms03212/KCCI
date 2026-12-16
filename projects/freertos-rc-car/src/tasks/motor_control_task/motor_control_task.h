#ifndef SRC_AP_TASK_MOTOR_CONTROL_TASK_MOTOR_CONTROL_TASK_H_
#define SRC_AP_TASK_MOTOR_CONTROL_TASK_MOTOR_CONTROL_TASK_H_

#include <stdint.h>

void MotorTask_Init(void);
void MotorTask_Run(void);
uint8_t MotorTask_GetMode(void);

#endif /* SRC_AP_TASK_MOTOR_CONTROL_TASK_MOTOR_CONTROL_TASK_H_ */

