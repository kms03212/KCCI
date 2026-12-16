#include "display_task.h"
#include "cmsis_os.h"
#include "i2c.h"
#include <stdio.h>
#include "../../../driver/lcd/lcd.h"
#include "../distance_task/distance_task.h"
#include "../motor_control_task/motor_control_task.h"

extern osMutexId lcdMutexHandle;

void DisplayTask_Init(void)
{
  Lcd_init(&hi2c1);
  Lcd_writeStringXY(0, 0, "RC CAR READY    ");
  Lcd_writeStringXY(1, 0, "AUTO:STOP       ");
}

void DisplayTask_Run(void)
{
  uint16_t front_cm;
  uint16_t left_cm;
  uint16_t right_cm;
  uint8_t mode;
  char line1[17];
  char line2[17];

  DistanceTask_GetValues(&front_cm, &left_cm, &right_cm);
  mode = MotorTask_GetMode();

  if (front_cm > 999) {
    front_cm = 999;
  }
  if (left_cm > 999) {
    left_cm = 999;
  }
  if (right_cm > 999) {
    right_cm = 999;
  }

  snprintf(line1, sizeof(line1), "F:%03d L:%03d     ",
           (int)front_cm, (int)left_cm);

  if (mode == 1) {
    snprintf(line2, sizeof(line2), "R:%03d AUTO      ",
             (int)right_cm);
  }
  else if (mode == 2) {
    snprintf(line2, sizeof(line2), "R:%03d MANUAL    ",
             (int)right_cm);
  }
  else {
    snprintf(line2, sizeof(line2), "R:%03d STOP      ",
             (int)right_cm);
  }

  if (osMutexWait(lcdMutexHandle, 100) == osOK) {
    Lcd_writeStringXY(0, 0, line1);
    Lcd_writeStringXY(1, 0, line2);
    osMutexRelease(lcdMutexHandle);
  }
}

