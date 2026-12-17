# STM32 Elevator

[Notion 상세 페이지](https://www.notion.so/43702e1d1b2b81e09844f66474655601)

## 프로젝트 개요

STM32F411RE에서 1~3층 호출, 층 감지, 스텝모터, 표시 장치와 UART GUI를 통합한 2인 팀 프로젝트입니다. 팀원은 김민선·장병옥이며 발표자료 날짜는 2026년 11월 9일입니다.

[GitHub](https://github.com/kms03212/KCCI/tree/main/projects/stm32-elevator)

## 시연

[이미지와 상세 자료](https://www.notion.so/43702e1d1b2b81e09844f66474655601)

약 55초의 시연 영상 1에서 2층에서 3층으로 상승, 3층에서 1층으로 하강, 이어 1층에서 2층으로 상승하는 장면을 확인했습니다. GUI의 목표 층·운행 상태와 실제 모형의 움직임, FND·LCD 표시가 함께 바뀝니다.

## 구현 구성

포토 인터럽터로 층을 감지하고 스텝모터를 제어합니다. LCD·FND·LED·부저, 조도 연동 조명, RTC에 따른 기본 대기 층 기능을 통합했습니다. PC GUI는 UART로 호출·정지·상태 확인에 연결됩니다.

## 상태 제어와 오류 처리

| 상태 / 조건 | 처리 |
| --- | --- |
| IDLE | 층 호출 대기 |
| MOVING_UP / MOVING_DOWN | 목표 층까지 이동 |
| 목표 층 감지 | 모터 정지 |
| 15초 이동 Timeout | FAULT 처리 |
| 진행 방향과 다른 층 감지 | 오류 처리 |

발표자료는 센서 중복 감지와 원격 STOP도 FAULT 조건으로 설명합니다.

### Troubleshooting: 층 감지 오동작

포토 인터럽터가 실제 위치와 맞지 않는 층을 감지하는 문제가 있었습니다. 층이 감지될 때마다 진행 방향과 목표 층을 기준으로 검사해(상승 중 현재 층보다 낮거나 목표 층보다 높은 층, 하강 중 그 반대), 맞지 않으면 즉시 모터를 해제하고 FAULT로 전환하도록 했습니다 (`elevator_onFloorDetected`). 메인 루프는 HAL_GetTick()으로 작업별 주기를 나눕니다.

## 한계

이동 중 새 호출은 무시됩니다. FAULT 복구는 보드 리셋이 필요하고 층 사이에서 전원을 켠 경우 자동 호밍을 지원하지 않습니다.

## 자료와 역할

두 사람이 모듈을 나누지 않고 전 기능을 함께 설계·디버깅했습니다. 발표 PPT, 소스·설정 파일, GUI, 시연 영상 4개가 보존돼 있습니다. 보존 소스는 일부 의존 파일과 원래 include 경로 복원이 필요한 발췌본입니다.

> 이 폴더는 팀 프로젝트 자료입니다. 공개된 코드 전체를 개인 단독 구현 성과로 주장하지 않으며, 원본 주석과 출처를 보존했습니다.

## 소스 탐색과 실행 준비

- [서비스 제어 코드](src/service/elevator.c)
- [센서·모터·표시 드라이버](src/drivers)
- [CubeMX 설정](config/20261105_Elevator.ioc)
- [PC GUI](gui/elevator_gui.py)

펌웨어는 핵심 소스 발췌본입니다. main.c, HAL 생성 코드와 common/delay/delay.h 등의 의존 파일, 원래 driver 폴더 상대 경로가 필요합니다. .ioc로 프로젝트를 생성한 뒤 원래 폴더 배치와 호출부를 복원해야 합니다. 현재 이 저장소 상태에서 빌드·보드 실행을 검증하지 않았습니다.

GUI 실행 준비 명령은 아래와 같습니다. Python의 tkinter와 pyserial이 필요합니다. 보드가 준비되면 포트를 선택하고 UART 설정을 확인합니다.

```powershell
cd projects/stm32-elevator
python -m pip install -r gui/requirements.txt
python gui/elevator_gui.py
```

## 출처

사용자가 제공한 v4 전송본의 프로젝트 소스입니다. 원본 주석을 보존했습니다. 팀 프로젝트 자료이며 파일 전체를 개인 단독 구현 성과로 주장하지 않습니다.
