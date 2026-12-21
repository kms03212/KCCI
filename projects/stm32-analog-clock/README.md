# STM32 Analog Clock & Stopwatch

[Notion 상세 페이지](https://www.notion.so/43802e1d1b2b8198895edca280c92876)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.10.19 – 10.26 (10.26 제출) | 4인 1조 팀과제 (발표자료는 각자 작성) | C, STM32F411RE, STM32 HAL, DS3231(I2C), 16×2 I2C LCD, FND, 28BYJ-48 ×3 |

DS3231 RTC 시각과 스톱워치를 LCD · FND, 그리고 스텝모터 3개(시 · 분 · 초 바늘)로 표시하는 아날로그 시계입니다.

![S/W 구조](images/sw_structure.jpg)

- 타이머 3개로 주기 분리: TIM3 1ms FND 순환 표시, TIM4 10ms 시계 · 스톱워치, TIM9 1ms 바늘 스텝
- 바늘 목표 위치(12시간 기준): 시 `((hour % 12) × 3600 + min × 60 + sec) × 4096 / 43,200`, 분 `(min × 60 + sec) × 4096 / 3,600`, 초 `sec × 4096 / 60`
- 1ms마다 현재 위치와 목표 위치를 비교해 다르면 한 방향으로 한 스텝 이동(`pos = (pos + 1) % 4096`), 도착하면 바로 코일 해제

![바늘 위치 계산](images/needle_position.jpg)
![스텝모터 구동](images/stepmotor_drive.jpg)
