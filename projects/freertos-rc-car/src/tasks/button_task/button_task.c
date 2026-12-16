#include "button_task.h"
#include "cmsis_os.h"
#include "../../../driver/button/button.h"
#include "../../message.h"

static button_t RunStopButton;

void ButtonTask_Init(void)
{
  button_init(&RunStopButton, GPIOC, GPIO_PIN_0);
}

void ButtonTask_Run(void)
{
  if (button_getState(&RunStopButton) == ACT_RELEASE) {
    osMessagePut(btnQueHandle, BTN_RUN_STOP, 10);
  }
}

