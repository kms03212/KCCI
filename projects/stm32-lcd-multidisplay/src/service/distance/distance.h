#ifndef SRC_AP_SERVICE_DISTANCE_DISTANCE_H_
#define SRC_AP_SERVICE_DISTANCE_DISTANCE_H_

#include "../../../driver/HCSR04/HCSR04.h"

typedef enum {
	DISTANCE_OK,
	DISTANCE_NOT_READY,
	DISTANCE_IN_PROGRESS,
	DISTANCE_ERROR
} distance_status_t;

void dist_init(void);
void dist_task(void);
uint8_t dist_request(void);
distance_status_t distance_get(uint16_t *distance_cm);
void dist_ISR(void);

#endif /* SRC_AP_SERVICE_DISTANCE_DISTANCE_H_ */
