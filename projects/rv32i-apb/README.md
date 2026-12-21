# RV32I CPU · APB Bus

[Notion 상세 페이지](https://www.notion.so/3f902e1d1b2b816d817de45d816842e6)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.09.11 – 09.16 (09.16 발표) | 4인 팀 (8조) | SystemVerilog, RISC-V RV32I, AMBA APB, Vivado, C |

## 한눈에 보기

- **요약**: RV32I Multi-Cycle CPU의 메모리 접근을 APB 버스로 BRAM · 주변장치에 연결한 SoC 팀 프로젝트
- **담당 (본인 파트)**: APB 구조 및 동작 · 누적 SUM 소프트웨어 탑재 · APB Read/Write 동작 검증
- **핵심**: APB Requester FSM (IDLE → SETUP → ACCESS), PREADY 확인 후 IDLE 복귀
- **결과**: 1~10 누적합 프로그램을 CPU에서 실행해 최종 합 **55**가 a0에 저장되는 것을 파형으로 확인, SW/LW가 APB를 거쳐 BRAM Write/Read로 완료되는 것을 확인

## 팀 구성과 담당 범위

| 파트 | 내용 |
| --- | --- |
| 개요 · 구조 · 메모리 | 팀원 |
| Multi-Cycle CPU | 팀원 |
| **APB 버스 + 누적 SUM SW 탑재 · 시뮬레이션** | **본인** |
| R/I-Type UVM 검증 | 팀원 |

## 1. APB 구조 및 동작

![APB 구조](images/apb_structure_fsm.jpg)

CPU의 Memory Access 요청을 APB Bus로 처리합니다.

1. **CPU Request 저장**: CPU의 Address, Write Data, Write 정보를 저장해 APB 전송 동안 주소와 데이터를 유지
2. **Address Decoding**: Memory Map을 기준으로 접근 대상을 선택 (PSEL0 ~ PSEL6)
3. **APB Transfer 제어**: FSM으로 IDLE → SETUP → ACCESS 진행, PREADY를 확인하면 전송을 끝내고 IDLE로 복귀

## 2. 누적 SUM 소프트웨어 동작

![누적 SUM 흐름](images/sum_software_flow.jpg)

1부터 10까지 누적합을 계산하는 C 프로그램을 RV32I 기계어로 변환해 CPU에서 실행하고, 단계별로 파형을 추적했습니다 (Stack Pointer 초기값 0x1000_0200).

| 단계 | 파형에서 확인한 내용 |
| --- | --- |
| SP · Stack Frame 초기화 | ra와 s0를 Stack에 저장해 함수 호출 전 레지스터 상태 보존 |
| Frame Pointer · 변수 초기화 | s0를 Frame Pointer로 설정하고 Stack 영역에 a=0, sum=0 저장 |
| 첫 반복 · 함수 호출 | a를 1 증가시켜 a1=1, a0=0을 준비하고 adder(sum, a) 호출 |
| 최종 누적합 | 이전 누적합 45와 a=10을 ADD → 55를 반환값 a0에 저장 |
| 반복 종료 | a=10에서 10 ≤ 9 조건(BLE)이 거짓 → 반복 종료, while(1) 유지 |

![최종 누적합 55](images/sum_final_55.jpg)

## 3. APB Read / Write 동작 검증

![APB Read/Write 파형](images/apb_read_write_wave.jpg)

- **Store (SW)**: APB Write 전송 → BRAM Write 완료
- **Load (LW)**: APB Read 전송 → BRAM Read 완료
- Write와 Read 모두 SETUP → ACCESS 단계를 거쳐 PREADY 응답으로 완료되는 것을 확인

## 자료

- 팀 발표자료: [Google Slides](https://docs.google.com/presentation/d/1Cd2bdTXQrkmvPB3nXw0TspbnwtKkbtKF/edit) (본인 파트: APB 구조 및 동작 ~ APB Read/Write 동작 검증)

## 코드

제출한 팀 공유본입니다.

| 경로 | 내용 |
| --- | --- |
| [`src/apb_requester.sv`](src/apb_requester.sv) | CPU 메모리 접근을 APB 전송으로 바꾸는 Requester (SETUP → ACCESS) |
| [`src/apb_bram.sv`](src/apb_bram.sv) | APB Slave BRAM |
| [`src/APB_GPI.sv`](src/APB_GPI.sv) · [`src/APB_GPO.sv`](src/APB_GPO.sv) · [`src/APB_GPIO.sv`](src/APB_GPIO.sv) | APB GPIO 주변장치 |
| [`src/rv32i_cpu.sv`](src/rv32i_cpu.sv) · [`src/control_unit.sv`](src/control_unit.sv) · [`src/datapath.sv`](src/datapath.sv) | RV32I Multi-Cycle CPU |
| [`src/instruction_rom.sv`](src/instruction_rom.sv) · [`src/data_memory.sv`](src/data_memory.sv) · [`src/define.svh`](src/define.svh) · [`src/rv32i_pkg.sv`](src/rv32i_pkg.sv) | ROM · 메모리 · 정의 |
| [`mem/`](mem) | 프로그램 ROM 이미지 (누적 SUM, APB RAM 테스트 등) |
| [`sim/tb_rv32i.sv`](sim/tb_rv32i.sv) | 시뮬레이션 테스트벤치 |
