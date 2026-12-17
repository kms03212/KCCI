# AXI SPI FND Controller

[Notion 상세 페이지](https://www.notion.so/43702e1d1b2b8148b94ef68594fe9160)

## 프로젝트 개요

MicroBlaze, AXI4-Lite 레지스터, SPI Master/Slave와 4자리 FND를 연결해 Master에서 Slave로 데이터를 보내 FND에 표시하는 Basys3 기반 **개인 과제**입니다. AXI 주변장치, SPI Master/Slave, FND 컨트롤러, 테스트벤치 5종을 모두 직접 작성했습니다.

[GitHub](https://github.com/kms03212/KCCI/tree/main/projects/axi-spi-fnd)

## 설계 구성

AXI 주변장치 RTL, SPI Master/Slave, FND Controller, 통합 Top, Block Design, 단계별 테스트벤치로 구성했습니다.

| 레지스터 | 주소 | 용도 |
| --- | --- | --- |
| CR | 0x00 | 시작·상태 제어 |
| TDR | 0x04 | 송신 데이터 |
| RDR | 0x08 | 수신 데이터 |
| BRR | 0x0C | SCLK 분주값 |

AXI 쓰기 주소와 데이터를 각각 보관해 AW와 W 채널이 따로 도착해도 처리하도록 설계했습니다. 현재 테스트벤치는 두 채널을 동시에 보내는 경우만 확인합니다.

## 단일 보드 SPI 연결

버튼 입력을 동기화하고 한 클럭 시작 펄스를 만듭니다. Master와 Slave는 별도의 PMOD 핀에 연결되며 점퍼선 연결을 전제로 합니다. 단일 보드 Top의 100 MHz 입력과 분주값 49는 1 MHz SCLK 설정에 해당합니다.

## 검증

SPI Master → Master/Slave → SPI/FND → 단일 보드 통합 → AXI 통합 순서로 범위를 넓혀 가며 테스트벤치 5종을 작성했습니다.

## 한계

- Slave의 MISO는 0으로 고정되어 있어, 현재 구조는 Master에서 Slave로 가는 단방향 전송입니다. Master의 수신 경로(RDR)는 구현되어 있지만 Slave 응답은 아직 없습니다.
- `tb_spi_master`는 MOSI를 MISO로 되돌리는 루프백만 구성하고 수신값을 자동 비교하지는 않습니다.
- MicroBlaze에서 레지스터를 제어한 C 코드는 이 저장소에 포함되어 있지 않습니다.

## 소스 탐색

- [AXI 주변장치](src/axi_spi_peripheral.sv)
- [SPI Master](src/spi_master.v),[Slave](src/spi_slave.sv)
- [FND](src/fnd_controller.sv)
- [버튼 시작·PMOD 점퍼선 Top](src/spi_fnd_one_board_top.sv)
- [MicroBlaze 내부 연결 Top](src/microblaze_spi_fnd_top.sv)
- [테스트벤치 5종](simulation)
- [Block Design](block_design/microblaze_spi_system.bd),[핀 제약](constraints/spi_fnd_one_board.xdc)

## 시뮬레이션 준비

Vivado 프로젝트에 src의 RTL과 simulation의 테스트벤치를 추가합니다. SPI 단독 검증은 tb_spi_master, Master → Slave 전송은 tb_spi_master_slave, AXI 통합은 tb_axi_spi_fnd_one_board를 Simulation Top으로 선택합니다. MicroBlaze Top은 Block Design의 생성 모듈과 관련 IP가 필요하므로 독립 SPI 시뮬레이션에서는 제외합니다.

버튼 시작 Top의 PMOD 점퍼선 연결과 MicroBlaze Top의 내부 루프백은 서로 다른 구성입니다. 사용하는 Top에 맞는 핀 제약과 reset 극성을 확인해야 합니다.

