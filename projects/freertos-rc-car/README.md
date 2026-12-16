# FreeRTOS RC Car

[Notion 상세 페이지](https://www.notion.so/43702e1d1b2b81b18df7c6cf5dd16341)

## 프로젝트 개요

STM32와 FreeRTOS로 센서 측정, 모터 제어, 사용자 입력과 표시 기능을 나눈 RC Car 팀 프로젝트입니다.

[GitHub](https://github.com/kms03212/KCCI/tree/main/projects/freertos-rc-car)

## 시연

[이미지와 상세 자료](https://www.notion.so/43702e1d1b2b81b18df7c6cf5dd16341)

약 24초의 시연 영상에서 판자로 만든 경로를 따라 왼쪽 통로, 뒤쪽 통로, 오른쪽 통로로 주행하는 장면을 확인했습니다.

## Task와 데이터 전달

freertos.c는 Motor, Button, Comm, Distance, Display의 기능 Task 5개와 defaultTask를 생성합니다. 버튼·통신·거리 명령용 Queue 3개와 LCD Mutex를 사용합니다.

| 구성 | 역할 |
| --- | --- |
| Button / Comm | 버튼 및 통신 입력 |
| Distance | 초음파 거리 측정 |
| Motor | 주행 판단과 모터 제어 |
| Display | 상태 표시 |
| Queue | Task 간 명령·데이터 전달 |
| LCD Mutex | LCD 공유 자원 보호 |

## 주행 제어

발표자료 기준 수동 모드는 Bluetooth UART로 전진·후진·회전·정지를 처리하고, 명령이 1초간 없으면 정지합니다. 자동 모드는 전방·좌·우 초음파 센서를 순차 측정해 거리 조건에 따라 감속·정지·후진·회전을 선택합니다. 측정 실패가 연속될 때 안전 정지하는 조건도 설명합니다.

## 결과와 한계

영상은 경로 주행 결과를 보여줍니다. 내부 센서 거리값과 수동 모드는 영상만으로 확인할 수 없어 발표자료·코드 설명에 근거합니다. 코너에서 초음파 측정값이 흔들리고 바닥·배터리 상태에 따라 주행 결과가 달라질 수 있습니다.

## 자료와 역할

최종 발표자료, 시연 MP4, 소스·설정 파일이 보존돼 있습니다. 개인별 구현 분담은 별도 확인이 필요합니다. 보존 소스는 CubeMX 생성 코드와 HAL·RTOS 의존 파일, 원래 include 경로 복원이 필요한 발췌본입니다.

> 이 폴더는 팀 프로젝트 자료입니다. 공개된 코드 전체를 개인 단독 구현 성과로 주장하지 않으며, 원본 주석과 출처를 보존했습니다.

## 소스 탐색과 실행 준비

- [Task·Queue·Mutex 생성](src/freertos.c)
- [주행 제어](src/tasks/motor_control_task/motor_control_task.c)
- [거리 측정](src/tasks/distance_task/distance_task.c)
- [메시지 정의](src/message.h)
- [CubeMX 설정](config/20261112_RTOS_RC_Car.ioc)

펌웨어는 핵심 소스 발췌본입니다. .ioc를 STM32CubeMX/CubeIDE에서 열고 HAL, FreeRTOS/CMSIS-OS, main.h, usart.h, tim.h, i2c.h 등 생성 코드와 설정을 복원해야 합니다. freertos.c의 ap/task 및 ap/message.h, Task 내부 driver 상대 경로는 원래 프로젝트 구조를 참조하므로 현재 폴더에 맞는 경로 복원이 필요합니다. 단순 복사만으로 빌드가 완료된다고 보장하지 않습니다. 이번 정리는 코드 구조 확인이며 펌웨어 빌드·보드 재실행은 수행하지 않았습니다.

## 출처

사용자가 제공한 v4 전송본의 팀 프로젝트 소스입니다. 원본 주석과 파일 내용을 보존했습니다. 개인 구현 분담은 별도 확인이 필요합니다.
