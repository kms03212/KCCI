# FIFO UVM Verification

8비트, 깊이 16 동기식 FIFO의 Reset, Full, Empty, 동시 Push/Pop, 랜덤 동작을 UVM으로 검증한 프로젝트입니다. 발표 자료에는 정의한 기능 커버리지 100%가 기재돼 있습니다. 보존 로그 설명에는 PASS 2,970, FAIL 0, SKIP 6, Overall Coverage 98.27%, UVM_ERROR 0, UVM_FATAL 0이 기록돼 있습니다.

## 확인 중인 내용

두 커버리지 수치의 측정 범위가 달라 구분해 표기합니다. 전송된 fifo.sv와 tb_fifo_uvm.sv는 0바이트로 원본 소스를 재실행할 수 없습니다.

이 문서는 포트폴리오 초안입니다. 원본 코드와 결과 자료를 대조한 뒤 확정합니다.

## Notion 상세 설명

https://www.notion.so/43702e1d1b2b81adac23fd8db5352918

## 보존 로그에서 확인한 결과

`0906_fifo_uvm/verdiLog/sim.log` 기준 Scoreboard PASS 2,970 / FAIL 0 / SKIP 6입니다. Coverage Report는 Overall 98.27%, push 100%, pop 100%, full 100%, empty 100%, wdata 99.61%, rdata 88.28%, push/pop 100%입니다. 발표자료의 100%와 Overall 98.27%는 동일한 수치로 취급하지 않습니다.
