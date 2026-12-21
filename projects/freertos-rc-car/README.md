# FreeRTOS RC Car

[Notion 상세 페이지](https://www.notion.so/43702e1d1b2b81b18df7c6cf5dd16341)

## 프로젝트 개요

STM32와 FreeRTOS로 센서 측정, 모터 제어, 사용자 입력과 표시 기능을 나눈 RC Car 2인 팀 프로젝트입니다(김민선 · 장병옥).

- **담당**: HC-SR04 3채널 거리값을 이용한 자동 주행 판단(전방 우선 판단, 좌우 비교 회피, 3회 측정 후 명령 전환)과 PWM 모터 제어

[GitHub](https://github.com/kms03212/KCCI/tree/main/projects/freertos-rc-car)

## 시연

[이미지와 상세 자료](https://www.notion.so/43702e1d1b2b81b18df7c6cf5dd16341)

약 24초의 시연 영상에서 판자로 만든 경로를 따라 왼쪽 통로, 뒤쪽 통로, 오른쪽 통로로 주행하는 장면을 확인했습니다.

## 하드웨어 구성

![HW 구조도](images/hw_structure.jpg)

- STM32F411RE(Nucleo), HC-SR04 ×3(전방·좌·우, Echo는 EXTI 인터럽트 + TIM2 1µs), L298N + DC 모터 ×4(좌·우 2채널)
- TIM3 PWM 1kHz (주행 80% / 회전 60%), I2C LCD 16×2, LED ×3, 버튼, HM-10 Bluetooth

## Task와 데이터 전달

![SW 구조](images/sw_structure.jpg)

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

- **수동 모드**: Bluetooth UART로 전진·후진·회전·정지. 1초간 명령이 없거나 전진 중 전방 12cm 이내면 정지
- **자동 모드 (담당)**: 전방 → 좌 → 우 순서로 측정(센서 사이 15ms), 4회 연속 측정 실패 시 안전 정지

![장애물 회피 판단](images/obstacle_rules.jpg)

| 조건 | 동작 |
| --- | --- |
| 전방 ≤ 10cm | 80ms 후진 → 더 넓은 쪽으로 회전 |
| 전방 ≤ 17cm | 좌우를 3번 측정 → 3회 합계가 12cm 이상 큰 쪽으로 회전 |
| 17cm < 전방 ≤ 32cm | 감속 전진하며 코너 접근 (전방 55cm부터 감속) |
| 측면 ≤ 14cm | 가까운 벽의 반대쪽으로 짧게 보정 |
| 그 외 | 직진 |

회전은 250~550ms 유지한 뒤 120ms 전진하고 다시 판단합니다.

## 개발 과정과 트러블슈팅

![개발 과정](images/dev_process.jpg)

- **현상**: 거리 조건을 세분화했지만 같은 코너에서도 초음파 값이 달라 조건끼리 충돌했고, 차가 멈추거나 같은 회전을 반복함
- **해결**: 조건을 더 늘리지 않고 코너별 측정값을 확인한 뒤, 좌우 3회 측정과 같은 회전 명령을 한 번 더 유지하는 연속 판단만 남김
- **결과**: 시연 코스의 왼쪽·뒤쪽·오른쪽 통로를 따라 자동 주행

## 결과와 한계

코너에서 초음파 측정값이 흔들리고 바닥·배터리 상태에 따라 주행 결과가 달라질 수 있습니다.

## 소스

- [Task·Queue·Mutex 생성](src/freertos.c)
- [주행 제어](src/tasks/motor_control_task/motor_control_task.c)
- [거리 측정](src/tasks/distance_task/distance_task.c)
- [메시지 정의](src/message.h)
- [CubeMX 설정](config/20261112_RTOS_RC_Car.ioc)

