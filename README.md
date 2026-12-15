# 김민선 | RTL·FPGA 설계 및 검증

반도체 RTL·FPGA 설계와 기능 검증 프로젝트를 정리하는 저장소입니다. 프로젝트 설명은 실제 코드와 결과 자료를 확인하며 단계적으로 추가합니다.

## 주요 프로젝트

| 프로젝트 | 내용 | 현재 자료 상태 |
|---|---|---|
| RV32I CPU·APB | Multi-Cycle CPU와 APB RAM·GPI·GPO 연동, 누적 SUM 프로그램 시뮬레이션 | 팀 발표자료와 CPU RTL 확보. APB 개인 구현 범위 대조 중 |
| FIFO UVM | 8비트·깊이 16 동기식 FIFO 검증 | 발표자료와 Verdi 결과 보존. 원본 FIFO RTL/TB 파일 손상 |
| AXI SPI FND | AXI4-Lite, SPI Master/Slave, 4자리 FND 통합 | RTL·테스트벤치·Block Design 확보. 실물 결과 대조 중 |
| STM32 Elevator | 층 감지 센서와 스텝모터를 이용한 3층 제어 | 소스·발표·동작 자료 대조 중 |
| FreeRTOS RC Car | 센서·모터·표시 기능을 Task로 분리한 주행 제어 | 소스·발표·동작 자료 대조 중 |

## 자료 사용 기준

팀 프로젝트에서는 개인 담당 범위와 팀 전체 결과를 구분합니다. 수치와 동작 결과는 보존된 로그·파형·영상으로 확인된 범위만 기재합니다. AI를 활용한 보고서 작성 및 평가 활동은 포트폴리오 대상에서 제외했습니다.

## 프로젝트별 상세 페이지

| 프로젝트 | GitHub | Notion |
|---|---|---|
| RV32I CPU·APB | [코드·자료](projects/rv32i-apb/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b811a9af2e86461fd7c93) |
| FIFO UVM | [코드·자료](projects/fifo-uvm/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b81adac23fd8db5352918) |
| AXI SPI FND | [코드·자료](projects/axi-spi-fnd/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b8148b94ef68594fe9160) |
| STM32 Elevator | [코드·자료](projects/stm32-elevator/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b81e09844f66474655601) |
| FreeRTOS RC Car | [코드·자료](projects/freertos-rc-car/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b81b18df7c6cf5dd16341) |
