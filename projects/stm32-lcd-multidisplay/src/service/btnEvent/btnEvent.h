#ifndef SRC_AP_SERVICE_BTNEVENT_BTNEVENT_H_
#define SRC_AP_SERVICE_BTNEVENT_BTNEVENT_H_

typedef enum {
	EVT_NONE,
	EVT_MODE,
	EVT_RUN_STOP,
	EVT_CLEAR
} btn_evt_t;

void btnEvent_init(void);
void btnEvent_task(void);
btn_evt_t btnEvent_get(void);

#endif /* SRC_AP_SERVICE_BTNEVENT_BTNEVENT_H_ */
