# RV32I CPU·APB

[Notion 상세 페이지](https://www.notion.so/3f902e1d1b2b816d817de45d816842e6)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.09.07 – 09.16 | 4인 팀 (김승현 · 이성진 · 김민선 · 송재경) | SystemVerilog, RISC-V RV32I, AMBA APB, Vivado, C |

## 한눈에 보기

- **요약**: RV32I 멀티사이클 CPU와 APB 버스(BRAM · GPI · GPO)로 구성한 SoC
- **담당**: APB Requester · Completer 설계, 누적 SUM SW 탑재 및 시뮬레이션
- **핵심 구현**: IDLE → SETUP → ACCESS FSM, PADDR[31:28] · PADDR[11:8] 2단계 주소 디코딩 (PSEL0–6)
- **결과**: 파형으로 RAM 0x12345678 쓰기, GPI 0x5A 읽기, GPO 0x55 출력, 누적합 45 + 10 = 55 확인
- **Waveform Check**: MEM 다음 클럭에 CPU 주소가 바뀌어 보여도, 전송 주소는 ACCESS 진입 때 저장돼 결과에 영향 없음

![APB 구조](images/apb_structure.png)


## 프로젝트 개요

RV32I Multi-Cycle CPU의 데이터 접근을 APB 버스로 RAM·GPI·GPO에 연결한 4인 팀 프로젝트입니다.

[팀 발표자료](https://docs.google.com/presentation/d/1Cd2bdTXQrkmvPB3nXw0TspbnwtKkbtKF/edit) · [GitHub](https://github.com/kms03212/KCCI/tree/main/projects/rv32i-apb)

## 담당 역할

팀 발표자료 역할표 기준으로 APB Bus 및 누적 SUM 소프트웨어 시뮬레이션을 담당했습니다. 전체 구조·메모리, CPU, R/I UVM 검증은 다른 팀원의 담당 파트입니다.

## 시스템 구조와 설계

명령어는 Instruction ROM에서 읽고, 데이터 요청은 CPU에서 APB Requester를 거쳐 RAM·GPI·GPO Completer로 전달됩니다.

APB Requester는 IDLE, SETUP, ACCESS 상태로 전송을 진행하고 PREADY 응답으로 완료를 확인합니다. 주소 디코딩으로 대상 주변장치를 선택합니다. 발표자료의 GPIO·FND·UART 확장 항목은 인터페이스 준비 단계입니다.

## 검증 결과

1부터 10까지 누적 합산한 프로그램의 최종 결과는 55입니다. 발표자료에는 BRAM 읽기·쓰기와 Stack 사용 과정도 포함돼 있습니다.

## 자료 범위

전송본에는 CPU RTL과 테스트벤치가 보존돼 있습니다. APB 소스는 reference 경로에 있어 개인 구현 코드로 확정하지 않았습니다. 일부 CPU 파형에는 예시라는 편집 메모가 있으므로 실제 실행 결과의 근거로 사용하지 않습니다.

## 구조도

[이미지와 상세 자료](https://www.notion.so/3f902e1d1b2b816d817de45d816842e6)

팀 발표자료의 CPU 데이터패스 설명 이미지입니다. 본인의 APB 담당 범위와 전체 CPU 설계 범위를 구분합니다.