# Stopwatch & Watch (FPGA)

[Notion 상세 페이지](https://www.notion.so/43802e1d1b2b81b7b467fb3b95652167)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.07.29 – 08.04 (08.03 발표) | 2인 팀 (김민선: Watch 파트 · 김민식: Stopwatch 파트) | Verilog HDL, Vivado 2020.2, Basys3(100MHz) |

Basys3에서 스톱워치(Run / Stop / Clear / Mode / Lap)와 시계(자리 선택, Up/Down 시간 수정)를 하나의 FND로 표시하는 설계입니다. 이 중 **Watch 파트**(자리 선택, Up/Down 시간 수정, 설정 모드, FND 표시)를 담당했고, 두 파트를 top으로 합치는 과정의 reset · 버튼 분리도 맡았습니다.

![Block Diagram](images/block_diagram.jpg)

## 코드

| 파일 | 내용 |
| --- | --- |
| [`src/top_stopwatch_watch.v`](src/top_stopwatch_watch.v) | top 통합 (reset · 버튼 분배) |
| [`src/watch_control_unit.v`](src/watch_control_unit.v) · [`src/watch_datapath.v`](src/watch_datapath.v) | Watch 파트 |
| [`src/stopwatch_control_unit.v`](src/stopwatch_control_unit.v) · [`src/stopwatch_datapath.v`](src/stopwatch_datapath.v) | Stopwatch 파트 (김민식) |
| [`src/fnd_controller.v`](src/fnd_controller.v) · [`src/btn_debounce.v`](src/btn_debounce.v) | FND 표시 · 버튼 디바운스 |
| [`constrs/Basys-3-Master.xdc`](constrs/Basys-3-Master.xdc) | Basys3 핀 설정 |


## Troubleshooting (4건 모두 직접 해결)

| 문제 | 원인 | 수정 |
| --- | --- | --- |
| reset 동시 입력 | 시계와 스톱워치가 reset 하나를 공유해 한쪽을 초기화하면 다른 쪽도 초기화 | sw[1]로 분리해 각 모드에 필요한 reset만 전달 |
| 버튼 입력 충돌 | 두 기능이 같은 버튼을 공유해 동시에 동작 | top에서 스위치로 버튼 신호를 모듈별로 분배 |
| 시간 설정 중 자동 증가 | 설정 중에도 tick으로 값이 증가해 수정한 값이 바뀜 | set_mode일 때 자동 증가 정지 |
| 표시 모드 전환 시 자리 선택 오류 | 화면을 바꿔도 이전 FSM 상태가 남음 | display_mode에 따라 sec/msec, hour/min 상태 구분 |

![Troubleshooting](images/troubleshooting.jpg)
