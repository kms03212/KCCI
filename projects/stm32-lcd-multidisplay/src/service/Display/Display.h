#ifndef SRC_AP_SERVICE_DISPLAY_DISPLAY_H_
#define SRC_AP_SERVICE_DISPLAY_DISPLAY_H_

#include <stdint.h>

typedef enum {
	TIME_CLOCK_MODE,
	TEMP_HUMID_MODE,
	DISTANCE_MODE,
	STOP_WATCH_MODE
} app_mode_t;

void Disp_init(void);
void Disp_task(int mode);
void Disp_setDistance(uint16_t distance, uint8_t state);
void Disp_ISR(void);

#endif /* SRC_AP_SERVICE_DISPLAY_DISPLAY_H_ */
