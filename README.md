# 김민선 · Digital Design & Verification Portfolio

대한상공회의소 서울기술교육센터 **AI 시스템반도체 설계 과정**(2026.07.07 – 2027.02.03)에서 진행한 프로젝트와 실습 코드를 정리한 저장소입니다.
RTL 설계와 UVM 검증을 중심으로, AXI SoC·STM32 펌웨어·온디바이스 AI까지 다뤘습니다.

- Notion 포트폴리오: [프로젝트 상세 정리](https://www.notion.so/3f902e1d1b2b81d588fdf2287a66f64d)
- Contact: kms03212@naver.com

## 폴더 구성

```
KCCI/
├── projects/                # 완료한 프로젝트 (각 폴더에 README)
│   ├── fifo-uvm/            # FIFO UVM 검증
│   ├── rv32i-apb/           # RV32I Multi-Cycle CPU + APB Bus
│   ├── sensor-uart-fifo/    # Sensor · Stopwatch · UART FIFO 통합 (FPGA)
│   ├── axi-spi-fnd/         # MicroBlaze · AXI4-Lite · SPI · FND
│   ├── face-fortune/        # 온디바이스 AI 동물상 · 포켓몬 모듈
│   ├── freertos-rc-car/     # STM32 FreeRTOS RC Car
│   └── stm32-elevator/      # STM32 3층 엘리베이터
└── study/                   # 수업 실습 코드
    ├── systemverilog/       # RV32I CPU, RAM 실습
    └── verilog/
```

## Projects

| 분야 | 프로젝트 | 기간 · 인원 | 내 역할 / 결과 |
| --- | --- | --- | --- |
| Verification | [FIFO UVM Verification](projects/fifo-uvm) | 2026.08.31 – 09.07 · 개인 | UVM 환경 직접 구성, Random 5,000회 FAIL 0 · Coverage 100% |
| RTL / SoC | [RV32I CPU + APB Bus](projects/rv32i-apb) | 2026.09.07 – 09.16 · 4인 | APB Requester · Completer 설계, 누적합 SW 통합 시뮬레이션(결과 55) |
| FPGA | [Sensor · UART FIFO 통합 시스템](projects/sensor-uart-fifo) | 2026.08 · 2인 | UART 명령으로 제어하는 시계 · 스톱워치 · DHT11 · HC-SR04 |
| SoC | [AXI SPI FND Controller](projects/axi-spi-fnd) | 2026.11 | MicroBlaze · AXI4-Lite 레지스터 · SPI Master/Slave · FND |
| On-Device AI | [Face Fortune](projects/face-fortune) | 2026.10 · 4인 | 동물상 · 포켓몬 결과 모듈 전체 (MobileNetV2, CNN 60% + 구조 40%) |
| Embedded | [FreeRTOS RC Car](projects/freertos-rc-car) | 2026.11.12 – 11.17 · 팀 | 초음파 3채널 자동 주행 판단 |
| Embedded | [STM32 Elevator](projects/stm32-elevator) | 2026.11.05 – 11.09 · 2인 | 포토 인터럽터 · 스텝모터 · UART GUI |

## Skills

| 구분 | 내용 |
| --- | --- |
| Language | Verilog, SystemVerilog(UVM), C, Python, RISC-V Assembly |
| Tool | Vivado · XSIM, Verdi, STM32CubeIDE, FreeRTOS, TensorFlow · TFLite |
| Board / Bus | Basys3, STM32 NUCLEO-F411RE, Raspberry Pi, AMBA APB, AXI4-Lite, UART · SPI · I2C |

## 자료 범위

팀 프로젝트 폴더는 팀 자료이며, 각 README의 "담당"에 적힌 부분이 개인 기여입니다. 원본 주석을 보존했습니다.
FIFO UVM은 원본 코드가 소실되어 최종 발표자료로 결과를 설명합니다. 저장소 정리는 빌드 · 시뮬레이션 · 보드 재실행 완료를 뜻하지 않습니다.
