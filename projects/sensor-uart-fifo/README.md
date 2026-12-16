# Sensor · Stopwatch · UART FIFO 통합 시스템

[Notion 상세 페이지](https://www.notion.so/3f902e1d1b2b81f39cd3da145ebd3c01)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.08 (08.18 제출) | 2인 팀 (김민선 · 이성진) | Verilog, Vivado, Basys3, UART, DHT11, HC-SR04 |

## 한눈에 보기

- **요약**: 시계 · 스톱워치 · 온습도 · 거리 측정을 버튼과 PC(UART)로 제어하는 FPGA 시스템
- **담당**: [본인 담당 모듈 입력]
- **진행 단계**: Stopwatch/Watch → UART TX → FIFO → UART + Stopwatch → Sensor 통합

## 구성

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

[문제 → 원인 → 해결 입력]

> 팀 제출 코드(`UART_sensor_stopwatch_김민선_이성진.zip`)를 그대로 옮겼습니다. 재빌드 · 보드 재실행은 하지 않았습니다.
