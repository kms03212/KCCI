# AIR LOCK · OV7670 SCCB 카메라 초기화

[Notion 상세 페이지](https://www.notion.so/43802e1d1b2b81f2abd4fce23b725d14)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.12.11 – 진행 중 (SCCB 파트 12.15 – 12.16) | 7인 팀 | SystemVerilog, Vivado, Basys3, OV7670, Logic 2 |

## 프로젝트 개요

OV7670 카메라로 종이 키패드 위 빨간 스티커를 인식해 비밀번호를 입력하는 비접촉 도어락 **AIR LOCK** 팀 프로젝트입니다.
흐름: 카메라 설정(SCCB) → 프레임버퍼 → 좌표 추출 → 칸 판단 → 도어락 FSM → VGA 화면 · UART 기록

![AIR LOCK 시스템 구성](images/airlock_system.jpg)

## 담당 (본인 파트): SCCB

- 기존에 STM32(I2C)로 하던 OV7670 초기 설정을 FPGA로 옮겨, 팀 시스템이 STM32 없이 동작하도록 함
- SCCB Master 설계 (`sioc` 약 100 kHz, `siod` inout · 0일 때만 Low 출력, 1일 때 High-Z)
- 레지스터 테이블 77개 작성 및 순차 기록, 완료 시 `init_done` 출력
- 시뮬레이션과 Logic 2 실기 파형으로 전송 확인, VGA 영상 출력 확인

## 코드 (본인 파트만)

| 파일 | 내용 |
| --- | --- |
| [`src/sccb_master.sv`](src/sccb_master.sv) | SCCB Master (3-phase write, `sioc` · `siod`) |
| [`src/ov7670_init.sv`](src/ov7670_init.sv) | 레지스터 테이블 순차 기록, `init_done` 출력 |
| [`src/ov7670_reg_table.sv`](src/ov7670_reg_table.sv) | OV7670 레지스터 77개 |
| [`src/ov7670_sccb.sv`](src/ov7670_sccb.sv) | SCCB 파트 top |
| [`tb/tb_sccb_master.sv`](tb/tb_sccb_master.sv) · [`tb/tb_ov7670_sccb.sv`](tb/tb_ov7670_sccb.sv) | 단일 전송 · 전체 초기화 시뮬레이션 |

프레임버퍼 · VGA 등 팀원 파트 코드는 포함하지 않았습니다.


설계 · 트러블슈팅 상세는 Notion 페이지에 정리했습니다.
