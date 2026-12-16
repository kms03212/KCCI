# FIFO UVM Verification

[Notion 상세 페이지](https://www.notion.so/43702e1d1b2b81adac23fd8db5352918)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.08.31 – 09.07 | 개인 프로젝트 | SystemVerilog, UVM, Vivado, XSIM |

## 한눈에 보기

- **요약**: 8bit · 16-depth 동기식 FIFO의 UVM 검증 환경
- **담당**: FIFO RTL 설계와 UVM 검증 환경 전체 (Sequence · Driver · Monitor · Scoreboard · Coverage)
- **시퀀스**: Reset 5 · Full 32 · Empty 32 · Concurrent 5 · Random 5,000회
- **결과**: Scoreboard FAIL 0, 기능 커버리지 100% (Operation 4 × State 3 교차 조합 포함)
- **Design Point**: Clocking Block으로 Driver는 posedge 후 #1에 구동, Monitor는 #1step에 샘플링해 race condition 방지

![UVM 검증 환경](images/uvm_env.png)


## 프로젝트 개요

8비트·깊이 16 동기식 FIFO의 기능을 SystemVerilog UVM 환경에서 검증한 프로젝트입니다.

[최종 발표자료](https://docs.google.com/presentation/d/1058nQmnLubhgCpmWL-e_w-CSyZ2R9Ocm/edit) · [GitHub](https://github.com/kms03212/KCCI/tree/main/projects/fifo-uvm)

## 검증 구조

Driver로 입력을 구동하고 Monitor로 동작을 관찰합니다. Scoreboard로 기대 결과와 실제 출력을 비교하고 Coverage로 계획한 시나리오의 수행 여부를 확인합니다.

| 시나리오 | 검증 대상 |
| --- | --- |
| Reset | 초기화 동작 |
| Full / Empty | FIFO 경계 상태 |
| 동시 Push/Pop | 동시 요청 처리 |
| Random | 다양한 입력 조합 |

## 최종 결과

최종 발표자료 기준 **Scoreboard FAIL 0**, **정의한 기능 커버리지 100%**입니다. 이 수치는 발표자료에서 정의한 검증 범위에 해당합니다.

## 자료 상태

원본 RTL과 UVM 테스트벤치는 소실되어 최종 발표자료를 근거로 설명합니다. 보존 로그의 최종 실행본 여부는 확인되지 않아 최종 결과 수치로 사용하지 않습니다.

## 보존된 환경 화면

[이미지와 상세 자료](https://www.notion.so/43702e1d1b2b81adac23fd8db5352918)

Verdi 환경 참고 화면이며 최종 커버리지 결과 화면은 아닙니다.