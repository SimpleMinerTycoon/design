# 존 1 '초원 채석장' 레벨 디자인 부록: 숨은 상자 키트 (웨이브 3 Z5b)

- 작성: 디자인팀 DZ 작업 에이전트, 2026-11-15. 본문(`zone1-level-design.md`)은 같은 웨이브의 다른 작업이 읽는 문서라 상자 설명은 이 부록 파일에만 썼고, PM이 웨이브 끝에 본문 §6.3(빌드 스크립트 표)과 §2.8(태그 표)로 합친다(계획 3장 규칙 7, W3-53). 키오스크 투명 벽 높이(§2.3.2)는 본문에 직접 고쳤다(v0.2.5).
- 범위: `build/45_secrets.luau`(상자 4 + 가림 바위 6 + 바위 턱 1 + 디딤돌 4 = 51부품), `build/99_validate.luau`(상자 검사 네 행). 계약은 계획 4.2(태그)·4.7(에셋 이름)과 A-Z5b·A-Z5a가 이긴다. 문서와 계획이 다르면 계획이 이긴다.
- 상태: 만들었고 `99_validate` 기본 실행이 `RESULT PASS 53 / FAIL 0 / WARN 0 / SKIP 0`이다. 상자는 웨이브 5의 Z5a(`ExploreService`)가 프롬프트를 붙이기 전까지 보이기만 하고 열리지 않는다(허용 목록의 `Secrets` 줄도 Z5a 전에는 비교에서 DISABLED로 나온다, W3-54).

## 1. 네 자리와 이유 (W3-50, W3-53)

좌표는 (x, z)이고 모두 `PlayArea` 안이다. 바닥 y는 상자 바닥(`Chest`의 아랫면)이다.

| `CacheId` | 자리 | 바닥 y | 앞(+Z)이 향하는 쪽 | 거리(노드 / 길 / 소품·랜드마크 3차원 / 절벽 콜라이더) | 설명 |
|---|---|---|---|---|---|
| `OakBack` | (−74, −22) | 0.40(지면 슬랩) | 동남동(70°). 큰 참나무를 돌아 나온 사람 쪽 | 24.4 / 79.1 / 5.99(`GreatOak/RootStone2`) / 22.0 | 큰 참나무(`Landmarks.GreatOak`, (−66, −26)) 뒤. 입구 구역 서쪽 끝. 바위 2개가 동쪽 시선을 가린다 |
| `NorthEastLedge` | (78, −100) | 5.00(턱 윗면) | 서남서(285°). 디딤돌 쪽 | 36.1 / 78.0 / 13.07(`Tree_08/Leaf3`) / 8.9 | 동쪽 절벽 앞면(x = 88)까지 10, 북쪽 절벽 앞면(z 약 −109)까지 9(절벽 콜라이더 `C_22_3`까지 3차원 8.9). 바위 턱 위(높이 5)에 있고 서쪽에 디딤돌 4개가 있다. 바위 1개가 남서쪽 시선을 가린다 |
| `MidWestShoulder` | (−58, −186) | 0.40 | 동남동(75°). 길 쪽 | 23.5 / 56.5 / 7.86(`Tree_23/Crown`) / 8.6 | 중층 서쪽 어깨. 남쪽 절벽 콜라이더(`C_08_1`)까지 8.6. 바위 2개가 길 쪽 시선을 가린다 |
| `SpireBack` | **(0, −318)** | 0.56(첨탑 앞 광장 바깥 판 윗면) | 남(0°). 길·첨탑 쪽 | 40.2 / 13.0 / 8.15(`CrystalSpire/Shard5`) / 4.0 | 수정 첨탑 뒤. 브리프의 (0, −314)에서 옮겼다(W3-50): (0, −314)는 길 중심선까지 9.0, `Shard5`까지 약 2.0이라 기준(길 12, 소품 반경 3)을 못 넘는다. 바위 1개가 서쪽 시선을 가린다 |

- 노드 거리 = 상자 중심에서 노드(예비 포함 208)까지의 수평(XZ) 거리의 최솟값, 길 = `LAYOUT.Road` 꺾은선까지의 수평 거리, 소품·랜드마크 = 아래 3의 3차원 거리. 모두 `99_validate`가 잰다(검사 ③). 위 표는 Studio에서 잰 값이고, NorthEastLedge의 노드 36.1은 예비 패치 `E10`(`OS_E10_5`)을 포함한 값이다(활성만 보면 40.5).
- (0, −318)은 첨탑 앞 광장 `SpirePlaza`의 바깥 판(윗면 0.56, 장식, 충돌 없음) 위라서 바닥 y를 0.56으로 했다. 걷는 슬랩(윗면 0.40)과 0.16 차이라 상자 밑이 판 가장자리에서 아주 조금 뜬다(판 가장자리는 z −319.0, 상자 뒷면은 −319.2).
- 앞이 향하는 쪽은 상자 로컬 +Z가 가리키는 방향이다(위 표의 각도는 월드 +z에서 +x 쪽으로 잰다). 뚜껑이 열리는 쪽이 길·디딤돌 쪽이 되게 했다.

## 2. 구조 (계획 4.7과 A-Z5a에 맞춘 세부, W3-53)

`Workspace.Zone1.Secrets`(Folder, 속성 `BuildKit = "45_secrets"`) 아래:

```
Secrets
├─ OakBack · NorthEastLedge · MidWestShoulder · SpireBack   (Model 4. 태그 Cache, 속성 CacheId(문자열, 이름과 같다), PrimaryPart = Chest, ModelStreamingMode = Atomic)
│   ├─ Chest (Part 3.2 × 1.5 × 2.2)  └ PromptAttachment (Attachment 1)
│   ├─ Lid (Model: LidTop 3.4 × 0.6 × 2.4, LidRidge 3.0 × 0.2 × 1.6. 피벗 = 뒤쪽 경첩 선의 중앙)
│   ├─ Glint1 · Glint2 (금빛 Neon 정육면체 0.6)
│   └─ Deco1 ~ Deco5 (장식 5)
├─ OakBack_Rocks · NorthEastLedge_Rocks · MidWestShoulder_Rocks · SpireBack_Rocks   (Folder 4. 바위 1~2개씩, 합 6)
└─ NorthEastLedge_Steps (Folder)   Ledge(바위 턱) · Step1 ~ Step4(디딤돌)
```

- **프레임**: 상자 모델 전체가 하나의 프레임을 쓴다. 원점 = 상자 바닥 중심, +Z = 앞(열리는 쪽), −Z = 뒤(경첩 쪽), +Y = 위. `Chest`는 이 프레임에서 중심 y 0.75다.
- **`Chest`**: `PivotOffset`은 기본이라 `Cache:GetPivot().Position`이 곧 `Chest` 중심이다. **서버(Z5a)는 상자 위치를 `GetPivot()`으로 읽는다**(`Workspace`의 `Cache` 태그 모델을 부팅 때 훑어 `CacheId`와 위치를 기록한다).
- **`PromptAttachment`**(`Chest`의 자식): 월드 위치 = `Lid`의 경계 상자 중심 + (0, 1.5, 0)(= 상자 바닥 + 3.4). 서버가 여기에 `ProximityPrompt`를 만든다. 키트에는 `ProximityPrompt`·스크립트·`Sound`·`Highlight`·`Decal`이 없다.
- **`Lid`**: 모델의 `WorldPivot` = 뒤쪽 경첩 선의 중앙 = 프레임의 (0, 1.5, −1.1), 방향은 `Chest`와 같다. 피벗의 X축이 경첩 축이고, **X축으로 −105도 돌리면 앞쪽이 위로 열린다**: `Lid:PivotTo(Lid:GetPivot() * CFrame.Angles(math.rad(-105), 0, 0))`. 열었을 때 뚜껑 가운데는 닫혔을 때보다 0.56 올라간다(`99_validate` ①이 네 상자 모두 확인).
- **`Glint1`·`Glint2`**: 뚜껑 경계 상자 중심 + (0, 3.0, 0)과 + (0.5, 3.8, 0)(월드 축 기준). Neon 0.6 정육면체이고 클라이언트(Z5a `ExploreController`)가 회전시킨다. 멀리서 상자 자리를 알리는 신호다.
- **`Deco1`~`Deco5`**: 연속 번호. `Deco1` 자물쇠 판, `Deco2`·`Deco3` 쇠띠, `Deco4` 밑동 테두리, `Deco5` 열쇠 구멍. 색은 상자마다 조금 다르다(팔레트 이름만 썼다): OakBack 나무 + 쇠띠 `Iron`, NorthEastLedge 갈색 + `Steel`, MidWestShoulder 어두운 나무 + `Gold` 쇠띠·`Red` 판, SpireBack `StoneDark` 몸통 + `Crystal` 쇠띠·`CrystalTip` 판.
- **물리**: `Chest`·`Lid`·`Glint`·`Deco`·바위는 모두 장식이다: `Anchored`, `CanCollide = false`, `CanQuery = false`, `CanTouch = false`, 태그 없음, `CastShadow = false`, 투명 0. 충돌과 `Ground` 태그는 턱과 디딤돌만 쓴다(`CanCollide = true`, `CanQuery = true`, 태그 `Ground` 하나. `Structure`가 아니다. 지면 광선과 사망 지점 부활이 `Ground`를 요구한다).
- **가림 바위**: `Secrets` 바로 아래의 `<CacheId>_Rocks`(OakBack 2, NorthEastLedge 1, MidWestShoulder 2, SpireBack 1). 블록 하나씩, 팔레트 절벽 색(입구 `CliffA/B`, 중층 `CliffMidA/B`, 심층 `CliffDeepB`), 조금 기울이고 바닥에서 0.35 묻었다. 장식이라 길을 막지 않고 프롬프트의 시선(`RequiresLineOfSight`는 `CanQuery` 파트만 본다)도 막지 않는다. Props·랜드마크·절벽 면과 겹치지 않는다(분리축 검사 0건. SpireBack의 바위는 첨탑 앞 광장 판 위에 선다).

## 3. 거리 기준과 재는 법 (W3-53, 디자인 A-02)

- '반경 3 안에 소품·랜드마크 0'은 상자 `Chest` 중심(과 디딤돌 중심)에서 `Props`·`Landmarks` 파트까지의 **3차원** 거리로 잰다. 블록·쐐기는 회전한 경계 상자(OBB), 공은 중심 거리 − 반지름, **원기둥은 회전을 반영한 월드 경계 상자로 근사한다**(`99_validate`의 `reach`). 제외는 `SpirePlaza`의 `Outer`·`Inner`뿐이다(SpireBack 자리가 그 위다, W2-33). 소품 반경 3에는 `Cliffs`(절벽 면·콜라이더·모자)가 들어가지 않는다 → 아래 6의 알려진 문제.
- 노드 거리(8 이상)와 길 중심선 거리(12 이상)는 수평(XZ)이다. 노드는 예비 포함 208개, 길은 `LAYOUT.Road`(`data/zone1_layout.luau`)다.
- 지금 값: 상자 4 + 디딤돌 4 = 8개 점의 소품·랜드마크 3차원 최솟값 5.99(`OakBack` ~ `GreatOak/RootStone2`, 검사 부품 636), 상자 4개의 노드 최솟값 23.5(`MidWestShoulder`), 길 최솟값 13.0(`SpireBack`). 절벽 콜라이더는 이 검사에 없고 위 표에 잰 값만 적었다.

## 4. 바위 턱과 디딤돌 (W3-53, 디자인 A-03)

`Secrets.NorthEastLedge_Steps` 폴더 안에 둔다.

| 이름 | 크기 | 중심 | 윗면 | 비고 |
|---|---|---|---|---|
| `Ledge` | 10 × 4.6 × 8 | (78, 2.7, −100) | **5.00** | 바닥(0.40)에서 선다. 색 `CliffA` |
| `Step1` | 3 × 1.0 × 3 | x 59 | 1.30 | 바닥 0.3까지 묻었다. 색 `StoneLight` |
| `Step2` | 3 × 2.0 × 3 | x 63 | 2.30 | z는 모두 −100 |
| `Step3` | 3 × 3.0 × 3 | x 67 | 3.30 | |
| `Step4` | 3 × 3.9 × 3 | x 71 | 4.20 | 턱 서쪽 모서리(x 73)와 0.5 |

- 윗면 높이 사슬(지면 0.40 → `Step1` → … → `Step4` → 턱 5.00): 0.90, 1.00, 1.00, 0.90, 0.80이라 한 칸 모두 3 이하이고(점프 실측 8.8) 오르막이다. 디딤돌 사이 간격은 1.0이다.
- **번호 읽는 법**: 브리프는 x를 '71·67·63·59'로 적었는데, 사슬(`Step1` → … → `Step4` → 턱)이 길(서쪽)에서 턱으로 오르려면 `Step1`이 가장 서쪽이고 `Step4`가 턱 곁이어야 한다. 그래서 `Step1`~`Step4`를 x 59·63·67·71(윗면 1.3·2.3·3.3·4.2)로 놓았다.
- 모두 `Anchored`, `CanCollide`, `CanQuery`, 태그 `Ground`. `Props/Tree_08`의 트렁크 중심 (62.4, −89.2)과 디딤돌 중심은 10.8 이상 떨어져 있고, 디딤돌 4개의 소품·랜드마크 3차원 거리는 6.54 ~ 8.66(`Tree_08`의 수관·잎)이라 반경 3 안에 소품이 없다. 디딤돌의 노드 거리는 21.8 이상이다. 턱은 점프 한 번에도 오를 수 있다(윗면 4.6 위 < 8.8). 디딤돌은 편의이고 의도로 받아들인다.

## 5. 부품 수와 예산

| 항목 | 값 |
|---|---|
| 상자 4개 | 40부품(상자마다 10: `Chest` 1, `Lid` 2, `Glint` 2, `Deco` 5) |
| 가림 바위 | 6 |
| 턱 1 + 디딤돌 4 | 5 |
| **합계** | **51**(허용 45~55). 인스턴스 69(Folder 6, Model 8, Attachment 4 포함) |
| Neon | 8(`Glint`). Zone1 전체 21 → 29(한도 120) |
| Zone1 정적 렌더 합계 | 1,176 → **1,227**(목표 1,300 아래, 한도 1,800). 투명 마커·벽 219는 그대로 |
| 상자 하나의 실제 부품 | `Chest` 1, `LidTop` 1, `LidRidge` 1, `Glint1`·`Glint2`, `Deco1`~`Deco5` |

## 6. 알려진 문제와 T18에 넘기는 것

1. **SpireBack 상자 뒤 오른쪽이 절벽 면 장식과 겹친다(PM 확인 필요)**. `Cliffs.Faces.F_13_4_1`(중심 (6.5, 7.0, −323), 13 × 11 × 8, 10도 돌림)의 앞 왼쪽 모서리가 (0.82, −317.93)에서 튀어나와 있어서, (0, −318)의 상자(x ±1.7, z −319.2 ~ −316.8)의 뒤 오른쪽 모퉁이(대략 가로 1.0 × 깊이 1.1)가 장식 안에 묻힌다. 소품·랜드마크가 아니라서 위 검사 ③은 통과하고, W3-50이 정한 (0, −318)을 그대로 지켰다. 눈으로는 '바위 틈에 박힌 상자'로 보인다. 겹침을 없애려면 상자를 x −2.5 안팎으로 옮기면 된다(그러면 길 13.2, 절벽 면과 1.6 이상 떨어진다). `Cliffs`는 T05 키트라 이번 작업에서 고치지 않았다.
2. 키오스크 벽은 `Base` 가장자리 8방향과 모서리 8곳에서 연속 점프 열 번씩 해도 벽 위·지붕 위에 올라서지 못해야 한다(Play 확인, T18). 계산상 지면에서 점프로 닿는 가장 높은 면은 `Gate/Tower_Base` 윗면 2.3 + 8.8 = 11.1이고 벽 윗면은 13.2다.
3. 상자 길 찾아가기(Play): `OakBack`·`MidWestShoulder`·`SpireBack`(새 좌표)까지 길에서 걸어가 닿는지, 카메라가 절벽에 끼지 않는지(SpireBack은 절벽 콜라이더 앞면 z −322까지 4.0), `SpireBack` 상자가 바깥 판(0.56)과 슬랩(0.40) 위에 떠 있거나 묻히지 않았는지. 상자는 보이지만 반응이 없다(Z5a 전).
4. `NorthEastLedge`: 디딤돌로 걸어 오르기와 점프 한 번으로 오르기, 오르내릴 때 `MOVE_*` 0, 턱 위에서 죽은 뒤 사망 지점 부활이 스폰으로 빠지지 않는다(턱·디딤돌은 `Ground`다).
5. Z5b 뒤 `BootCheck`의 CanQuery·RayGrid 행 PASS, 허용 목록 비교에서 `Workspace.Zone1.Secrets` 아래 DISABLED 개수가 키트 인스턴스 수(69 + Secrets 폴더 자신)와 같은지(FAIL로 세지 않고 개수를 적는다).
6. 만든 키트는 다시 돌려도 같은 결과다(`ARGS = { snap = true }`로 `Secrets` 해시 비교). 값과 서명은 `build/README.md` 웨이브 3 절에 있다.
