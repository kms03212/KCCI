# STM32 LCD Multi-Display

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.10.27 – 11.01 | 개인 과제 (HW4) | C, STM32F411RE, STM32 HAL, I2C LCD, DHT11, HC-SR04, DS3231, PWM |

달력 · 온습도 · 초음파 줄자 · 스톱워치 · 시계를 모드별로 I2C LCD 한 화면에 표시하는 STM32 과제입니다.

## 단계별 진행

| 날짜 | 내용 |
| --- | --- |
| 10.27 | DHT11 온도 · 습도 LCD 출력 |
| 10.28 | HC-SR04 거리 측정값 LCD 출력 |
| 10.29 | PWM 출력 제어 |
| 10.30 | 달력 · 온습도 · 초음파 줄자 · 스톱워치 · 시계 LCD 통합 |
| 11.01 | 모드 전환 시연 영상 제출 |

## 코드

| 경로 | 내용 |
| --- | --- |
| [`src/app`](src/app) | `main.c`, `ap_main.c` (메인 루프) |
| [`src/service`](src/service) | 모드별 기능: Display, TimeClock, StopWatch, temp_humid, distance, sound, btnEvent |
| [`src/drivers`](src/drivers) | lcd, DHT11, HCSR04, DS3231, button, buzzer, fnd, led |
| [`src/common`](src/common) | delay, queue |
| [`config/HW4_LCD_MultiDisplay.ioc`](config/HW4_LCD_MultiDisplay.ioc) | CubeMX 핀 · 주변장치 설정 |

STM32 HAL / CMSIS 생성 파일은 제외했습니다.
