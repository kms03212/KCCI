#ifndef SRC_AP_TASK_DISTANCE_TASK_DISTANCE_TASK_H_
#define SRC_AP_TASK_DISTANCE_TASK_DISTANCE_TASK_H_

#include <stdint.h>

void DistanceTask_Init(void);
void DistanceTask_Run(void);
void DistanceTask_GetValues(uint16_t *front_cm,
		uint16_t *left_cm,
		uint16_t *right_cm);
uint8_t DistanceTask_GetFrontSample(uint16_t *front_cm, uint32_t *sequence);

#endif /* SRC_AP_TASK_DISTANCE_TASK_DISTANCE_TASK_H_ */

