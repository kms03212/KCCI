# STM32 Analog Clock & Stopwatch

[Notion 상세 페이지](https://www.notion.so/43802e1d1b2b8198895edca280c92876)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.10.19 – 10.26 (10.26 제출) | 4인 1조 팀과제 (발표자료는 각자 작성) | C, STM32F411RE, STM32 HAL, DS3231(I2C), 16×2 I2C LCD, FND, 28BYJ-48 ×3 |

DS3231 RTC 시각과 스톱워치를 LCD · FND, 그리고 스텝모터 3개(시 · 분 · 초 바늘)로 표시하는 아날로그 시계입니다.

![S/W 구조](images/sw_structure.jpg)

- 타이머 3개로 주기 분리: TIM3 1ms FND 순환 표시, TIM4 10ms 시계 · 스톱워치, TIM9 1ms(2회 누적 → 2ms) 바늘 스텝
- 바늘 목표 위치: 시 `total_ms × 4096 / 86,400,000`, 분 `(total_ms % 3,600,000) × 4096 / 3,600,000`, 초 `(total_ms % 60,000) × 4096 / 60,000`
- 원형 거리 `diff = (target + 4096 − cur) % 4096`로 2048 이하면 정방향, 넘으면 역방향 → 가까운 방향으로 이동, 도착 100ms 후 코일 해제

![바늘 위치 계산](images/needle_position.jpg)
![스텝모터 구동](images/stepmotor_drive.jpg)
