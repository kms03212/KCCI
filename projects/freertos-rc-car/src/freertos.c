/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * File Name          : freertos.c
  * Description        : Code for freertos applications
  ******************************************************************************
  * @attention
  *
  * Copyright (c) 2026 STMicroelectronics.
  * All rights reserved.
  *
  * This software is licensed under terms that can be found in the LICENSE file
  * in the root directory of this software component.
  * If no LICENSE file comes with this software, it is provided AS-IS.
  *
  ******************************************************************************
  */
/* USER CODE END Header */

/* Includes ------------------------------------------------------------------*/
#include "FreeRTOS.h"
#include "task.h"
#include "main.h"
#include "cmsis_os.h"

/* Private includes ----------------------------------------------------------*/
/* USER CODE BEGIN Includes */
#include "ap/task/button_task/button_task.h"
#include "ap/task/motor_control_task/motor_control_task.h"
#include "ap/task/distance_task/distance_task.h"
#include "ap/task/display_task/display_task.h"
#include "ap/message.h"
#include "usart.h"

/* USER CODE END Includes */

/* Private typedef -----------------------------------------------------------*/
/* USER CODE BEGIN PTD */

/* USER CODE END PTD */

/* Private define ------------------------------------------------------------*/
/* USER CODE BEGIN PD */

/* USER CODE END PD */

/* Private macro -------------------------------------------------------------*/
/* USER CODE BEGIN PM */

/* USER CODE END PM */

/* Private variables ---------------------------------------------------------*/
/* USER CODE BEGIN Variables */

/* USER CODE END Variables */
osThreadId defaultTaskHandle;
osThreadId Motor_TaskHandle;
osThreadId Button_TaskHandle;
osThreadId CommTaskHandle;
osThreadId DistanceTaskHandle;
osThreadId DisplayTaskHandle;
osMessageQId btnQueHandle;
osMessageQId commQueueHandle;
osMessageQId distanceQueueHandle;
osMutexId lcdMutexHandle;

/* Private function prototypes -----------------------------------------------*/
/* USER CODE BEGIN FunctionPrototypes */

/* USER CODE END FunctionPrototypes */

void StartDefaultTask(void const * argument);
void StartMotorTask(void const * argument);
void StartButtonTask(void const * argument);
void StartCommTask(void const * argument);
void StartDistanceTask(void const * argument);
void StartDisplayTask(void const * argument);

void MX_FREERTOS_Init(void); /* (MISRA C 2004 rule 8.1) */

/* GetIdleTaskMemory prototype (linked to static allocation support) */
void vApplicationGetIdleTaskMemory( StaticTask_t **ppxIdleTaskTCBBuffer, StackType_t **ppxIdleTaskStackBuffer, uint32_t *pulIdleTaskStackSize );

/* USER CODE BEGIN GET_IDLE_TASK_MEMORY */
static StaticTask_t xIdleTaskTCBBuffer;
static StackType_t xIdleStack[configMINIMAL_STACK_SIZE];

void vApplicationGetIdleTaskMemory( StaticTask_t **ppxIdleTaskTCBBuffer, StackType_t **ppxIdleTaskStackBuffer, uint32_t *pulIdleTaskStackSize )
{
  *ppxIdleTaskTCBBuffer = &xIdleTaskTCBBuffer;
  *ppxIdleTaskStackBuffer = &xIdleStack[0];
  *pulIdleTaskStackSize = configMINIMAL_STACK_SIZE;
  /* place for user code */
}
/* USER CODE END GET_IDLE_TASK_MEMORY */

/**
  * @brief  FreeRTOS initialization
  * @param  None
  * @retval None
  */
void MX_FREERTOS_Init(void) {
  /* USER CODE BEGIN Init */

  /* USER CODE END Init */
  /* Create the mutex(es) */
  /* definition and creation of lcdMutex */
  osMutexDef(lcdMutex);
  lcdMutexHandle = osMutexCreate(osMutex(lcdMutex));

  /* USER CODE BEGIN RTOS_MUTEX */
  /* add mutexes, ... */
  /* USER CODE END RTOS_MUTEX */

  /* USER CODE BEGIN RTOS_SEMAPHORES */
  /* add semaphores, ... */
  /* USER CODE END RTOS_SEMAPHORES */

  /* USER CODE BEGIN RTOS_TIMERS */
  /* start timers, add new ones, ... */
  /* USER CODE END RTOS_TIMERS */

  /* Create the queue(s) */
  /* definition and creation of btnQue */
  osMessageQDef(btnQue, 16, uint32_t);
  btnQueHandle = osMessageCreate(osMessageQ(btnQue), NULL);

  /* definition and creation of commQueue */
  osMessageQDef(commQueue, 16, uint32_t);
  commQueueHandle = osMessageCreate(osMessageQ(commQueue), NULL);

  /* definition and creation of distanceQueue */
  osMessageQDef(distanceQueue, 8, uint32_t);
  distanceQueueHandle = osMessageCreate(osMessageQ(distanceQueue), NULL);

  /* USER CODE BEGIN RTOS_QUEUES */
  /* add queues, ... */
  /* USER CODE END RTOS_QUEUES */

  /* Create the thread(s) */
  /* definition and creation of defaultTask */
  osThreadDef(defaultTask, StartDefaultTask, osPriorityNormal, 0, 128);
  defaultTaskHandle = osThreadCreate(osThread(defaultTask), NULL);

  /* definition and creation of Motor_Task */
  osThreadDef(Motor_Task, StartMotorTask, osPriorityNormal, 0, 128);
  Motor_TaskHandle = osThreadCreate(osThread(Motor_Task), NULL);

  /* definition and creation of Button_Task */
  osThreadDef(Button_Task, StartButtonTask, osPriorityNormal, 0, 128);
  Button_TaskHandle = osThreadCreate(osThread(Button_Task), NULL);

  /* definition and creation of CommTask */
  osThreadDef(CommTask, StartCommTask, osPriorityNormal, 0, 128);
  CommTaskHandle = osThreadCreate(osThread(CommTask), NULL);

  /* definition and creation of DistanceTask */
  osThreadDef(DistanceTask, StartDistanceTask, osPriorityNormal, 0, 256);
  DistanceTaskHandle = osThreadCreate(osThread(DistanceTask), NULL);

  /* definition and creation of DisplayTask */
  osThreadDef(DisplayTask, StartDisplayTask, osPriorityNormal, 0, 256);
  DisplayTaskHandle = osThreadCreate(osThread(DisplayTask), NULL);

  /* USER CODE BEGIN RTOS_THREADS */
  /* add threads, ... */
  /* USER CODE END RTOS_THREADS */

}

/* USER CODE BEGIN Header_StartDefaultTask */
/**
  * @brief  Function implementing the defaultTask thread.
  * @param  argument: Not used
  * @retval None
  */
/* USER CODE END Header_StartDefaultTask */
void StartDefaultTask(void const * argument)
{
  /* USER CODE BEGIN StartDefaultTask */
  /* Infinite loop */
  for(;;)
  {
    osDelay(1);
  }
  /* USER CODE END StartDefaultTask */
}

/* USER CODE BEGIN Header_StartMotorTask */
/**
* @brief Function implementing the Motor_Task thread.
* @param argument: Not used
* @retval None
*/
/* USER CODE END Header_StartMotorTask */
void StartMotorTask(void const * argument)
{
  /* USER CODE BEGIN StartMotorTask */
  MotorTask_Init();
  /* Infinite loop */
  for(;;)
  {
    MotorTask_Run();
    osDelay(10);
  }
  /* USER CODE END StartMotorTask */
}

/* USER CODE BEGIN Header_StartButtonTask */
/**
* @brief Function implementing the Button_Task thread.
* @param argument: Not used
* @retval None
*/
/* USER CODE END Header_StartButtonTask */
void StartButtonTask(void const * argument)
{
  /* USER CODE BEGIN StartButtonTask */
  ButtonTask_Init();
  /* Infinite loop */
  for(;;)
  {
    ButtonTask_Run();
    osDelay(10);
  }
  /* USER CODE END StartButtonTask */
}

/* USER CODE BEGIN Header_StartCommTask */
/**
* @brief Function implementing the CommTask thread.
* @param argument: Not used
* @retval None
*/
/* USER CODE END Header_StartCommTask */
void StartCommTask(void const * argument)
{
  /* USER CODE BEGIN StartCommTask */
  uint8_t rx_data;
  uint8_t command_valid;
  motor_command_t command;

  /* Infinite loop */
  for(;;)
  {
    command_valid = 0;

    if (HAL_UART_Receive(&huart2, &rx_data, 1, 10) == HAL_OK) {
      if ((rx_data == 'F') || (rx_data == 'f')) {
        command = MOTOR_CMD_FORWARD;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'B') || (rx_data == 'b')) {
        command = MOTOR_CMD_BACKWARD;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'L') || (rx_data == 'l')) {
        command = MOTOR_CMD_LEFT;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'R') || (rx_data == 'r')) {
        command = MOTOR_CMD_RIGHT;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'Q') || (rx_data == 'q')) {
        command = MOTOR_CMD_TURN_LEFT;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'E') || (rx_data == 'e')) {
        command = MOTOR_CMD_TURN_RIGHT;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'S') || (rx_data == 's')) {
        command = MOTOR_CMD_STOP;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }
      else if ((rx_data == 'A') || (rx_data == 'a')) {
        command = MOTOR_CMD_AUTO;
        osMessagePut(commQueueHandle, command, 0);
        command_valid = 1;
      }

      if (command_valid == 1) {
        HAL_UART_Transmit(&huart2, &rx_data, 1, 10);
      }
    }
    osDelay(10);
  }
  /* USER CODE END StartCommTask */
}

/* USER CODE BEGIN Header_StartDistanceTask */
/**
* @brief Function implementing the DistanceTask thread.
* @param argument: Not used
* @retval None
*/
/* USER CODE END Header_StartDistanceTask */
void StartDistanceTask(void const * argument)
{
  /* USER CODE BEGIN StartDistanceTask */
  DistanceTask_Init();
  /* Infinite loop */
  for(;;)
  {
    DistanceTask_Run();
    osDelay(1);
  }
  /* USER CODE END StartDistanceTask */
}

/* USER CODE BEGIN Header_StartDisplayTask */
/**
* @brief Function implementing the DisplayTask thread.
* @param argument: Not used
* @retval None
*/
/* USER CODE END Header_StartDisplayTask */
void StartDisplayTask(void const * argument)
{
  /* USER CODE BEGIN StartDisplayTask */
  DisplayTask_Init();
  /* Infinite loop */
  for(;;)
  {
    DisplayTask_Run();
    osDelay(200);
  }
  /* USER CODE END StartDisplayTask */
}

/* Private application code --------------------------------------------------*/
/* USER CODE BEGIN Application */

/* USER CODE END Application */

