# 김민선 · RTL·FPGA 설계 및 기능 검증

CPU·버스·UVM 검증과 임베디드 통합 프로젝트를 정리한 포트폴리오 저장소입니다.

## 프로젝트

| 프로젝트 | 핵심 내용 | 소스·자료 | Notion |
| --- | --- | --- | --- |
| RV32I CPU·APB | APB Bus와 누적 SUM 시뮬레이션 | [프로젝트](projects/rv32i-apb/README.md) | [상세 설명](https://www.notion.so/3f902e1d1b2b816d817de45d816842e6) |
| FIFO UVM Verification | 8비트·깊이 16 FIFO 기능 검증 | [프로젝트](projects/fifo-uvm/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b81adac23fd8db5352918) |
| AXI SPI FND Controller | AXI 레지스터·SPI·FND 연결 | [프로젝트](projects/axi-spi-fnd/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b8148b94ef68594fe9160) |
| STM32 Elevator | 층 감지·모터·GUI 통합 | [프로젝트](projects/stm32-elevator/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b81e09844f66474655601) |
| FreeRTOS RC Car | Task·Queue·센서 기반 주행 | [프로젝트](projects/freertos-rc-car/README.md) | [상세 설명](https://www.notion.so/43702e1d1b2b81b18df7c6cf5dd16341) |

## 자료 구성

AXI SPI FND, Elevator, RC Car의 v4 전송본 소스·설정 파일 61개를 팀 프로젝트 자료로 공개했습니다. Elevator 27개, RC Car 21개, AXI SPI FND 13개이며 원본 주석을 보존했습니다. 개인별 구현 분담과 팀 전체 결과는 구분해 읽어 주세요. STM32 프로젝트는 의존 파일 복원이 필요한 핵심 소스 발췌본이며 실행 준비 사항은 각 README에 적었습니다. FIFO UVM은 원본 코드가 소실되어 최종 발표자료로 검증 결과를 설명합니다. RV32I/APB의 개인 담당은 팀 역할표에 기재된 APB Bus 및 누적 SUM 시뮬레이션입니다.

## 학습 코드

[SystemVerilog 학습 자료](study/systemverilog)에는 기존 RV32I 및 RAM 실습이 있습니다. 대표 프로젝트의 팀 결과와 학습 코드는 각 폴더의 설명을 기준으로 확인해 주세요.

## 검증 상태

소스 파일 확인, 발표자료 결과, 영상 동작 확인을 구분해 기재했습니다. 이번 저장소 정리는 펌웨어 빌드·시뮬레이션·보드 재실행 완료를 의미하지 않습니다.
