# 김민선 · Digital Design & Verification Portfolio

대한상공회의소 서울기술교육센터 **AI 시스템반도체 설계 과정**(2026.07.07 – 2027.02.03)에서 진행한 프로젝트와 실습 코드를 정리한 저장소입니다.
RTL 설계와 UVM 검증을 중심으로, AXI SoC와 STM32 펌웨어까지 다뤘습니다.

- Notion 포트폴리오: [프로젝트 상세 정리](https://www.notion.so/3f902e1d1b2b81d588fdf2287a66f64d)
- Contact: kms03212@naver.com

## 폴더 구성

```
KCCI/
├── projects/                # 완료한 프로젝트 (각 폴더에 README)
│   ├── fifo-uvm/            # FIFO UVM 검증
│   ├── airlock-sccb/        # AIR LOCK 팀 프로젝트 중 OV7670 SCCB 파트
│   ├── rv32i-apb/           # RV32I Multi-Cycle CPU + APB Bus
│   ├── stopwatch-watch/     # Basys3 Stopwatch & Watch
│   ├── sensor-uart-fifo/    # Sensor · Stopwatch · UART FIFO 통합 (FPGA)
│   ├── axi-spi-fnd/         # MicroBlaze · AXI4-Lite · SPI · FND
│   ├── freertos-rc-car/     # STM32 FreeRTOS RC Car
│   ├── stm32-analog-clock/  # STM32 스텝모터 아날로그 시계
│   ├── stm32-elevator/      # STM32 3층 엘리베이터
│   └── stm32-lcd-multidisplay/ # STM32 LCD 멀티 디스플레이 (개인 과제)
└── study/                   # 수업 실습 코드
    ├── systemverilog/       # RV32I CPU, RAM 실습
    └── verilog/
```

## Projects

| 분야 | 프로젝트 | 기간 · 인원 | 내 역할 / 결과 |
| --- | --- | --- | --- |
| Verification | [FIFO UVM Verification](projects/fifo-uvm) | 2026.08.31 – 09.07 · 개인 | UVM 환경 직접 구성, Random 5,000회 FAIL 0 · Coverage 100% |
| SoC | [AXI SPI FND Controller](projects/axi-spi-fnd) | 2026.11 · 개인 | AXI4-Lite 주변장치 · SPI Master → Slave 전송 · FND · 테스트벤치 5종 직접 구현 |
| FPGA | [Sensor · UART FIFO 통합 시스템](projects/sensor-uart-fifo) | 2026.08 · 2인 | UART 명령 제어 통합 시스템, HC-SR04 Echo 동기화로 거리값 안정화 |
| FPGA | [AIR LOCK · OV7670 SCCB](projects/airlock-sccb) | 2026.12 · 7인 (진행 중) | SCCB Master 설계, Basys3에서 OV7670 레지스터 77개 초기화 (STM32 대체) |
| RTL / SoC | [RV32I CPU + APB Bus](projects/rv32i-apb) | 2026.09.07 – 09.16 · 4인 | APB 구조 · 누적 SUM SW 탑재 · APB Read/Write 검증 (누적합 55 확인) |
| FPGA | [Stopwatch & Watch](projects/stopwatch-watch) | 2026.08 · 2인 | Watch 파트 · top 통합 담당, reset · 버튼 충돌 등 트러블슈팅 4건 해결 |
| Embedded | [FreeRTOS RC Car](projects/freertos-rc-car) | 2026.11.12 – 11.17 · 2인 | 초음파 3채널 자동 주행 판단, PWM 모터 제어 |
| Embedded | [STM32 Elevator](projects/stm32-elevator) | 2026.11.05 – 11.09 · 2인 | 층 오감지 시 방향 검사 · FAULT 안전 정지, 스텝모터 · UART GUI |
| Embedded | [STM32 Analog Clock](projects/stm32-analog-clock) | 2026.10 · 4인 | DS3231 시각을 스텝모터 3개 바늘로 표시, 최단 방향 스텝 제어 |
| Embedded | [STM32 LCD Multi-Display](projects/stm32-lcd-multidisplay) | 2026.10.27 – 11.01 · 개인 | 달력 · 온습도 · 초음파 줄자 · 스톱워치 · 시계를 모드별로 LCD 표시 |

## Skills

| 구분 | 내용 |
| --- | --- |
| Language | Verilog, SystemVerilog(UVM), C, Python, RISC-V Assembly |
| Tool | Vivado · XSIM, Verdi, STM32CubeIDE, FreeRTOS, Git |
| Board / Bus | Basys3, STM32 NUCLEO-F411RE, AMBA APB, AXI4-Lite, UART · SPI · I2C |

