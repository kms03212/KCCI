#include "motor_control_task.h"
#include "cmsis_os.h"
#include "tim.h"
#include "../../../driver/dc_motor/dc_motor.h"
#include "../distance_task/distance_task.h"
#include "../../message.h"

#define MOTOR_SPEED           800
#define TURN_SPEED            600
#define TURN_TIME_MS          250
#define TURN_MAX_TIME_MS      550
#define TURN_CLEAR_CM          35
#define BACK_TIME_MS           80
#define EXIT_FORWARD_MS       120
#define APPROACH_SPEED        650
#define CHANGE_STOP_MS         40
#define MANUAL_TIMEOUT_MS    1000
#define STOP_DISTANCE_CM       12

static motor_t LeftMotor;
static motor_t RightMotor;
typedef enum {
  AUTO_STOP,
  AUTO_RUN,
  MANUAL_RUN
} auto_state_t;

static auto_state_t AutoState;
static motor_command_t MotorCommand;
typedef enum {
  ACTION_NORMAL,
  ACTION_MANUAL_CHANGE_STOP,
  ACTION_BACK,
  ACTION_TURN,
  ACTION_FORWARD
} action_state_t;

static action_state_t ActionState;
static uint32_t ActionStartTick;
static motor_command_t NextTurnCommand;
static uint32_t ManualLastCommandTick;
static motor_command_t ManualNextCommand;
static uint32_t LastTurnFrontSequence;
static uint8_t TurnClearCount;
static motor_command_t TurnCandidate;
static uint8_t TurnCandidateCount;

static void MotorTask_ResetTurn(void)
{
  LastTurnFrontSequence = 0;
  TurnClearCount = 0;
  TurnCandidate = MOTOR_CMD_STOP;
  TurnCandidateCount = 0;
}

static void MotorTask_SetLeds(GPIO_PinState left,
                              GPIO_PinState speed,
                              GPIO_PinState right)
{
  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_15, left);
  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_14, speed);
  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_13, right);
}

void MotorTask_Init(void)
{
  motor_init(&RightMotor, &htim3, TIM_CHANNEL_3,
             GPIOA, GPIO_PIN_5, GPIOA, GPIO_PIN_6);
  motor_init(&LeftMotor, &htim3, TIM_CHANNEL_1,
             GPIOB, GPIO_PIN_6, GPIOA, GPIO_PIN_7);
  motor_set_speed(MOTOR_SPEED);
  motor_stop(&LeftMotor, &RightMotor);
  MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_RESET, GPIO_PIN_RESET);
  HAL_GPIO_WritePin(GPIOC, GPIO_PIN_4, GPIO_PIN_RESET);
  AutoState = AUTO_STOP;
  MotorCommand = MOTOR_CMD_STOP;
  ActionState = ACTION_NORMAL;
  ActionStartTick = 0;
  NextTurnCommand = MOTOR_CMD_STOP;
  ManualLastCommandTick = 0;
  ManualNextCommand = MOTOR_CMD_STOP;
  MotorTask_ResetTurn();
}

void MotorTask_Run(void)
{
  osEvent button_event;
  osEvent comm_event;
  osEvent distance_event;
  motor_command_t received_command;
  uint16_t front_cm;
  uint8_t front_valid;
  uint32_t front_sequence;

  button_event = osMessageGet(btnQueHandle, 0);
  if ((button_event.status == osEventMessage) &&
      ((btn_status_t)button_event.value.v == BTN_RUN_STOP)) {
    if (AutoState == AUTO_STOP) {
      AutoState = AUTO_RUN;
      MotorTask_ResetTurn();
    }
    else {
      AutoState = AUTO_STOP;
      MotorCommand = MOTOR_CMD_STOP;
      ActionState = ACTION_NORMAL;
      motor_stop(&LeftMotor, &RightMotor);
      MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_RESET, GPIO_PIN_RESET);
    }
  }

  comm_event = osMessageGet(commQueueHandle, 0);
  if (comm_event.status == osEventMessage) {
    received_command = (motor_command_t)comm_event.value.v;

    if (received_command == MOTOR_CMD_AUTO) {
      AutoState = AUTO_RUN;
      MotorTask_ResetTurn();
      MotorCommand = MOTOR_CMD_STOP;
      ActionState = ACTION_NORMAL;
    }
    else {
      AutoState = MANUAL_RUN;
      ManualLastCommandTick = HAL_GetTick();

      if (((MotorCommand == MOTOR_CMD_FORWARD) &&
           (received_command == MOTOR_CMD_BACKWARD)) ||
          ((MotorCommand == MOTOR_CMD_BACKWARD) &&
           (received_command == MOTOR_CMD_FORWARD))) {
        ManualNextCommand = received_command;
        MotorCommand = MOTOR_CMD_STOP;
        ActionState = ACTION_MANUAL_CHANGE_STOP;
        ActionStartTick = HAL_GetTick();
      }
      else {
        MotorCommand = received_command;
        ActionState = ACTION_NORMAL;
      }
    }
  }

  if (AutoState == AUTO_STOP) {
    distance_event = osMessageGet(distanceQueueHandle, 0);
    while (distance_event.status == osEventMessage) {
      distance_event = osMessageGet(distanceQueueHandle, 0);
    }

    HAL_GPIO_WritePin(GPIOC, GPIO_PIN_4, GPIO_PIN_RESET);
    motor_stop(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_RESET, GPIO_PIN_RESET);
    return;
  }

  front_valid = DistanceTask_GetFrontSample(&front_cm, &front_sequence);

  if (AutoState == MANUAL_RUN) {
    distance_event = osMessageGet(distanceQueueHandle, 0);
    while (distance_event.status == osEventMessage) {
      distance_event = osMessageGet(distanceQueueHandle, 0);
    }

    if (ActionState == ACTION_MANUAL_CHANGE_STOP) {
      if ((HAL_GetTick() - ActionStartTick) >= CHANGE_STOP_MS) {
        MotorCommand = ManualNextCommand;
        ActionState = ACTION_NORMAL;
      }
    }

    if ((MotorCommand == MOTOR_CMD_FORWARD) &&
        (front_cm <= STOP_DISTANCE_CM)) {
      MotorCommand = MOTOR_CMD_STOP;
    }

    if ((HAL_GetTick() - ManualLastCommandTick) >= MANUAL_TIMEOUT_MS) {
      MotorCommand = MOTOR_CMD_STOP;
      ActionState = ACTION_NORMAL;
    }
  }
  else if (ActionState == ACTION_BACK) {
    distance_event = osMessageGet(distanceQueueHandle, 0);

    if ((HAL_GetTick() - ActionStartTick) >= BACK_TIME_MS) {
      ActionState = ACTION_TURN;
      MotorCommand = NextTurnCommand;
      ActionStartTick = HAL_GetTick();
      LastTurnFrontSequence = front_sequence;
      TurnClearCount = 0;
    }
  }
  else if (ActionState == ACTION_TURN) {
    distance_event = osMessageGet(distanceQueueHandle, 0);
    while (distance_event.status == osEventMessage) {
      distance_event = osMessageGet(distanceQueueHandle, 0);
    }

    if (front_sequence != LastTurnFrontSequence) {
      LastTurnFrontSequence = front_sequence;

      if ((front_valid == 1) &&
          (front_cm >= TURN_CLEAR_CM) &&
          ((HAL_GetTick() - ActionStartTick) >= TURN_TIME_MS)) {
        if (TurnClearCount < 2) {
          TurnClearCount++;
        }
      }
      else {
        TurnClearCount = 0;
      }
    }

    if (TurnClearCount >= 2) {
      ActionState = ACTION_FORWARD;
      MotorCommand = MOTOR_CMD_FORWARD;
      ActionStartTick = HAL_GetTick();
      TurnCandidateCount = 0;
    }
    else if ((HAL_GetTick() - ActionStartTick) >= TURN_MAX_TIME_MS) {
      NextTurnCommand = MotorCommand;

      if ((front_valid == 1) && (front_cm <= STOP_DISTANCE_CM)) {
        ActionState = ACTION_BACK;
        MotorCommand = MOTOR_CMD_BACKWARD;
      }
      else {
        ActionState = ACTION_FORWARD;
        MotorCommand = MOTOR_CMD_FORWARD;
      }
      ActionStartTick = HAL_GetTick();
    }
  }
  else if (ActionState == ACTION_FORWARD) {
    distance_event = osMessageGet(distanceQueueHandle, 0);
    while (distance_event.status == osEventMessage) {
      distance_event = osMessageGet(distanceQueueHandle, 0);
    }

    if ((front_valid == 1) && (front_cm <= STOP_DISTANCE_CM)) {
      ActionState = ACTION_BACK;
      MotorCommand = MOTOR_CMD_BACKWARD;
      ActionStartTick = HAL_GetTick();
    }
    else if ((HAL_GetTick() - ActionStartTick) >= EXIT_FORWARD_MS) {
      ActionState = ACTION_NORMAL;
      MotorCommand = MOTOR_CMD_FORWARD;
      TurnCandidateCount = 0;
    }
  }
  else {
    distance_event = osMessageGet(distanceQueueHandle, 0);
    if (distance_event.status == osEventMessage) {
      MotorCommand = (motor_command_t)distance_event.value.v;

      distance_event = osMessageGet(distanceQueueHandle, 0);
      while (distance_event.status == osEventMessage) {
        MotorCommand = (motor_command_t)distance_event.value.v;
        distance_event = osMessageGet(distanceQueueHandle, 0);
      }

      if ((MotorCommand == MOTOR_CMD_TURN_LEFT) ||
          (MotorCommand == MOTOR_CMD_TURN_RIGHT)) {
        motor_command_t proposed_turn = MotorCommand;

        if (TurnCandidate != proposed_turn) {
          TurnCandidate = proposed_turn;
          TurnCandidateCount = 0;
        }
        if (TurnCandidateCount < 2) {
          TurnCandidateCount++;
        }

        if ((TurnCandidateCount >= 2) || (front_cm <= 15)) {
          ActionState = ACTION_TURN;
          ActionStartTick = HAL_GetTick();
          LastTurnFrontSequence = front_sequence;
          TurnClearCount = 0;
          NextTurnCommand = proposed_turn;
        }
        else {
          MotorCommand = MOTOR_CMD_FORWARD;
        }
      }
      else if ((MotorCommand == MOTOR_CMD_BACK_TURN_LEFT) ||
               (MotorCommand == MOTOR_CMD_BACK_TURN_RIGHT)) {
        if (MotorCommand == MOTOR_CMD_BACK_TURN_LEFT) {
          NextTurnCommand = MOTOR_CMD_TURN_LEFT;
        }
        else {
          NextTurnCommand = MOTOR_CMD_TURN_RIGHT;
        }

        ActionState = ACTION_BACK;
        MotorCommand = MOTOR_CMD_BACKWARD;
        ActionStartTick = HAL_GetTick();
      }
      else {
        TurnCandidateCount = 0;
      }
    }
  }

  if ((AutoState == AUTO_RUN) && (front_valid == 0)) {
    ActionState = ACTION_NORMAL;
    MotorCommand = MOTOR_CMD_STOP;
    MotorTask_ResetTurn();
  }

  HAL_GPIO_WritePin(GPIOC, GPIO_PIN_4, GPIO_PIN_SET);

  if ((AutoState == AUTO_RUN) &&
      (front_valid == 1) &&
      (front_cm < 55)) {
    int16_t speed = APPROACH_SPEED;

    if (front_cm > 32) {
      speed = speed + (front_cm - 32) *
              (MOTOR_SPEED - APPROACH_SPEED) / 23;
    }
    motor_set_speed(speed);
  }
  else {
    motor_set_speed(MOTOR_SPEED);
  }

  switch (MotorCommand) {
  case MOTOR_CMD_FORWARD:
    motor_forward(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_SET, GPIO_PIN_RESET);
    break;
  case MOTOR_CMD_BACKWARD:
    motor_backward(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_SET, GPIO_PIN_RESET);
    break;
  case MOTOR_CMD_LEFT:
    motor_left(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_SET, GPIO_PIN_RESET, GPIO_PIN_RESET);
    break;
  case MOTOR_CMD_RIGHT:
    motor_right(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_RESET, GPIO_PIN_SET);
    break;
  case MOTOR_CMD_TURN_LEFT:
    motor_set_speed(TURN_SPEED);
    motor_turn_left(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_SET, GPIO_PIN_RESET, GPIO_PIN_RESET);
    break;
  case MOTOR_CMD_TURN_RIGHT:
    motor_set_speed(TURN_SPEED);
    motor_turn_right(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_RESET, GPIO_PIN_SET);
    break;
  case MOTOR_CMD_STOP:
  default:
    motor_stop(&LeftMotor, &RightMotor);
    MotorTask_SetLeds(GPIO_PIN_RESET, GPIO_PIN_RESET, GPIO_PIN_RESET);
    break;
  }
}

uint8_t MotorTask_GetMode(void)
{
  if (AutoState == AUTO_RUN) {
    return 1;
  }
  if (AutoState == MANUAL_RUN) {
    return 2;
  }
  return 0;
}

