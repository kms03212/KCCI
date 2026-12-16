# Face Fortune · On-Device AI

[Notion 상세 페이지](https://www.notion.so/43802e1d1b2b81b482e8ca8eeff310ba)

| 기간 | 인원 | 기술 |
| --- | --- | --- |
| 2026.10 | 4인 팀 (김도현 · 김민선 · 김진환 · 설재광) | Python, TensorFlow Lite, MobileNetV2, Raspberry Pi, Flask |

## 한눈에 보기

- **요약**: Raspberry Pi에서 얼굴을 로컬 분석해 관상 · 동물상 · 포켓몬 결과를 보여주는 키오스크 웹앱. 얼굴 사진은 외부로 전송하지 않습니다.
- **담당**: 동물상 · 포켓몬 결과 모듈 전체 (데이터 준비 → 학습 → 점수 설계 → 웹 연동 → 테스트)

## 동물상 점수 흐름

![동물상 점수 흐름](images/animal_score_flow.png)

| 단계 | 내용 |
| --- | --- |
| 대표 얼굴 | 유효 프레임 30개 중 대표 얼굴 5개 선택 |
| CNN 특징 | MobileNetV2(미세조정)로 1280차원 특징 추출 후 평균 |
| 동물 유사도 | 15종 × 대표 특징 3개와 코사인 유사도, 종별 최고값 사용 |
| 결합 점수 | CNN 이미지 유사도 60% + 얼굴 구조 유사도 40% |
| 결과 연결 | 동물상 TOP3와 얼굴 구조 스타일로 포켓몬 후보 규칙 매칭 (동률 기준 0.03) |

점수는 분류 확률이 아니므로 화면에 "닮음도 ○○점"으로 표시했습니다.

## Troubleshooting

AI를 활용해 담당 코드를 3회 검증했습니다.

- 문서의 가중치 85:15와 운영 코드 60:40 불일치 → 문서를 60:40으로 정정
- NaN · 무한대 · 음수 비율, 빈 입력, 미등록 클래스 미처리 → 입력 차단과 예외 처리 추가
- 개선본에서 정상 결과 5/5 유지, 비정상 입력 8/8 차단, 저장 · 웹 API 계약 9개 중 8개 통과

## 담당 산출물

`run_team_animal_test.py` · `test_animal_final.py` · `test_animal_match.py` · `test_pokemon_final.py` · `pokemon_matching_config.json` · `animal15_multi_prototypes*.npz` · `animal15_geometry_profiles.npz`

> 팀 프로젝트 원본(약 140MB, 모델 · 이미지 포함)은 저장소에 올리지 않았습니다.
