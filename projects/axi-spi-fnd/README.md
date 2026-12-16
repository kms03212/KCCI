# AXI SPI FND Controller

[Notion 상세 페이지](https://www.notion.so/43702e1d1b2b8148b94ef68594fe9160)

## 프로젝트 개요

MicroBlaze, AXI4-Lite 레지스터, SPI Master/Slave와 4자리 FND를 연결하는 Basys3 기반 프로젝트입니다.

[GitHub](https://github.com/kms03212/KCCI/tree/main/projects/axi-spi-fnd)

## 설계 구성

AXI 주변장치 RTL, SPI Master/Slave, FND Controller, 통합 Top, Block Design, 단계별 테스트벤치가 보존돼 있습니다.

| 레지스터 | 주소 | 용도 |
| --- | --- | --- |
| CR | 0x00 | 시작·상태 제어 |
| TDR | 0x04 | 송신 데이터 |
| RDR | 0x08 | 수신 데이터 |
| BRR | 0x0C | SCLK 분주값 |

AXI 쓰기 주소와 데이터를 각각 보관해 AW와 W 채널이 따로 도착하는 경우를 처리합니다.

## 단일 보드 SPI 연결

버튼 입력을 동기화하고 한 클럭 시작 펄스를 만듭니다. Master와 Slave는 별도의 PMOD 핀에 연결되며 점퍼선 연결을 전제로 합니다. 단일 보드 Top의 100 MHz 입력과 분주값 49는 1 MHz SCLK 설정에 해당합니다.

## 검증 자료

SPI Master, Master/Slave, SPI/FND, 단일 보드 통합, AXI 통합 테스트벤치가 있습니다. 테스트벤치 파일 보존과 실제 실행 통과 여부는 별개이며 현재 재실행 결과는 없습니다.

## 확인 범위

위 내용은 보존된 코드 구조를 기준으로 작성했습니다. 최종 보드 동작 영상과 개인 담당 범위는 아직 확인이 필요합니다.

> 이 폴더는 팀 프로젝트 자료입니다. 공개된 코드 전체를 개인 단독 구현 성과로 주장하지 않으며, 원본 주석과 출처를 보존했습니다.

## 소스 탐색

- [AXI 주변장치](src/axi_spi_peripheral.sv)
- [SPI Master](src/spi_master.v),[Slave](src/spi_slave.sv)
- [FND](src/fnd_controller.sv)
- [버튼 시작·PMOD 점퍼선 Top](src/spi_fnd_one_board_top.sv)
- [MicroBlaze 내부 연결 Top](src/microblaze_spi_fnd_top.sv)
- [테스트벤치 5종](simulation)
- [Block Design](block_design/microblaze_spi_system.bd),[핀 제약](constraints/spi_fnd_one_board.xdc)

## 시뮬레이션 준비

Vivado 프로젝트에 src의 RTL과 simulation의 테스트벤치를 추가합니다. SPI 단독 검증은 tb_spi_master, 송수신은 tb_spi_master_slave, AXI 통합은 tb_axi_spi_fnd_one_board를 Simulation Top으로 선택합니다. MicroBlaze Top은 Block Design의 생성 모듈과 관련 IP가 필요하므로 독립 SPI 시뮬레이션에서는 제외합니다.

버튼 시작 Top의 PMOD 점퍼선 연결과 MicroBlaze Top의 내부 루프백은 서로 다른 구성입니다. 사용하는 Top에 맞는 핀 제약과 reset 극성을 확인해야 합니다. Vitis 애플리케이션은 이번 전송본에 포함된 자료에서 확인하지 못했습니다.

이번 정리는 원본 RTL/TB의 보존과 구조 확인이며 시뮬레이션 재실행·보드 동작 검증은 수행하지 않았습니다.

## 출처

사용자가 제공한 v4 전송본의 AXI SPI FND 프로젝트 자료입니다. 개인 담당 범위는 별도 확인이 필요합니다.
