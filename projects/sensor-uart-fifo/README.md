# Sensor · Stopwatch · UART FIFO 통합 시스템

[Notion 상세 페이지](https://www.notion.so/3f902e1d1b2b81f39cd3da145ebd3c01)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.08 (08.18 제출) | 2인 팀 (김민선 · 이성진) | Verilog, Vivado, Basys3, UART, DHT11, HC-SR04 |

## 한눈에 보기

- **요약**: 시계 · 스톱워치 · 온습도 · 거리 측정을 버튼과 PC(UART)로 제어하는 FPGA 시스템
- **담당**: 모듈을 나누지 않고 전 모듈(UART · FIFO, 명령 처리, 센서, 시계 · 스톱워치 · FND)을 팀원과 함께 설계 · 디버깅
- **Troubleshooting**: ASCII Sender Setup 위반(WNS -0.004ns) → 연산 구조 단순화로 WNS +2.113ns / HC-SR04 거리값이 튀는 문제 → 비동기 Echo 입력을 FSM이 바로 사용해 타이밍 slack이 음수 → Echo에 2단 동기화기(sync1 → sync2) 추가 후 안정화
- **진행 단계**: Stopwatch/Watch → UART TX → FIFO → UART + Stopwatch → Sensor 통합

## 구성

![전체 시스템 개념도](images/system_concept.jpg)

```
PC 터미널
  ↓ UART RX (9600bps, 16× 오버샘플링)
FIFO → ASCII Decoder ── 명령 신호 ──> Watch · Stopwatch · DHT11 · SR04
                                         ↓ 측정값
PC 터미널 <── UART TX <── ASCII Sender
```

| 모듈 | 파일 | 역할 |
| --- | --- | --- |
| Top | [top.v](src/top.v) | 전체 연결 |
| UART | [uart.v](src/uart.v), [uart_fifo.v](src/uart_fifo.v) | RX/TX FSM, baud tick, RX FIFO |
| FIFO | [fifo.v](src/fifo.v) | 수신 데이터 버퍼 |
| ASCII Decoder | [ASCII_decoder.v](src/ASCII_decoder.v) | 한 글자 명령과 `/get ` 문자열 명령 해석 |
| ASCII Sender | [ASCII_sender.v](src/ASCII_sender.v) | 측정값을 ASCII로 변환해 전송 |
| DHT11 | [dht11_controller.v](src/dht11_controller.v) | 1µs tick 기반 40비트 수신 FSM |
| HC-SR04 | [sr04_controller.v](src/sr04_controller.v) | Trigger 후 Echo 펄스 폭으로 거리 계산 |
| Stopwatch / Watch | [stopwatch_watch/](src/stopwatch_watch) | Control Unit + Datapath, 디바운스, FND |

## UART 명령

| 명령 | 대상 | 동작 |
| --- | --- | --- |
| `r` / `s` | 스톱워치 | 정지 중이면 실행 / 실행 중이면 정지 |
| `m` / `c` | 스톱워치 | 모드 전환 / 초기화 |
| `1` / `2` | 스톱워치 | Lap (long / short) |
| `L` `R` `U` `D` | 시계 | 왼쪽 · 오른쪽 · 위 · 아래 버튼과 같은 동작 |
| `S` / `T` | 센서 | HC-SR04 측정 시작 / DHT11 측정 시작 |
| `/get ` + `w` `s` `h` `t` `d` | 조회 | 시계 · 스톱워치 · 습도 · 온도 · 거리 값을 PC로 전송 |

UART 명령 신호는 [control_unit.v](src/control_unit.v)에서 보드 버튼 신호와 OR로 합쳐, 버튼과 PC가 같은 제어 경로를 사용합니다.

## Troubleshooting

**ASCII Sender Negative Slack**

- 원인: 센서 값을 10진 ASCII로 바꾸는 경로에 /, % 연산이 들어간 긴 조합논리(Logic Levels 16, CARRY4 ×7)가 생겨 ASCII_SENDER → UART_FIFO 경로에서 Setup 위반 1건 (WNS -0.004ns)
- 해결: 연산 구조를 단순화해 Timing 재분석 결과 모든 제약 만족 (WNS +2.113ns)

![Negative Slack 해결](images/ts_ascii_sender_slack.jpg)


**HC-SR04 거리값이 튀는 문제**

- 원인: FPGA 클럭과 무관하게 들어오는 Echo 신호를 FSM이 바로 사용해, 타이밍 분석에서 slack이 음수로 나옴
- 해결: Echo 입력에 플립플롭 2단 동기화기(`sync1 → sync2`)를 넣고, 상태 전이와 펄스 폭 계수를 동기화된 신호로만 판단 ([sr04_controller.v](src/sr04_controller.v))
- 결과: 거리값이 안정적으로 측정됨

> 팀 제출 코드(`UART_sensor_stopwatch_김민선_이성진.zip`)를 그대로 옮겼습니다. 재빌드 · 보드 재실행은 하지 않았습니다.
