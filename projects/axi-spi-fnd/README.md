# AXI SPI FND Controller

MicroBlaze, AXI4-Lite 레지스터, SPI Master/Slave, 4자리 FND를 Basys3 단일 보드에 통합한 프로젝트입니다. 전송본에 AXI 주변장치, SPI, FND, 통합 Top, Block Design과 단계별 테스트벤치가 있습니다.

## 확인 중인 내용

레지스터 맵, 시뮬레이션 파형, 실물 영상의 일치 여부를 확인 중입니다.

이 문서는 포트폴리오 초안입니다. 원본 코드와 결과 자료를 대조한 뒤 확정합니다.

## Notion 상세 설명

https://www.notion.so/43702e1d1b2b8148b94ef68594fe9160

## 코드에서 확인한 구성

- `axi_spi_peripheral.sv`는 0x00 CR, 0x04 TDR, 0x08 RDR, 0x0C BRR 레지스터를 정의합니다.
- AXI 쓰기 주소와 데이터를 별도 레지스터에 보관해 AW/W 채널의 독립적인 도착을 처리합니다.
- `spi_fnd_one_board_top.sv`는 버튼 시작 펄스, SPI Master/Slave, FND Controller를 연결합니다.
- 단일 보드 Top은 Master 출력과 Slave 입력을 PMOD 점퍼선으로 연결하는 구조입니다.

위 항목은 전송본의 코드 확인 결과입니다. 실제 보드 동작 여부는 영상과 대조 중입니다.
