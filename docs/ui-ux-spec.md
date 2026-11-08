# SimpleMinerTycoon · 1주 차 UI/UX 스펙

| 항목 | 내용 |
|---|---|
| 버전 | v0.1 (2026-11-09) |
| 작성 | 디자인팀 · UI/UX 디자이너 |
| 읽는 사람 | 개발팀(클라이언트 컨트롤러), 디자인팀(UI 빌드 스크립트), PM(검수) |
| 단계 | 1주 차 프로토타입 → 게이트 '15분 테스트'(5명 중 이탈 0) |
| 기준 문서 | 기획안 v0.1 (`docs/SimpleMinerTycoon_기획안.md`), 결정 기록 (`docs/GAME_DESIGN.md`) |
| 상태 | 초안, PM 검수 전. 이 단계는 문서만 만들었고 Studio 변경과 커밋은 없다 |

이 문서만 보고 StarterGui를 만들 수 있게 썼다. 가격·데미지·용량·사거리 같은 숫자의 원본은 기획안과 `Config`이고, 이 문서는 **어떻게 보여 주고 어떻게 만지는가**만 정한다. 어트리뷰트·리모트 이름은 **제안**이며, 개발팀이 확정하면 7장을 같이 고친다.

## 목차

0. 한눈에 보기 (핵심 결정, 우선순위)
1. 범위와 원칙
2. 화면 규격 (기기, 안전 영역, UIScale, 엄지 구역, 입력 장치)
3. 비주얼 시스템 (색, 형태, 폰트, 아이콘, 모션, 사운드, 점검표)
4. HUD 배치 (폰 가로, PC, 겹침 검증)
5. 컴포넌트 상세 (코인, 가방, 채굴, 노드 HP, 가방 가득·안내, 판매, 상점, 목표, 설정, 공통)
6. GUI 계층과 소유자
7. 상태·원격 계약 (UI가 읽는 것)
8. Strings 표 (한국어, 영어)
9. 확장 훅 (2주 차 이후가 끼워지는 자리)
10. QA와 수용 기준
11. 구현 순서
12. 열린 질문
13. 변경 기록

---

## 0. 한눈에 보기

### 0.1 핵심 결정 9가지

| # | 결정 | 이유(한 줄) | 상세 |
|---|---|---|---|
| 1 | 화면은 **가로 전용**(`StarterGui.ScreenOrientation = LandscapeSensor`) | 왼손 이동·오른손 채굴 구조와 레이아웃 검증 범위를 하나로 줄인다 | §2.6 |
| 2 | 모바일 채굴은 **큰 채굴 버튼(오른쪽 엄지)**. '화면 아무 데나 홀드'는 채택하지 않는다 | 오른쪽 화면 드래그는 카메라 입력이라 홀드와 같은 손가락을 두고 싸운다 | §5.3 |
| 3 | 코인과 가방 바는 **상단 중앙 '상태 블록'** 한 곳에 모은다 | 채굴 중 시선이 머무는 중앙 위쪽이고 엄지·점프 버튼·채팅과 겹치지 않는다 | §4, §5.1~5.2 |
| 4 | 오른쪽 엄지 버튼 하나가 **맥락에 따라 채굴 ↔ 판매**로 바뀐다 | 같은 자리에서 캐고 팔고 한다. 이후 알 부화·수레 정산·포탈 이동도 같은 슬롯을 쓴다 | §5.3, §5.6 |
| 5 | '가방 가득'은 **배너 + 버튼 빨강 + 상인 안내(비콘·핀·가장자리 화살표)** 로 알린다 | 채굴이 멈추는 순간이 첫 15분 최대 이탈 지점이다 | §5.5 |
| 6 | 상점은 **HUD 상점 버튼으로 어디서나** 열고, 카드를 가로로 넘기며 **다음 업그레이드를 강조**한다 | 기획안의 '엄지가 닿는 곳의 상점 버튼', 늘 다음 목표가 보이는 구조 | §5.7 |
| 7 | 첫 15분은 **목표 9단계 트래커 + 안내 화살표**로 끌고 간다 | 기획안 0·1·2·8·15분 단계 중 1주 차에 있는 것 전부 | §5.8 |
| 8 | 크기는 전부 **dp 캔버스(UIScale) + 앵커/오프셋**. 폰은 높이 390dp, PC는 720dp 기준 | 기기마다 픽셀이 달라도 손가락 크기는 같다 | §2.3 |
| 9 | 아이콘은 **도형 조합(업로드 이미지 없음)**, 글꼴은 내장 폰트 + 한글 폴백, 이모지 금지 | 이미지 에셋 없이 지금 만들 수 있고 플랫폼마다 모양이 달라지지 않는다 | §3 |

### 0.2 우선순위

- **P0**: 15분 테스트 빌드에 반드시 들어간다
- **P1**: 권장. 일정이 되면 같이 넣는다
- **P2**: 자리(placeholder)만 만들고 동작은 이후

| 항목 | 우선순위 |
|---|---|
| 코인 카운터(카운트업) | P0 |
| 가방 바(4단계 색, 가득 상태), 이동 감속 표시 | P0 |
| 채굴 입력(PC 좌클릭, 터치 버튼, R2)과 ActionButton | P0 |
| 채굴 대상 선택과 노드 HP 바 | P0 |
| '가방 가득' 배너, 비콘·핀·가장자리 화살표 | P0 |
| 판매(맥락 버튼, 영수증, 카운트업) | P0 |
| 판매 때 날아가는 코인, 광석 칩 날리기, 한 방 연출, 타깃 링 | P1 |
| 상점(카드, 상태 6종, 다음 강조, 구매) | P0 |
| 목표 트래커와 첫 돌 안내 화살표 | P0 |
| 입력 힌트(첫 15초) | P0 |
| 설정(이펙트 줄이기 동작, 효과음, 언어, 길 안내) | P0 |
| 로딩 화면, 토스트 | P0 |
| 깊이 칩(입구·중층·심층) | P1 |
| 가방 60% 이상일 때 상인 방향 약한 화살표 | P1 |
| UI 크기, 채굴 버튼 크기 설정 | P1 |
| 왼손 모드, 배경음악, 이펙트 자동 제안 | P2 |

---

## 1. 범위와 원칙

### 1.1 1주 차에 있는 것과 없는 것

| 있음 (이 문서가 만든다) | 없음 (자리만 남긴다, 9장) |
|---|---|
| 존 1 홀드 채굴, kg 가방과 무게 감속 | 집, 훈련 기구, 근력·스피드 |
| 입구 상인 판매 | 펫, 펫 캠프, 광산 수레 |
| 곡괭이 1~2단계, 가방 1~3단계 상점 | 포탈 2~8, 존 기믹 |
| 첫 15분 목표(튜토리얼), 안내 화살표 | 환생(★), 끝없는 심연 |
| ProfileStore 저장에 필요한 로딩·에러 화면 | 가챠, 패스, 로벅스 상품, 정책 분기 |
| 설정(이펙트 줄이기 자리, 언어, 소리) | 일일·주간 퀘스트, 출석, 도감, 리더보드, 분석(스텁만) |

### 1.2 디자인 원칙 7개

1. **엄지 우선**: 오른손은 채굴, 왼손은 이동. 손이 닿는 곳에 버튼, 손이 가리는 곳엔 정보를 두지 않는다.
2. **3초 규칙**: 채굴하다 한 번 흘끗 봐서 '코인, 가방, 다음 할 일'을 읽을 수 있어야 한다.
3. **서버가 진실, UI는 보여 주기만**: 값은 서버 어트리뷰트에서 읽고, 표시용 계산은 `Config` 공식만 쓴다.
4. **한 번에 하나만 강조**: 동시에 맥동·번쩍이는 요소는 2개 이하. 우선순위는 ActionButton > 목표 트래커 > 상점 배지.
5. **카툰 일관성**: 같은 외곽선(Ink), 같은 립(바닥 두께), 같은 둥근 정도, 고채도. 월드의 툰 외곽선(검정)과 같은 언어를 쓴다.
6. **데이터로 늘어나는 UI**: 상점 탭, 사이드 메뉴 버튼, 목표, 토스트 종류는 표(데이터)에서 만든다. 기능이 늘면 데이터가 늘고 코드는 그대로다.
7. **줄이면 줄어든다**: 이펙트 줄이기를 켜도 정보는 그대로, 연출만 끈다.

### 1.3 디자인팀 롤 → 이 문서

| 롤(부서 이미지) | 이 문서에서 하는 일 |
|---|---|
| UI UX Pro Max (화면 설계: 레이아웃·여백·버튼 규격) | §2 화면 규격, §4 HUD 배치, §5 컴포넌트 치수 |
| Taste (취향 교정: 어색한 AI 티 보정) | §3.8 취향 점검표 |
| Frontend Design (실제 작동하는 화면) | §6 계층·소유자. Roblox에서는 StarterGui 인스턴스와 LocalScript가 이 역할 |
| Transitions (모션: 부드러운 전환) | §3.6 모션 토큰, §5 각 컴포넌트 연출 |
| Web Artifacts (바로 눌러보는 시안) | 이번 범위 밖. ASCII 배치도로 대신하고, HTML 시안은 §12에서 제안 |
| Brand Guidelines (색·글꼴·로고 고정) | §3.1~3.5, §3.9 |

### 1.4 읽는 법

- **dp**: 캔버스 단위. `UIScale = 1.0`일 때 1dp = 1px. 실제 크기는 UIScale이 곱해진다.
- **P0/P1/P2**: 0.2 표 참고.
- **제안**: 이 문서가 임시로 정한 이름. 개발팀 확정 전까지만 유효.
- 코드 조각은 Luau이고 의사코드 수준이다. 그대로 복붙하라는 뜻이 아니라 동작을 정확히 말하기 위한 것이다.

---

## 2. 화면 규격

### 2.1 기준 기기와 캔버스

| 분류 | 예 | 뷰포트 | 입력 | UIScale `s` | 캔버스(dp, 추정) |
|---|---|---|---|---|---|
| 폰 가로 기준 | iPhone 14 | 844×390 | 터치 | 1.00 | 약 750×333 |
| 폰 가로 최소 | 16:9 안드로이드 | 640×360 | 터치 | 0.92 | 약 693×351 |
| 폰 가로 와이드 | 21:9 폰 | 약 960×390 | 터치 | 1.00 | 약 870×340 |
| 태블릿 가로 | iPad | 1024×768 | 터치 | 1.50(상한) | 약 683×469 |
| PC | 1080p, 720p | 1920×1080, 1280×720 | 마우스+키보드 | 1.50, 1.00 | 약 1280×684 |
| 게임패드 | PC에 연결한 패드 | PC와 같음 | 패드 | PC와 같음 | 콘솔(텐푸트)은 1주 차 대상 아님 |

- 캔버스 크기는 안전 영역(상단바·노치·홈 표시줄 제외)을 `s`로 나눈 **추정치**다. 상단바 약 36px, 하단 21px, 노치 좌우 47px를 가정했다. 실기 값은 §10에서 확인한다.
- **설계 최소 캔버스 680×320dp**: 이 크기에서 상시 요소끼리 겹치면 안 된다(§4.3에서 검증).
- 모바일 뷰포트 높이는 기기마다 다르게 보고될 수 있다(점 단위 또는 환산 픽셀). 그래서 `s`를 높이에 비례시키고, 틀렸을 때를 위해 설정에 'UI 크기'를 둔다(P1).

### 2.2 안전 영역과 Roblox 기본 UI 자리

- 모든 HUD용 ScreenGui는 `ScreenInsets = CoreUISafeInsets`(기본값). 상단바와 노치를 피한다. 전체를 덮는 딤(`ModalDim`)과 로딩만 `None`.
- `IgnoreGuiInset`은 건드리지 않는다(인셋은 `ScreenInsets`로만 다룬다).
- Roblox가 쓰는 자리는 건드리지 않고 피한다. 공식 가이드도 같은 방향이다(기본 모바일 조작이 왼쪽·오른쪽 아래 모서리를 쓰니 점프 버튼 기준으로 버튼을 둔다).

| 자리 | 누가 쓰나 | 우리 대응 |
|---|---|---|
| 맨 위 띠 | Roblox 상단바(메뉴, 채팅 아이콘) | 안전 영역이 이미 피한다 |
| 왼쪽 위 약 30%×25% | 채팅창(크기는 실기 확인 필요) | HUD를 두지 않는다. 목표 카드는 그 아래 y=28%부터 |
| 왼쪽 아래 40%×아래 2/3 (가정) | 모바일 이동 스틱(터치 시작점에 나타나는 동적 스틱) | 누르는 UI 금지. 누르지 않는 UI만 허용(`Active=false`) |
| 오른쪽 아래 | 점프 버튼(작은 화면 70px, 큰 화면 120px. 가정) | 채굴 버튼·사이드 메뉴를 **점프 버튼 기준으로 상대 배치**(§2.4) |
| 오른쪽 위(PC) | 플레이어 목록 | 사이드 메뉴를 세로 중앙으로 내려 피한다 |
| 아래 중앙(PC) | 기본 백팩 핫바 | `SetCoreGuiEnabled(Backpack, false)` |
| 체력바 | 기본 Health | `SetCoreGuiEnabled(Health, false)` (전투가 없다) |

- 이동 스틱 방식은 플레이어 설정(기본: 동적 스틱)을 존중한다. 어느 방식이든 왼쪽 아래 40%를 비워 두면 안전하다.
- 플레이어 목록과 채팅은 켜 둔다(이후 리더보드의 '환생' 칸과 ★ 채팅 태그가 여기에 붙는다).

### 2.3 dp 캔버스와 UIScale

규칙:

1. 모든 ScreenGui는 `Canvas`(Frame) 하나만 직접 자식으로 두고, 모든 UI는 그 안에 만든다. `Canvas` 안에 `UIScale`(이름 `Scale`)을 둔다.
2. `Canvas.Size = UDim2.fromScale(1/s, 1/s)`, `Scale.Scale = s`. 곱하면 정확히 화면 크기가 되고, 안쪽 오프셋은 dp가 된다.
3. 캔버스 안에서 **위치는 앵커 + 스케일 + 오프셋**, **크기는 대부분 오프셋(dp)**. 가로로 꽉 채우는 줄만 `UDim2.new(1, -2*pad, 0, h)`.
4. 정사각형·원은 `UIAspectRatioConstraint(AspectRatio = 1)`을 같이 단다(버튼, 아이콘, 배지).
5. `UISizeConstraint`는 캔버스 안에서 쓰지 않는다. UIScale과 함께일 때 최소·최대가 dp인지 px인지 문서에 적혀 있지 않다. 상한·하한은 `UIScaler`와 아래 `Fit`으로 처리한다. 예외: `UITextSizeConstraint`(`MinTextSize = 12`).
6. **UIScale이 달린 프레임 자신의 Size에 스케일 값을 넣으면 부모를 넘친다**(그 프레임 자신이 s배가 된다). `Canvas`만 `1/s`로 상쇄하는 예외다. 자식의 스케일 값은 부모 크기에 비례할 뿐이라 안전하다.
7. 모달 패널(상점, 설정)은 고정 dp 크기로 만들고 패널 안에 `Fit`(UIScale)을 둔다. `Fit = min(1, (캔버스폭−16)/패널폭, (캔버스높이−16)/패널높이)`.
8. `TextScaled`는 쓰지 않는다(레이아웃이 흔들린다). 고정 `TextSize`(dp)와 `TextTruncate`를 쓴다.
9. UIScale은 자식의 `UIStroke` 두께와 `UICorner` 반지름도 같이 키운다(공식 설명). 외곽선 3dp는 어떤 `s`에서도 같은 비율이다.

```lua
-- ReplicatedStorage/UI/UIScaler.luau (제안)
local function computeScale(viewportY: number, inputMode: string, userScale: number): number
	local s
	if inputMode == "Touch" then
		s = math.clamp(viewportY / 390, 0.85, 1.5)   -- 폰 가로 390dp 기준. 태블릿은 1.5 상한
	else
		s = math.clamp(viewportY / 720, 0.75, 1.75)  -- PC 720dp 기준
	end
	return s * userScale                              -- userScale: 설정의 'UI 크기'(0.9 / 1.0 / 1.15)
end

function UIScaler.refresh()                           -- 호출 시점: 등록 직후, ViewportSize 변경, 입력 모드 변경, 설정 변경
	local s = computeScale(workspace.CurrentCamera.ViewportSize.Y, UIState.inputMode, UIState.userScale)
	for canvas, uiScale in canvases do
		uiScale.Scale = s
		canvas.Size = UDim2.fromScale(1 / s, 1 / s)
	end
end
```

### 2.4 엄지 구역과 터치 타깃

| 구역 | 범위(폰 가로) | 용도 |
|---|---|---|
| 왼 엄지(이동) | x 0~40%, y 33~100% | 비운다. 이동 스틱이 생기는 곳 |
| 오른 엄지(행동) | 오른쪽 아래 모서리에서 반경 약 200dp | ActionButton, 상점·설정 버튼 |
| 카메라 드래그 | 오른쪽 약 60%의 비어 있는 화면 | HUD는 `Active=false`로 두어 드래그를 막지 않는다 |
| 시선(위쪽 중앙) | 상태 블록 | 코인, 가방 |

터치 타깃 규격(dp):

| 종류 | 크기 | 비고 |
|---|---|---|
| 최소 터치 영역 | 44×44 | **시각 크기가 아니라 히트 영역 기준**이다 |
| 일반 버튼 | 56×62(아이콘 + 라벨) | 상점, 설정 |
| 주요 버튼 | 높이 44 이상 | 카드의 구매 버튼, 탭 버튼(56) 등 |
| 채굴 버튼 | 지름 104, **히트 영역 128** | 버튼 밖으로 손가락이 밀려도 홀드는 유지 |
| 인접 버튼 간격 | 8 이상 | 히트 영역끼리 겹치지 않게 |

- 시각이 44dp보다 작은 컨트롤(닫기 X 36, 체브론 28, 트래커 칩 28)은 투명 `HitArea` 버튼으로 터치 영역을 44×44 이상으로 넓힌다. 토글·분할 컨트롤은 행 전체(높이 48)가 히트 영역이다.

**점프 버튼 기준 상대 배치 (터치 전용, `TouchLayout`)**

- Roblox 기본 점프 버튼을 `PlayerGui:FindFirstChild("JumpButton", true)`로 찾는다. 늦게 생길 수 있으니 `DescendantAdded`로 기다리고, 찾기 전에는 대체 상수(작은 화면 70px·오른쪽 95px·아래 90px, 큰 화면 120px·170px·210px)로 놓았다가 찾으면 다시 놓는다.
- 점프 버튼의 `AbsolutePosition/AbsoluteSize`와 캔버스 `AbsolutePosition`의 차이를 `s`로 나눠 캔버스 dp로 바꾼다(두 ScreenGui의 좌표 기준이 다르면 실기에서 확인).
- **ActionButton**: 중심 x = 점프 왼쪽 − 12 − 52, 아래 가장자리 = 점프 아래 가장자리 − 6.
- **SideMenu**: 오른쪽 12dp, 아래 가장자리 = 점프 위쪽 − 16. 상점이 아래, 설정이 위.
- 같은 규칙으로 태블릿·와이드 폰에서도 점프 버튼과 같은 간격을 유지한다.

```lua
-- TouchLayout.refresh() (의사코드). 모든 값은 캔버스 dp
local jump = playerGui:FindFirstChild("JumpButton", true)
local jp, js                                              -- 점프 버튼 좌상단 위치, 크기
if jump then
	jp = (jump.AbsolutePosition - canvas.AbsolutePosition) / s
	js = jump.AbsoluteSize / s
else                                                      -- 못 찾았을 때 대체 상수
	local big = math.min(viewport.X, viewport.Y) >= 500     -- 기본 조작의 '큰 화면' 기준(가정, §10.5)
	local size = if big then 120 else 70
	local offR = if big then 170 else 95
	local offB = if big then 210 else 90
	js = Vector2.new(size, size) / s
	jp = Vector2.new(canvasW - offR / s, canvasH - offB / s)
end
ActionButton.Position = UDim2.fromOffset(jp.X - 12 - 52, jp.Y + js.Y - 6 - 52)   -- AnchorPoint (0.5, 0.5)
SideMenu.Position     = UDim2.new(1, -12, 0, jp.Y - 16)                          -- AnchorPoint (1, 1)
```

### 2.5 입력 장치별 변형

`UIState.inputMode`는 `UserInputService.LastInputType`으로 정한다(터치 → `Touch`, 게임패드 → `Gamepad`, 마우스·키보드 → `MouseKeyboard`). 하이브리드 기기는 마지막에 쓴 입력이 이긴다.

| 항목 | 터치 | 마우스+키보드 | 게임패드 |
|---|---|---|---|
| 채굴 | ActionButton 누르고 있기 | 마우스 **왼쪽 버튼 누르고 있기**(UI 위가 아닐 때) | **R2** 누르고 있기 |
| 판매·상호작용 | ActionButton(판매 모드) 탭 | **E** | **X** |
| 상점 열기 | 상점 버튼 | 상점 버튼 클릭, **B** | **Y** |
| 닫기 | X 버튼, 바깥 탭 | X 버튼, 바깥 클릭, **B** | **B** |
| 안내 문구 | 버튼 위 말풍선 | 하단 키캡 칩 | 하단 버튼 글리프 칩 |
| ActionButton | 보임 | 숨김 | 숨김 |
| SideMenu 위치 | 점프 버튼 위 | 세로 중앙 | 세로 중앙 |
| 호버·선택 | 없음 | 확대 1.04, 밝기 +8% | 금색 선택 테두리(`SelectionImageObject`) |

- 키보드 홀드로 채굴하지 않는다(기획안: 모바일 중심, 키보드 홀드 불사용).
- `B`는 모달이 열려 있으면 그 모달을 닫고, 없으면 상점을 연다(`ModalManager`가 처리).
- 게임패드는 상점·설정 안에서 `GuiService.AutoSelectGuiEnabled`로 십자키·스틱 선택 이동을 쓴다. 카드와 버튼은 `Selectable = true`.

### 2.6 방향과 Roblox 기본 UI 설정

- `StarterGui.ScreenOrientation = LandscapeSensor`로 고정한다(제안). 세로로 열려도 앵커 배치라 깨지지는 않지만 검증 대상이 아니다.
- 시작할 때 한 번 `pcall`로 감싸서 실행한다: `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)`, `...Health, false`. 플레이어 목록·채팅·이모트는 기본 그대로.
- 곡괭이를 `Tool`로 만든다면 `ManualActivationOnly = true`로 두어 기본 클릭·탭 활성화가 우리 입력과 겹치지 않게 한다.

---

## 3. 비주얼 시스템

월드는 '각진 로우폴리 지형 + 둥근 카툰 캐릭터·이펙트, 검정 툰 외곽선(`Highlight`), 고채도 팔레트'다. UI는 카툰 쪽에 선다: **둥근 판, 굵은 Ink 외곽선, 바닥 립, 고대비**. 월드 값 몇 개를 UI 색에 그대로 가져와 이어 붙인다(잔디 `#5FCD55` = Green, 크리스탈 `#28D7FF` = Sky).

### 3.1 색

```lua
-- ReplicatedStorage/UI/Theme.luau (제안). 색은 여기서만 정의하고, 다른 곳은 이름으로만 쓴다.
local C = Color3.fromHex
Theme.Colors = {
	Ink = C("#1B1633"),    InkSoft = C("#3A3360"),   White = C("#FFFFFF"),
	Navy = C("#262B52"),   NavyDeep = C("#181B38"),  Slate = C("#8D93C4"),
	Cream = C("#FFF4DC"),  CreamDeep = C("#F0D9A6"),
	Gold = C("#FFC62E"),   GoldDeep = C("#D99100"),
	Orange = C("#FF8A1F"), OrangeDeep = C("#C9560A"),
	Green = C("#5FCD55"),  GreenDeep = C("#2E9A3A"), GreenInk = C("#1F7A2E"),
	Red = C("#FF4F63"),    RedDeep = C("#BF2840"),  RedLight = C("#FF9AA5"),
	Sky = C("#28D7FF"),    SkyDeep = C("#1596C9"),
	Purple = C("#9A6BFF"), PurpleDeep = C("#6538C9"),
	Gray = C("#A5A3C4"),   GrayDeep = C("#6D6A93"),
	Brown = C("#A86A32"),  BrownDeep = C("#6E4220"),
}
Theme.Rarity = {  -- 일반 고급 희귀 영웅 전설 신화 비밀 (광석 등급 3개는 앞 3개, 펫 7등급이 이후 같은 사다리를 쓴다)
	Common = C("#D9D7EA"), Uncommon = C("#5FCD55"), Rare = C("#4DA3FF"), Epic = C("#A06BFF"),
	Legendary = C("#FFB02E"), Mythic = C("#FF4FA3"), Secret = C("#2EE6D6"),
}
Theme.Star = { Bronze = C("#CD7F32"), Gold = C("#F5C518"), Purple = C("#B388FF") }  -- CEO 초안(RebirthChatTag)과 같은 값
```

| 토큰 | 용도 (한 색은 한 뜻) |
|---|---|
| `Ink` | 모든 외곽선, 밝은 판 위의 글자, 글자 외곽선 |
| `InkSoft` | 어두운 판 안의 구분선 |
| `Navy` / `NavyDeep` | HUD 판(코인, 가방, 칩, 토스트) / 판의 립, 바 트랙(오목한 곳) |
| `Slate` | 어두운 판 위 보조 글자 |
| `Cream` / `CreamDeep` | 모달(상점·설정) 바탕 / 모달 립, 카드 미리보기 바탕, 구분선 |
| `Gold` | **돈과 '다음'**: 코인, 가격, 다음 업그레이드 테두리, 보상 |
| `Orange` | **채굴 행동**: ActionButton(채굴), 힌트 |
| `Green` | **성공·구매·여유**: 구매 버튼, 가방 여유, 완료 체크, 판매 모드 |
| `Red` / `RedLight` | **가득·경고·실패·HP**: 가방 가득, HP 바, 에러 토스트, 닫기 / HP 바 Trail(방금 깎인 부분) |
| `Sky` | **정보**: 정보 칩, 안내 보조색 |
| `Purple` | 잠금·준비 중·이후 시스템(포탈 등) |
| `Gray` | 비활성 판 |
| `Brown` | 가방·곡괭이 손잡이 아이콘 |
| `GreenInk` | 밝은 판 위의 '+9' 같은 녹색 글자 |

대비(WCAG 대비비를 계산한 값)와 규칙:

| 조합 | 대비 | 규칙 |
|---|---|---|
| White / Gold / Slate on Navy | 13.6 / 8.6 / 4.6 | 어두운 판 위 글자는 White·Gold, 보조는 Slate |
| Ink / GreenInk / RedDeep on Cream | 15.9 / 5.0 / 5.4 | 밝은 판 위 글자는 Ink, 증가는 GreenInk, 부족은 RedDeep |
| Ink on Gold / Green / Orange / Sky / Red | 11.1 / 8.6 / 7.4 / 10.1 / 5.4 | 노랑·초록·주황·하늘·빨강 면 위 글자는 Ink |
| White on Red / Orange / Green | 3.2 / 2.4 / 2.0 | 흰 글자는 Ink 외곽선 2dp 필수(Red·Orange 위). 초록 면 위 흰 글자는 금지 |
| 희귀도 색 | Ink on 칩 5.0~12.3 | **칩 바탕 = 희귀도 색, 글자 = Ink**. 희귀도 색을 어두운 판 위 글자색으로 쓰지 않는다(영웅 보라는 3.9:1) |

- 색만으로 상태를 알리지 않는다. 가방 바는 색 + 라벨('가득!') + 아이콘 흔들림, 카드는 색 + 문구('사용 중', '잠김')를 같이 쓴다.

### 3.2 형태 토큰

| 토큰 | 값 | 쓰는 곳 |
|---|---|---|
| 외곽선 `Plate` | 3dp, Ink, `LineJoinMode = Round`, `ApplyStrokeMode = Border` | 판, 카드, 버튼, 알약 |
| 외곽선 `Chip` | 2dp | 칩, 작은 배지, 바 트랙 |
| 글자 외곽선 | 2dp(큰 숫자 2.5), `ApplyStrokeMode = Contextual` | 색 면 위의 글자 |
| 모서리 | 판 16, 카드 14, 버튼 12, 칩 8, 알약·바·원은 최대(`UDim.new(0.5, 0)`) | |
| 립 | 바닥 5dp | 모든 판·버튼 |
| 눌림 | 면 3dp 아래로, 립 2dp | 버튼 |
| 그림자 | **쓰지 않는다**. 깊이는 립(바닥 5dp)과 모달 딤으로 낸다 | 오프셋 그림자 프레임은 z순서·레이아웃 문제를 만들고 Roblox UI에 기본 그림자가 없다 |
| 강조 링 `Halo` | 카드보다 사방 4dp 큰 투명 Frame + `UICorner`(반지름 +4) + `UIStroke` Gold 3dp | 다음 업그레이드 카드. 자식이라 레이아웃에 영향이 없다 |
| 딤 | Ink, 투명 0.45 | 모달 뒤 |
| 기울임 | −2°~−4° | 리본·스탬프 한두 곳만 |
| 간격 | 4dp 격자(4/8/12/16/24), 아이콘과 글자 6 | |

### 3.3 Plate 레시피

모든 판·버튼·칩은 같은 구조(`Plate`)로 만든다.

```
<Name> (Frame)        ← 바닥. BackgroundColor3 = <색>Deep, Size = 지정, UICorner(r), UIStroke(Ink, 3, Border, Round)
 └─ Face (Frame)      BackgroundColor3 = <색>, Position = (0,0,0,0), Size = UDim2.new(1,0,1,-5), UICorner(r)
     ├─ Gloss (Frame, 선택)  위쪽 40%, White, 투명 0.8, UICorner — 바·버튼 윗면 광택
     └─ (내용)
```

- `Face`에는 외곽선이 없다. 바닥의 외곽선이 전체를 감싸고, 면 아래 5dp로 바닥 색(립)이 비친다.
- 눌림: `Face.Position = (0,0,0,3)`, `Face.Size = (1,0,1,-8)`.
- 색 조합: Navy(HUD) · Cream(모달) · Gold(상점 버튼, 보상 칩) · Orange(채굴) · Green(구매·판매) · Red(가득, 닫기) · Gray(비활성).
- HUD 판은 **불투명**(투명도 0)이다. 카툰 스티커 느낌과 가독성을 위해서고, 대신 작게 유지해 시야를 가리지 않는다.
- 바: `Track` = NavyDeep + Ink 2dp 외곽선 + 최대 모서리, `Fill` = 상태색 + 최대 모서리 + `Gloss`.

### 3.4 폰트

| 토큰 | 정의 (Luau) | 쓰는 곳 |
|---|---|---|
| `Display` | `Font.fromEnum(Enum.Font.FredokaOne)` | **숫자·영문 전용**: 코인 금액, kg, 데미지, 가격 |
| `Bold` | `Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)` | 라벨, 버튼, 제목, 한글이 섞인 모든 글 |
| `Body` | `Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular)` | 설명, 스탯 |

- `Bold`/`Body`는 아트팀 월드 라벨(ArtReference)이 이미 쓰는 GothamSSm Bold/Regular와 같다.
- **한글**: 위 폰트들에는 한글 글리프가 없으니 Roblox 폴백 폰트로 그려진다. 한글은 Regular/Bold 두 단계로만 보고, 굵은 느낌은 **글자 외곽선(Ink 2dp)** 으로 보강한다. 그래서 한글 제목에는 `Display`를 쓰지 않는다(숫자만 둥근 폰트가 되는 어색함 방지).
- 폴백의 실제 굵기와 모양은 **Studio와 실기에서 확인 필요**(§10). 공개된 DevForum 사례에서 폴백 CJK 폰트가 로케일에 따라 바뀐다고 하니, 한글에 영향이 작을 것으로 보지만 한국어·영어 로케일 둘 다 확인한다. 어색하면 한글 디스플레이 폰트 업로드를 검토한다(§12). 토큰 한 줄만 바꾸면 전체가 바뀌게 만든다.
- 금지: `Enum.Font.Legacy`, `TextScaled`, 이모지. 모든 TextLabel은 `FontFace`로 지정하고 `AutoLocalize = false`(번역은 `Strings`가 한다).

| 타입 스케일 | 크기(dp) | 폰트 | 용도 |
|---|---|---|---|
| Hero | 32 | Bold + 외곽선 2.5 | 배너 제목 '가방 가득!' |
| Number | 24 | Display | 코인 금액 |
| Title | 20 | Bold | 모달 제목 |
| Label | 16 | Bold | 버튼, 카드 이름, 목표 문구 |
| Body | 14 | Body | 설명, 스탯 |
| Caption | 12 | Body 또는 Bold | 칩, 단위, 보조. **최소 12** |

- 이름·제목은 `TextTruncate = AtEnd`, 설명은 `TextWrapped = true`. 줄 간격 1.0~1.1.
- 영어는 한국어보다 길다. 라벨 폭은 영어 기준 +30% 여유를 둔다.

**숫자 서식 (`Format` 모듈)** — 기획안의 '2,100', '11K', '2.9M' 표기와 같은 규칙이다.

| 함수 | 규칙 | 예 |
|---|---|---|
| `coins(n)` | 10,000 미만은 천 단위 쉼표, 이상은 K·M·B·T로 유효숫자 3자리까지, 끝 0 제거 | 15 → `15`, 2100 → `2,100`, 11000 → `11K`, 2900000 → `2.9M`, 12345678 → `12.3M`, 1e9 → `1B` |
| `kg(x)` | 소수 1자리 반올림, `.0` 제거 | 7.2 → `7.2`, 10 → `10` |
| `pct(x)` | 정수 반올림 | 0.237 → `24` |
| `interval(s)` | 소수 2자리 | `0.48` |
| `dps(x)` | 정수 반올림, 10,000 이상은 `coins` 규칙 | `17`, `1,026`, `16K` |
| `meters(studs)` | `round(studs × 0.28)` + `m` | 300 → `84m` |

### 3.5 아이콘 킷 v0

이번 주는 **업로드 이미지 없이** Frame·UIStroke·UICorner·회전한 Frame으로 만든다(`IconKit.build(name, sizeDp)`가 정사각 컨테이너를 돌려준다). 이모지는 플랫폼마다 모양이 달라 쓰지 않는다. ▲ ✓ ✕ 같은 글리프도 기기별 폰트를 확인하기 전이라 도형으로 만든다(★ 환생 표시만 CEO 초안이 이미 쓰는 글리프다). 이후 이미지 에셋이 생기면 `IconKit` 안쪽만 `ImageLabel`로 바꾼다.

| 아이콘 | 레시피 |
|---|---|
| `Coin` | 원 Gold + Ink 2dp 외곽선, 안쪽 원(70%) GoldDeep 링 2dp, 왼쪽 위 하이라이트(White 투명 0.4) |
| `Bag` | 몸통 둥근 사각 Brown + Ink 외곽선, 덮개 BrownDeep 띠(위 30%), 끈 고리(테두리만 있는 작은 둥근 사각) |
| `Pickaxe` | 손잡이(45° 회전한 가는 둥근 사각, Brown) + 머리(회전한 둥근 사각 둘로 만든 호, Gray). 이것은 폴백이고, 상점과 큰 아이콘은 `ViewportFrame`에 실제 곡괭이 모델을 쓴다(권장) |
| `Shop` | 차양(Red/White 줄무늬 4칸), 몸통(Cream, Ink 외곽선), 문 |
| `Gear` | 원(Gray) + 0/45/90/135° 회전한 둥근 사각 4개를 뒤에 겹쳐 톱니, 가운데 구멍(Navy) |
| `Lock` | 몸통(둥근 사각, Gray) + 걸쇠(테두리만 있는 둥근 사각) |
| `Check` | 가는 둥근 사각 둘을 V자로 회전(Green, Ink 외곽선) |
| `Close` | 가는 둥근 사각 둘을 ±45°로 교차(White), Red 판 위 |
| `Pin` | 원(Gold) + 45° 회전한 정사각(뾰족한 쪽 = 가리키는 방향), Ink 외곽선. 안내 핀과 가장자리 화살표가 같이 쓴다 |
| `OreChip` | 45° 회전한 작은 정사각(광석 색), Ink 2dp |
| `Spark` | 겹친 정사각 둘(0°, 45°) Gold. '한 방' 연출 |

3D가 필요한 곳(상점 카드 미리보기, 채굴 버튼 아이콘)은 `ViewportFrame` + 게임용 모델을 쓴다. 모델은 곡괭이 2종, 가방 3종이고 아트팀이 만든다(§12). 동시에 보이는 `ViewportFrame`은 4개 이하.

### 3.6 모션 토큰 (Transitions)

| 이름 | 값 | 쓰는 곳 |
|---|---|---|
| `Tap` | 눌림: 면 3dp↓ + 스케일 0.96, 0.06초 Quad Out / 뗌: 0.12초 Back Out | 모든 버튼 |
| `Hover` | 스케일 1.04, 0.1초 | PC 버튼 |
| `PopIn` | 스케일 0.85→1, 투명 1→0, 0.22초 Back Out | 모달, 영수증, 배너 |
| `PopOut` | 스케일 1→0.92, 투명 0→1, 0.14초 Quad In | 모달 닫기 |
| `SlideDown` | y −24dp→0 + 페이드, 0.25초 Quart Out / 퇴장 0.2초 Quad In | 토스트 |
| `Bump` | 스케일 1→1.14→1, 0.18초 | 코인 증가, 가방 아이콘 |
| `Shake` | x ±6dp 4번(0.04초씩) 또는 회전 ±6° | 부족, 가득, 실패 |
| `CountUp` | 길이 = `clamp(0.35 + 0.12 × log10(차이+1), 0.35, 1.0)`초, Quad Out | 코인 표시값 |
| `Pulse` | 스케일 1→1.06→1, 1.0초 Sine InOut | 주목 요소 |
| `Float` | 위로 28dp, 0.7초 Quad Out, 마지막 0.25초 페이드 | 떠오르는 숫자 |
| `BarFill` | 0.15초 Quad Out | 가방·HP 바 |
| 모달 | 딤 페이드 0.15초(투명 1→0.55) + 패널 `PopIn` | 상점, 설정 |

- **동시 맥동은 2개 이하**(ActionButton > 트래커 > 상점 배지). 반복 `Pulse`는 3번 뒤 멈추고 정적 강조로 남긴다.
- 같은 속성의 Tween은 겹치지 않는다. 새로 만들기 전에 이전 것을 `Cancel`한다.
- 이펙트 줄이기(LowFx)를 켜면 모든 시간 ×0.5, `Shake`·`Pulse`·날아가는 요소를 뺀다(§5.9 표).

### 3.7 사운드 큐

UI 코드는 `Sfx.play(key)`만 부른다. 에셋 ID는 `Sfx` 표 한 곳에 둔다(미정이면 Roblox 기본 `rbxasset://sounds/` 임시음 허용). 같은 키는 60ms 안에 중복 재생하지 않고, 피치를 ±5% 흔든다.

| 키 | 언제 | 비고 |
|---|---|---|
| `ui_click` | 일반 버튼 | |
| `ui_open` / `ui_close` | 모달 열기·닫기 | |
| `ui_buy` | 구매 성공 | 밝은 '딩' |
| `ui_deny` | 코인 부족, 실패, 빈 가방 판매 | 낮은 '뚝' |
| `ui_tick` | 코인 카운트업·코인 도착 | 초당 8번까지 |
| `sell_cha` | 판매 성공 | '찰칵' |
| `bag_full` | 가방 가득 | |
| `bag_add` | 광석이 가방에 들어옴 | 작게 |
| `goal_done` | 목표 달성 | 짧은 팡파르 |
| `swing` `hit` `break` `break_one` | 채굴 연출(개발·아트) | `break_one`은 '한 방 컷'을 강조하는 소리(기획안 요구) |

### 3.8 취향 점검표 (Taste)

만든 뒤 하나씩 확인한다.

1. 눈길을 끄는 움직임이 동시에 2개 이하인가.
2. 도형 외곽선은 3dp / 2dp 두 종류, 색은 Ink 하나뿐인가(글자 외곽선만 2dp, 큰 제목은 2.5dp).
3. 강조색을 용도대로만 썼는가(Gold=돈·다음, Green=성공, Red=가득·경고, Orange=채굴, Sky=정보).
4. 크기 위계가 보이는가(숫자 크게, 라벨 작게, 최소 12dp).
5. 기본 회색 사각형, Legacy 폰트, 이모지가 남아 있지 않은가.
6. 4dp 격자에 맞고 좌우 여백이 같은가. 아이콘과 글자 사이는 6dp인가.
7. 글로우·그라데이션은 의미가 있는 곳(다음 업그레이드, 가득)에만 썼는가.
8. 문구는 '~요' 체이고 느낌표는 하나 이하인가. 숫자는 `Format`만 썼는가.
9. 똑같은 둥근 사각이 격자로 반복되기만 하지 않는가. 리본, 립, 살짝 기울인 스탬프 같은 손맛이 한두 군데 있는가.

### 3.9 워드마크 (로고 규칙)

- 1주 차 로고는 이미지 없이 **텍스트 워드마크**다. 위 줄 `SIMPLE MINER`(White, Display 44, Ink 외곽선 4), 아래 줄 `TYCOON`(Gold, Display 56, Ink 외곽선 5), 전체 −3° 기울임. 로딩 화면에서만 쓴다.
- 한글 이름 '심플 마이너 타이쿤'은 워드마크 아래 Caption(Slate)으로 작게 둔다.

---

## 4. HUD 배치

모든 좌표는 **캔버스 dp**(§2.3)이고 앵커가 가리키는 모서리 기준이다. 위쪽은 '보는 곳'(코인, 가방), 오른쪽 아래는 '누르는 곳'(채굴, 상점), 왼쪽 아래는 '이동하는 곳'(비움)이다.

### 4.1 폰 가로 (터치)

기준 폰 캔버스 750×333dp. 박스 이름은 인스턴스 이름이고 `.`은 Roblox 이동 스틱 구역, `:`은 채팅창 구역(가정)이다. ActionButton은 실제로는 원형이다.

```
+----------------------------------------------------------------------------------------------------+
|:  :  :  :  :  :  :  :  :  :                                                                        |
|  :  :  :  :  :  :  :  :  :  :     +----------------------------+                                   |
| :  :  :  :  :  :  :  :  :  :      |          CoinPill          |                                   |
|:  :  :  :  :  :  :  :  :  :       +----------------------------+                                   |
|  :  :  :  :  :  :  :  :  :  :                                                                      |
| :  :  :  :  :  :  :  :  :  :      +-----------BagBar-----------+                                   |
|:  :  :  :  :  :  :  :  :  :       +----------------------------+                                   |
|                                                                                                    |
|  +-------------------------+            +----SlowChip----+                                +-----+  |
|. |                         | .     .    +----------------+                                |     |  |
|  |                         |     .                                                        |Gear |  |
|  |                         |   .     .                                                    |     |  |
|. |      ObjectiveCard      | .     .                                 +---------------+    +-----+  |
|  |                         |     .                                   |   TouchHint   |    |     |  |
|  |                         |   .     .                               +---------------+    +-----+  |
|. |                         | .     .                                                      |     |  |
|  +-------------------------+     .                                                        |Shop |  |
|  .     .     .     .     .     .     .                                 +------------+     |     |  |
|.     .     .     .     .     .     .                                   |            |     +-----+  |
|    .     .     .     .     .     .                                     |            |              |
|  .     .     .     .     .     .     .                                 |            | +--------+   |
|.     .     .     .     .     .     .                                   |ActionButton| |        |   |
|    .     .     .     .     .     .                                     |            | |  Jump  |   |
|  .     .     .     .     .     .     .                                 |            | |        |   |
|.     .     .     .     .     .     .                                   |            | |        |   |
|    .     .     .     .     .     .  +-------DepthChip--------+         +------------+ +--------+   |
|  .     .     .     .     .     .    +------------------------+                                     |
|.     .     .     .     .     .     .                                                               |
+----------------------------------------------------------------------------------------------------+
 Gear = SettingsButton, Shop = ShopButton, Jump = Roblox 기본 점프 버튼(우리가 만들지 않는다)
 CoinPill + BagBar + SlowChip = StatusBlock. 토스트 스택(ToastStack)은 StatusBlock 바로 아래 가운데(y=122)에 일시적으로 뜬다.
```

**배치 규격** (앵커 → Position → Size, 모두 `Canvas` 기준). 표기: Position `(xScale,xOffset, yScale,yOffset)`은 `UDim2.new(xScale, xOffset, yScale, yOffset)`, Size `232×106`은 `UDim2.fromOffset(232, 106)`.

| 요소 | 부모 | AnchorPoint | Position | Size | 비고 |
|---|---|---|---|---|---|
| `StatusBlock` | Canvas | (0.5, 0) | (0.5,0, 0,8) | 232×106 | 배경 투명, `Active=false` |
| `CoinPill` | StatusBlock | (0, 0) | (0,0, 0,0) | 232×40 | Plate Navy |
| `BagBar` | StatusBlock | (0, 0) | (0,0, 0,46) | 232×34 | Plate Navy |
| `SlowChip` | StatusBlock | (0.5, 0) | (0.5,0, 0,86) | 128×20 | Plate Navy, 평소 숨김 |
| `ObjectiveCard` | Canvas | (0, 0) | (0,12, 0.28,0) | 208×(36~120) | 채팅창 아래. 접힘 36, 펼침 최대 120 |
| `SideMenu` | Canvas | 터치 (1,1) / PC (1,0.5) | 터치: (1,-12, 0,점프 위−16) / PC: (1,-12, 0.5,0) | 56×132 | 설정(위) 56×62, 간격 8, 상점(아래) 56×62 |
| `ActionButton` | Canvas | (0.5, 0.5) | `TouchLayout` 계산(§2.4) | 104×104, 히트 128 | 터치 전용 |
| `DepthChip` | Canvas | (0.5, 1) | (0.5,0, 1,-10) | 200×24 | P1 |
| `KeyHint` | Canvas | (0.5, 1) | (0.5,0, 1,-40) | 최대 320×28 | PC·패드 |
| `TouchHint` | Canvas | (0.5, 1) | ActionButton 히트 영역 위 16dp(가운데 정렬) | 130×30 | 터치 |
| `ToastStack` | Canvas(Toasts) | (0.5, 0) | (0.5,0, 0,122) | 240×자동(최대 160) | 배너 1 + 작은 토스트 2 |
| EdgeArrow 허용 영역 | HudFx | — | 사각형 l=24, t=122, r=W−90(터치)·W−96(PC), b=H−150(터치)·H−100(PC) | — | 상태 블록·엄지 구역을 피한다 |

**좌표 참고** (점검용. x·y 범위, 단위 dp)

| 요소 | 기준 폰 750×333 | 설계 최소 680×320 |
|---|---|---|
| StatusBlock | x 259~491, y 8~114 | x 224~456, y 8~114 |
| ObjectiveCard(펼침 최대) | x 12~220, y 93~213 | x 12~220, y 90~210 |
| 점프 버튼(Roblox, 참고) | x 655~725, y 243~313 | x 585~655, y 230~300 |
| ActionButton / 히트 영역 | x 539~643, y 203~307 / x 527~655, y 191~319 | x 469~573, y 190~294 / x 457~585, y 178~306 |
| SideMenu(설정·상점) | x 682~738, y 95~227 | x 612~668, y 82~214 |
| DepthChip | x 275~475, y 299~323 | x 240~440, y 286~310 |
| TouchHint | x 526~656, y 145~175 | x 456~586, y 132~162 |
| ToastStack(최대) | x 255~495, y 122~282 | x 220~460, y 122~282 |

### 4.2 PC·게임패드

캔버스 약 1280×684dp(`s` = 1.5 또는 1.0). 구성은 같고 **ActionButton이 없고**, SideMenu가 세로 중앙으로 내려가며, 하단 중앙에 키 힌트가 뜬다. 박스는 같은 이름이다(`Ge` = SettingsButton, `Sh` = ShopButton).

```
+----------------------------------------------------------------------------------------------------+
|:  :  :  :  :  :  :  :  :  :             +----CoinPill----+                                         |
|  :  :  :  :  :  :  :  :  :  :           +----------------+                                         |
| :  :  :  :  :  :  :  :  :  :            +-----BagBar-----+                                         |
|:  :  :  :  :  :  :  :  :  :             +----------------+                                         |
|  :  :  :  :  :  :  :  :  :  :               +SlowChip+                                             |
| :  :  :  :  :  :  :  :  :  :                +--------+                                             |
|:  :  :  :  :  :  :  :  :  :                                                                        |
|                                                                                                    |
| +--------------+                                                                                   |
| |ObjectiveCard |                                                                                   |
| |              |                                                                                   |
| +--------------+                                                                              +--+ |
|                                                                                               |Ge| |
|                                                                                               +--+ |
|                                                                                               +--+ |
|                                                                                               |Sh| |
|                                                                                               +--+ |
|                                                                                                    |
|                                                                                                    |
|                                                                                                    |
|                                                                                                    |
|                                                                                                    |
|                                                                                                    |
|                                                                                                    |
|                                                                                                    |
|                                      +-------KeyHint--------+                                      |
|                                      +----------------------+                                      |
|                                          +--DepthChip---+                                          |
+----------------------------------------------------------------------------------------------------+
```

- 오른쪽 위 구석은 Roblox 플레이어 목록 자리라 비워 둔다. 그래서 SideMenu가 세로 중앙이다.
- 마우스는 호버(확대 1.04), 게임패드는 선택 테두리가 생긴다. 키캡 칩은 현재 입력 장치의 글리프를 보여 준다(`[좌클릭 꾹]`, `[E]`, `[R2]` 등).
- 태블릿은 폰과 같은 터치 레이아웃이다. 점프 버튼이 크기 때문에(120px) `TouchLayout`이 위치를 알아서 옮긴다.

### 4.3 겹침 검증

§4.1의 앵커 공식을 6개 캔버스에 대입해 상시 요소끼리 겹치는지 계산했다(점프 버튼 포함, Roblox 기본 크기 가정).

| 캔버스 | 상시 요소 겹침 | 일시 요소 겹침 |
|---|---|---|
| 설계 최소 680×320 (터치) | 없음 | TouchHint↔ToastStack 4dp (게임 시작 직후만) |
| 최소 폰 693×351 (s=0.92) | 없음 | TouchHint↔ToastStack 5dp |
| 기준 폰 750×333 | 없음 | 없음 |
| 와이드 폰 870×340 | 없음 | 없음 |
| 태블릿 683×469 (s=1.5, 큰 점프 버튼) | 없음 | TouchHint↔ToastStack 21dp (시작 직후 토스트가 없을 때만) |
| PC 1280×684 | 없음 | 없음 |

- 목표 카드(x 12~220)와 토스트 스택(최소 캔버스에서 x 220~460)은 서로 닿기만 한다.
- 채팅창은 목표 카드 위쪽(y < 28%)이라 겹치지 않는다는 가정이다. 채팅창 실제 크기는 실기에서 확인한다(§10, §12).

### 4.4 상태별 가시성

| 상태 | StatusBlock | ObjectiveCard | SideMenu | ActionButton | DepthChip | 힌트 | 토스트 | 안내(핀·비콘·화살표) |
|---|---|---|---|---|---|---|---|---|
| 로딩 | `Loading`이 덮음 | | | | | | | |
| 평상시 | 보임 | 보임 | 보임 | 채굴 | 보임 | 조건부(§5.3.5) | 보임 | 목표 단계의 대상 |
| 채굴 중 | 가방 바 갱신 | 보임 | 보임 | 눌림 + 스윙 펄스 | 보임 | 숨김 | 보임 | 유지 |
| 가방 가득 | 가방 빨강 | 보임 | 보임 | 빨강 '가득' | 보임 | 숨김 | 배너 | **상인 안내 켜짐** |
| 상인 근처 + 가방 있음 | 보임 | 보임 | 보임 | **판매 모드(초록)** | 보임 | PC: `[E] 판매` 칩 | 보임 | 상인 안내 꺼짐 |
| 모달 열림 | 딤 아래 | 딤 아래 | 딤 아래 | 숨김, 입력 무시 | 딤 아래 | 숨김 | 딤 위(그대로) | 월드에 유지 |

---

## 5. 컴포넌트 상세

### 5.1 코인 카운터 (`CoinPill`, P0)

지금 가진 코인과 변화를 3초 안에 읽게 한다.

```
CoinPill (Plate Navy, 232×40)
├─ CoinIcon   IconKit.Coin 28×28, 왼쪽 8dp, 세로 중앙
├─ Amount     TextLabel, Display 24, Gold, 오른쪽 정렬, 영역 (0,44)~(1,-12), TextTruncate
└─ DeltaPop   TextLabel, Display 18, 평소 숨김, 알약 위로 떠오른다
```

| 이벤트 | 연출 |
|---|---|
| `Coins` 증가 | `DeltaPop` `+N`(Gold + 외곽선)이 `Float`. 0.3초 안의 증가는 한 번에 합쳐 표시. `Amount`는 `CountUp`(표시값 → 새 값, 도중에 또 오르면 현재 표시값에서 다시 시작) + `Bump`. `CoinIcon` 0.45초 회전 |
| `Coins` 감소 | `DeltaPop` `−N`(Red). `Amount`는 **즉시** 새 값으로 바꾸고 `Shake` 0.2초(구매 확인은 즉각적이어야 해서 카운트다운하지 않는다) |
| 판매 | 영수증 타임라인(§5.6)의 코인 도착 시점에 `CountUp`을 시작 |
| LowFx | 즉시 갱신 + `Bump` 1회 |

- 표시값(`displayCoins`)은 UI 로컬 값이다. 카운트업 중에도 구매 가능 판단은 서버 값(`Coins`)으로 한다.
- 음수·NaN은 0으로 보정한다. 포맷은 `Format.coins`.

### 5.2 가방 바 (`BagBar`, `SlowChip`, P0)

```
BagBar (Plate Navy, 232×34)
├─ BagIcon   IconKit.Bag 28×28, 왼쪽 8dp
└─ Track     Frame NavyDeep, Ink 2dp, 높이 20, 영역 (0,42)~(1,-8), 세로 중앙
    ├─ Fill    Frame, 폭 = 적재율, 상태색, 최대 모서리, Gloss
    └─ Label   TextLabel, Bold 14, White + 외곽선 2dp, 가운데: "7.2 / 10 kg"
SlowChip (Plate Navy, 128×20, StatusBlock 아래 가운데)
└─ Text      TextLabel, Bold 12, "이동 −24%"
```

적재율 `f = BagKg / BagCapacity`. 임계값은 `Config.UI.Bag`.

| 상태 | 조건 | 채움색 | 라벨 | 추가 연출 |
|---|---|---|---|---|
| 여유 | `f < 0.60` | Green | `7.2 / 10 kg` | |
| 무거움 | `0.60 ≤ f < 0.90` | Gold | 같음 | 이동 감속 칩 표시 시작 |
| 거의 가득 | `0.90 ≤ f`, 가득 아님 | Orange | 같음 | 칩도 Orange |
| 가득 | `BagFull` (또는 `f ≥ 1`) | Red | `가득! 10 / 10 kg` | 흰 번쩍 0.3초 → 정적 Red, `BagIcon` `Shake` 1회, 배너(§5.5), ActionButton 빨강 |

- **이동 감속 칩**: `pct = round(100 × P × f)`, `P = 0.5 × 50 / (50 + Str)`(기획안 공식, `Str`는 어트리뷰트, 1주 차는 1이라 가득 49%). `pct ≥ 5`일 때만 보인다. 색은 바의 상태색을 따른다. 이 칩이 '왜 느려졌는지'를 설명한다.
- 바 채움은 `BarFill`로 갱신한다. 광석이 들어오면 `BagIcon` `Bump`.
- 판매 뒤 0.5초 동안 부드럽게 비워진다.
- `BagCapacity`가 늘면(가방 구매) 라벨이 0.4초 Gold로 번쩍인다.
- 단위 `kg`는 번역하지 않는다. 용량이 커져도 `Format.kg` 규칙을 그대로 쓴다.

### 5.3 채굴 컨트롤 (P0)

#### 5.3.1 모바일 입력 결정: 큰 채굴 버튼

| 기준 | A. 화면 아무 데나 홀드 | **B. 큰 채굴 버튼 (채택)** | C. 둘 다 |
|---|---|---|---|
| 카메라 충돌 | 오른쪽 화면 드래그는 카메라 입력이다. 홀드 중 엄지가 조금만 밀려도 카메라가 돌거나 홀드가 끊긴다. 구분하려면 데드존·시간 판정 같은 제스처 해석이 필요하다 | 없다. 버튼 안은 홀드, 버튼 밖 드래그는 카메라 | 해석 로직이 필요하다 |
| 이동 스틱 충돌 | 왼쪽 절반은 스틱이라 '아무 데나'가 아니다 | 없다 | |
| 학습 | 보이지 않아서 알려 줘야 한다 | 보이면 누른다 | 보인다 |
| 오조작 | 카메라를 돌리려던 손가락이 채굴을 시작한다 | 없다 | 있다 |
| 시각 피드백 | 흩어진다 | 버튼에 모인다(스윙 펄스, 가득, 판매 전환) | |
| 확장 | 판매·알 부화·정산에는 쓸 수 없다 | 맥락 버튼으로 재사용 | |
| 단점 | | 손에 가릴 수 있고, 같은 엄지로 카메라를 동시에 못 돌린다 | 구현·QA가 두 배 |

보완책: ①버튼 크기 설정(P1) ②왼손 모드(P2) ③손가락이 히트 영역 밖으로 밀려도 홀드 유지 ④채굴 중 캐릭터가 대상을 자동으로 바라봄. '탭하면 계속 휘두르는 홀드 고정'은 자동 채굴과 닿아 있어 넣지 않는다(§12).

#### 5.3.2 `ActionButton` (터치 전용)

```
ActionButton (Frame, 원형, 104×104, AnchorPoint (0.5,0.5), 위치는 TouchLayout)
├─ AspectRatio  UIAspectRatioConstraint(1)
├─ Base         원형 Frame, <색>Deep, Ink 3dp
├─ Face         원형 Frame, <색>, Size (1,0,1,-6)
│   ├─ Icon     IconKit.Pickaxe 또는 Coin (44×44, 위 38%)
│   └─ Label    TextLabel, Label 16 White + 외곽선 2dp (아래 72%): "채굴" / "판매"
├─ Ring         원형 Frame, 테두리만 White 4dp 투명 0.6 — 누르는 동안 맥동
├─ AmountTag    Plate Navy 작은 칩(위쪽), "+21" Gold — 판매 모드에서만
└─ HitArea      TextButton 128×128 투명(Text ""), Active = true, AutoButtonColor = false — 입력은 여기서만 받는다
```

| 모드·상태 | 면 색 | 아이콘 | 라벨 | 동작 |
|---|---|---|---|---|
| 채굴·대기 | Orange | Pickaxe | 채굴 | |
| 채굴·누름(대상 있음) | Orange + Ring 맥동 | Pickaxe | 채굴 | 스윙마다 `Tap` 펄스(스윙 간격은 `Config.Pickaxes[PickaxeTier].Interval`) |
| 채굴·누름(대상 없음) | Orange | Pickaxe | 채굴 | 0.4초 뒤 말풍선 '광석에 가까이 가세요'(누를 때마다 1회) |
| 가득 | Red | Pickaxe | 가득 | 누르면 `Shake` + 토스트(쿨다운 3초) |
| 판매 | Green | Coin | 판매 | `AmountTag` 표시, 탭하면 판매 |
| 판매·빈 가방 | Gray | Coin | 판매 | 누르면 `Shake` + 토스트 |
| 모달 열림 | 숨김 | | | 입력 무시 |

- **맥락 전환**: `거리(상인) ≤ Config.Merchant.SellRange(12)` 이고 `BagKg > 0` 이면 판매 모드, 아니면 채굴 모드(가득이면 가득). 상인 근처에는 노드를 두지 않는다(레벨 디자인: 상인과 가장 가까운 노드는 25스터드 이상).
- 위치는 `TouchLayout`이 점프 버튼 기준으로 정한다(§2.4). 크기는 설정으로 1.0/1.2배(보통/크게, P1).

#### 5.3.3 입력과 상태 머신

| 상태 | 진입 조건 | UI | 서버로 보내는 것(제안) |
|---|---|---|---|
| `Idle` | 입력 없음 | 버튼 기본 | |
| `HoldNoTarget` | 누름 && 대상 없음 | 눌림 + 0.4초 뒤 말풍선 | |
| `Mining` | 누름 && 대상 있음 && 가방 여유 | 스윙 펄스, HP 바, 캐릭터가 대상을 바라봄 | 대상이 정해질 때 `MineStart(nodeId)`, 바뀌면 다시, 홀드 중 0.5초마다 keepalive |
| `BlockedFull` | 누름 && `BagFull` | 버튼 빨강, 배너 | `MineStop` |
| 모달 열림 | | 입력 무시 | `MineStop` |

- **터치**: `HitArea.InputBegan`(Touch)에서 그 `InputObject`를 기억하고, 같은 객체의 `UserInputState`가 End/Cancel이 될 때까지 홀드한다. 손가락이 히트 영역을 벗어나도 유지한다.
- **마우스**: `InputBegan`(MouseButton1)에서 `gameProcessed == false`일 때만 시작한다(UI 위에서 시작한 클릭은 채굴이 아니다). `InputEnded`에서 종료.
- **게임패드**: `ButtonR2` Begin/End.
- **강제 해제**: 모달 열림, `GuiService.MenuOpened`, 창 포커스 잃음(`WindowFocusReleased`), 사망·리스폰, ActionButton 숨김, 가방 가득 → 즉시 `MineStop`.
- 서버는 1초 동안 keepalive가 없으면 채굴을 끝낸다(`MineStop`이 유실돼도 계속 캐지 않게. 제안).
- 대상이 깨지면 **홀드를 놓지 않고** 같은 규칙으로 다음 대상을 골라 이어서 캔다.

#### 5.3.4 대상 선택

- 사거리는 `Config.Mining.Range`(기획안 10스터드), 시야는 캐릭터 정면 ±60°(120° 원뿔). 후보 중 **카메라 중앙에 가장 가까운 노드**, 동률이면 가까운 것.
- PC는 마우스 커서 아래의 노드(태그 `MineNode`)가 사거리 안이면 그것이 우선, 아니면 위 규칙.
- 홀드 중 10Hz로 다시 평가한다. 현재 대상이 살아 있고 사거리+2 안이면 유지한다(깜빡임 방지).
- 대상이 없어도 홀드는 유지된다. 사거리 안에 들어오면 자동으로 시작한다(걸어가면서 누르고 있어도 된다).
- 표시: 대상에 HP 바(§5.4), 바닥 링(P1).

#### 5.3.5 입력 힌트 (`TouchHint`, `KeyHint`, P0)

- **언제**: `TutorialStep ≤ 1` 이고 아직 스윙 0번이면 표시. 20초 동안 스윙이 없으면 다시 표시(세션당 3번까지). 첫 스윙에 즉시 숨긴다.
- **무엇**: 터치는 ActionButton 위 말풍선 `mine.hint.touch` + 아래를 가리키는 `Pin` 맥동. PC는 키캡 칩 `[좌클릭 꾹]` + `mine.hint.mouse`. 패드는 `[R2]` + `mine.hint.gamepad`.

### 5.4 노드 HP 바와 채굴 연출 (월드 UI, P0)

소유: `WorldUiController`. 빌보드는 하나를 재사용해 현재 대상에 붙인다(노드마다 만들지 않는다).

```
World_NodeHp (BillboardGui, PlayerGui 직속, Size (0,120,0,44), AlwaysOnTop = true, MaxDistance = 40,
              StudsOffsetWorldSpace = (0, 노드 반높이 + 1.4, 0), Active = false)
├─ Scale       UIScale (UIScaler 등록)
├─ NameChip    Plate Navy, 높이 20, 자동 폭
│   ├─ GradeDot  원 10dp, 희귀도 색 + Ink 2dp
│   └─ NameLabel Bold 12 White
└─ HpTrack     NavyDeep + Ink 2dp, 96×12, 최대 모서리
    ├─ Trail   RedLight, 0.25초 늦게 따라온다
    ├─ Fill    Red + Gloss
    └─ Flash   White, 투명 1 (타격 때 0.08초)
```

| 상황 | 동작 |
|---|---|
| 대상 지정 | `Adornee` = 노드, `Hp/MaxHp`로 채움, `PopIn` 0.12초 |
| 타격(`MineHit`) | `Fill` 목표값 갱신(`BarFill`), `Flash`, `Trail`이 따라옴, 데미지 숫자 |
| 깨짐 | `Fill` = 0, 전체 흰 번쩍 0.08초, 0.15초 페이드 후 `Adornee` 해제 |
| 대상 해제 | HP가 가득이면 즉시 숨김, 깎여 있으면 1.5초 유지 후 `PopOut` |
| 다른 플레이어가 캐는 노드 | 표시하지 않는다(내 대상만) |

**떠오르는 숫자** (`World_FloatText` 풀 8개)

| 종류 | 글자 | 스타일 | 연출 |
|---|---|---|---|
| 일반 타격 | `-4` | Display 18, White + Ink 2.5dp | `Float`, 좌우 ±8dp 무작위 |
| 한 방 컷(P1) | `-8` + `한 방!` | Display 26 Gold / Bold 16 | `Float` 0.9초 + `Spark` + 화면 플래시(LowFx에서는 끔) |
| 획득(P1) | `+1.0kg` | Bold 14 White | 광석 칩(`OreChip`)이 가방 아이콘으로 날아가고, 도착하면 가방 아이콘 `Bump`. P0는 바 갱신만 |

- **한 방 컷**은 기획안이 강조한 순간이다(존 1의 돌은 곡괭이 2단계에서 한 방). 서버가 `oneShot`을 알려 준다(§7.3). 계정당 첫 한 번은 토스트 '한 방!'도 띄우고 `Data.Seen.OneHit`에 기록한다.
- **대상 링**(P1): `World_TargetRing` — 노드 바닥의 얇은 원판 Part(Neon, White, 투명 0.45, 지름 = 노드 너비 + 2, 1.0초 `Pulse`, LowFx에서는 정지, `CanCollide/CanQuery/CanTouch = false`). 월드가 툰 외곽선에 `Highlight`를 쓴다면 클라이언트 동시 한도(255개, `Enabled=false`여도 한 칸을 쓴다)를 같이 쓰므로 대상 표시용 `Highlight`는 따로 추가하지 않는다.
- 떠오르는 숫자는 동시에 8개를 넘지 않는다(풀 재사용).

### 5.5 '가방 가득' 알림과 상인 안내 (P0)

#### 5.5.1 배너

`Toasts`의 큰 토스트(`ToastBanner` 템플릿)로 띄운다.

```
ToastBanner (Plate Red, 240×76)
├─ Icon    IconKit.Bag 36×36, 왼쪽 10dp, 세로 중앙
├─ Title   TextLabel Hero 32 White + 외곽선 2.5dp  "가방 가득!"
└─ Sub     TextLabel Body 14 White + 외곽선 2dp   "상인에게 가서 팔아요"
```

| 시간(초) | 동작 |
|---|---|
| 0.00 | `BagFull`이 false→true. `bag_full` 사운드. 배너 `PopIn`(스케일 0.6→1.08→1, 0.3초 Back Out), 아이콘 `Shake`. 안내(§5.5.2) 켜짐, ActionButton 빨강, 가방 바 빨강 |
| 2.60 | 배너가 `SlideDown` 퇴장(0.2초). 안내와 가방 바 빨강은 **유지** |

- 같은 가득 상태에서는 배너를 다시 띄우지 않는다. 판매로 `BagFull`이 false가 됐다가 다시 true가 되면 새로 띄운다.
- 가득 상태에서 채굴 입력을 하면 작은 토스트 `mine.bag_full`(쿨다운 3초)과 ActionButton `Shake`만 한다.

#### 5.5.2 상인 안내 (`GuideController`)

안내는 3겹이다. 월드에서 멀리 보이는 비콘, 목표 위의 핀, 화면 밖일 때의 가장자리 화살표.

| 층 | 인스턴스 | 규격 | 언제 |
|---|---|---|---|
| 핀 | `World_GuidePin` (BillboardGui, `Adornee` = 목표) | 56×72dp: `Pin` 36 + 이름 칩(Bold 12) + 거리(Caption 12). `AlwaysOnTop = true`, `MaxDistance = math.huge`. 위아래 ±6dp, 0.8초 Sine 흔들림 | 안내 대상이 있는 동안 |
| 비콘 | `World_GuideBeacon` (클라이언트가 만드는 Part) | 원기둥 지름 4 × 높이 70스터드, Neon, 색 = 안내 종류 색, 투명도 0.55↔0.70 맥동 1.2초(LowFx는 정적 0.65). `CanCollide/CanQuery/CanTouch = false`, `CastShadow = false`. 목표 바닥에 세운다 | 상인·심층처럼 멀리서 보여야 하는 목표. 거리 ≤ 14스터드면 숨긴다 |
| 가장자리 화살표 | `HudFx.Canvas.EdgeArrow` | `Pin` 모양 44×44 + 거리 라벨(Caption 12). 허용 영역(§4.1)의 경계에 붙고 목표 쪽으로 회전 | 목표가 화면 밖이거나 카메라 뒤일 때만 |

| 안내 종류 | 색 | 비콘 | 대상(월드 태그) |
|---|---|---|---|
| `merchant` | Gold | 있음 | `Merchant` |
| `node` | White 핀 + Sky 보조 | 없음 | `TutorialNode` |
| `deep` | Orange | 있음 | `GuideDeep` |
| `portal` (이후) | Sky | 있음 | 포탈 |

규칙:

- 안내 대상은 한 번에 **하나**다. 우선순위는 `bag_full`(상인) > `tutorial`(단계가 지정한 대상) > `merchant_hint`(P1).
- `bag_full` 안내는 `BagFull`인 동안 켜지고, 상인 사거리(`SellRange`) 안으로 들어가거나 판매하면 꺼진다. 상인 사거리 안에서는 핀 문구가 `guide.sell_here`('여기서 팔아요')로 바뀐다.
- **P1 상인 방향 힌트**: 적재율 ≥ 0.60이고 가득이 아닐 때는 가장자리 화살표만 작게(스케일 0.7, 투명 0.4, 이름 칩 없음) 보여 준다. '돌아갈 방향'을 늘 알려 주는 장치다.
- 설정의 '길 안내 표시'가 꺼져 있어도 `bag_full` 안내는 켜 둔다(채굴이 막힌 상황이라서). 튜토리얼 안내만 끈다.
- 거리 표기는 `Format.meters`(스터드 × 0.28, 'm').

```lua
-- GuideController.edgeArrow (의사코드). rect = 허용 영역(캔버스 dp)
local function edgeArrow(targetPos: Vector3, canvas: Frame, s: number, rect)
	local cam = workspace.CurrentCamera
	local v, onScreen = cam:WorldToViewportPoint(targetPos)           -- v.Z < 0 이면 카메라 뒤
	local p = (Vector2.new(v.X, v.Y) - canvas.AbsolutePosition) / s   -- 캔버스 dp 좌표 (인셋 때문에 어긋나면 이 변환을 확인)
	local c = Vector2.new((rect.l + rect.r) / 2, (rect.t + rect.b) / 2)
	if v.Z < 0 then p = c - (p - c) end                               -- 뒤쪽이면 방향을 뒤집는다
	local inside = p.X > rect.l and p.X < rect.r and p.Y > rect.t and p.Y < rect.b
	if inside and v.Z > 0 then return nil end                         -- 화면 안: 가장자리 화살표 숨김(핀만 보임)
	local d = p - c
	if d.Magnitude < 1 then d = Vector2.new(0, 1) end                 -- 정확히 뒤쪽이면 아래로
	local k = math.min((rect.r - rect.l) / 2 / math.max(math.abs(d.X), 1e-3),
	                   (rect.b - rect.t) / 2 / math.max(math.abs(d.Y), 1e-3))
	return c + d * k, math.deg(math.atan2(d.Y, d.X)) + 90             -- 위치, 각도(Pin의 뾰족한 쪽이 위를 보는 기준)
end
-- 갱신은 GuideController 한 곳에서 30Hz 이하로. 안내 대상이 없으면 연결을 끊는다.
```

### 5.6 판매 (P0, 연출은 P1)

#### 5.6.1 접근과 입력

- 상인은 월드 태그 `Merchant`. 사거리는 `Config.Merchant.SellRange`(12스터드). 서버는 여유 +4로 다시 검증한다.
- 터치: ActionButton 판매 모드(§5.3.2). PC: 하단 키 칩 `[E] 판매 +21`(`KeyHint` 재사용). 패드: `[X] 판매 +21`.
- 미리보기 금액은 서버가 계산해 주는 `BagValue`(보너스 포함)를 쓴다. UI가 직접 곱하지 않는다.
- 빈 가방이면 판매 모드는 Gray이고, 누르면 `Shake` + 토스트 `toast.nothing_to_sell`.
- 요청한 뒤 0.5초는 버튼을 잠근다(중복 요청 방지). **판매 연출은 이동·채굴을 막지 않는다.**

#### 5.6.2 상인 이름표 `World_MerchantTag`

- 상인 머리 위 BillboardGui: 이름 칩(Plate Navy, '광석 상인'). `MaxDistance` 120스터드.
- 가방이 가득이고 안내가 켜져 있으면 핀(§5.5.2)이 같은 위치에 붙는다.

#### 5.6.3 영수증 `World_SellReceipt`

```
World_SellReceipt (BillboardGui, 상인 머리 위 +4스터드, Size (0,200,0,160), AlwaysOnTop = true, Active = false)
└─ Card (Plate Navy, AnchorPoint (0.5,1), Position (0.5,0,1,0), Size (1,0,0,0), AutomaticSize = Y)
    ├─ Header  TextLabel Bold 16 Gold  "판매 완료!"
    ├─ Rows    UIListLayout. Row 템플릿: 왼쪽 "돌 ×7" (Bold 14 White), 오른쪽 "+7" (Display 14 Gold). 최대 4행, 넘치면 "외 N종"
    └─ Total   TextLabel Display 28 Gold + 외곽선 + CoinIcon  "+21"
```

타임라인(서버 응답이 도착한 시각 = 0):

| t(초) | 동작 |
|---|---|
| 0.00 | 가방 바가 0.5초에 걸쳐 비워지고 `BagIcon` `Shake`, `sell_cha`. 영수증 `PopIn`: 헤더 → 행이 0.12초 간격으로 슬라이드 인(가치가 높은 순) |
| 0.25 | **날아가는 코인(P1)** 시작: 상인의 화면 위치 → `CoinPill`. 개수 `N = clamp(ceil(sqrt(합계)), 3, 14)`, 0.04초 간격, 비행 0.55초(가로 ±40dp 무작위 중간점을 지나는 곡선). 도착마다 `ui_tick`(초당 8번 제한) |
| 0.35 | `Total` 팝(스케일 1.3→1, 0.2초) + 코인 `CountUp` 시작 |
| 1.60 | 영수증이 0.3초 페이드 → 종료(전체 약 2.0초) |

- 연출 2초는 시뮬레이션의 '판매 2초'(`T_SELL`)에 맞춘 길이다. 연출 중에도 움직이거나 캘 수 있다(§12).
- LowFx: 코인 비행 없음, 영수증 행을 한 번에 표시, 카운트업은 즉시 + `Bump` 1회.
- 실패 사유: `NotNear` → `toast.merchant_far`, `Empty` → `toast.nothing_to_sell`, 그 밖 → `error.generic`. 모두 `ui_deny` + 버튼 `Shake`.
- 튜토리얼 3단계가 이때 완료되면 목표 달성 배너(§5.10.2)를 0.6초 늦춰 영수증과 겹치지 않게 한다.

### 5.7 상점 (P0)

#### 5.7.1 열기와 닫기

- **열기**: 상점 버튼, PC `B`, 패드 `Y`, 트래커의 '상점 열기' 버튼(`ShopController.open({ tab = "bag", highlight = 2 })`처럼 탭·카드를 지정할 수 있다).
- 어디서나 열린다(기획안: 엄지가 닿는 곳의 상점 버튼). 이후 집 상점이 생기면 위치 제한 여부를 다시 정한다(§12).
- **기본 탭**: ①호출자가 지정한 탭 ②'다음' 카드를 살 수 있는 탭(둘 다면 곡괭이) ③마지막에 본 탭 ④곡괭이.
- **닫기**: X, 딤 탭, `B`/패드 B. 한 번에 모달 하나(`ModalManager`).
- 열려 있는 동안 ActionButton은 숨고 채굴 입력은 무시된다. 월드는 계속 돈다(서버 공유 월드라 일시정지가 없다).

#### 5.7.2 레이아웃

패널 640×320dp(`Fit`으로 작은 캔버스에서 축소. 설계 최소 캔버스 680×320에서는 0.95배), Plate Cream, 화면 중앙(0.5, 0.5).

```
+------------------------------------------------------------------------------+
| Title                                  CoinMini (Coin 1,234)            [ X ]|  Header 44
+---------+--------------------------------------------------------------------+
| TabRail | CardScroller (가로 스크롤)                                    [<][>]|
|  [Pick] |  +----------+  +----------+  +----------+                          |
|  [Bag ] |  | Card     |  | Card     |  | Card     |   ...                    |
|  [....] |  | Equipped |  | NEXT!    |  | Locked   |                          |
|         |  +----------+  +----------+  +----------+                          |
|         |  HintLine (예: "11 코인 더 필요해요")                              |
+---------+--------------------------------------------------------------------+
```

| 영역 | 위치·크기 (패널 안, dp) |
|---|---|
| `Header` | (0,0) 640×44. `Title`(Title 20 Ink, 왼쪽 16), `CoinMini`(Plate Navy 120×28, 오른쪽에서 64), `CloseButton`(Plate Red 36×36 + 히트 44, 오른쪽 8) |
| `TabRail` | (12,52) 88×256. 탭 버튼 84×56, 간격 8. 선택된 탭은 Cream 면 + Gold 테두리, 나머지는 CreamDeep |
| `CardScroller` | (108,52) 520×236. 가로 `ScrollingFrame`, 좌우 패딩 8, 카드 간격 12, 위아래 패딩 4 |
| `HintLine` | (108,292) 520×22, Caption 12 |
| 스크롤 버튼 | `ScrollLeft` `ScrollRight` 44×56, 스크롤러 가장자리에 겹쳐 표시, 스크롤할 게 있을 때만(PC·패드). 터치는 스와이프 |

#### 5.7.3 카드 구조 (156×228dp)

`Templates/ItemCard`를 복제해서 쓴다. Plate의 면은 White, 립은 CreamDeep이다(Cream 패널 위에서 카드가 떠 보이게). 내부 좌표는 `Face` 안쪽 기준이다(Face 높이 223, 안쪽 여백 8). 한 화면에 카드 3장이 들어간다(3×156 + 2×12 = 492 ≤ 504).

```
ItemCard (Plate White/CreamDeep, 156×228)
├─ Halo        투명 Frame(사방 4dp 크게) + UIStroke 3dp, 색은 상태가 정한다(Gold·Green·Purple)   (Next·NextShort·Equipped·Soon)
├─ NextRibbon  Plate Gold 64×18, 왼쪽 위 (−6,−6), 회전 −8°, "다음!" Caption 12 Ink          (Next·NextShort 상태만)
├─ Preview     (8,8) 140×64, CreamDeep 면 + 둥근 모서리. ViewportFrame(모델) 또는 폴백 아이콘
│   └─ EffectChip  Plate Gold 칩, 18dp, 오른쪽 아래, 회전 3°, "돌 한 방!" Caption 12 Ink     (타수가 줄 때)
├─ NameLabel   (8,76) 140×20, Label 16 Ink, 가운데, TextTruncate
├─ TierLabel   (8,96) 140×14, Caption 12 GrayDeep, "2단계"
├─ StatA       (8,114) 140×16, Body 14 Ink   곡괭이: "데미지 8" + "(+4)"(GreenInk)    가방: "용량 13kg (+3)"
├─ StatB       (8,130) 140×16, Body 14 Ink   곡괭이: "간격 0.48초"                    가방: "돌 13개 운반"
├─ StatC       (8,146) 140×16, Body 14 Ink   곡괭이: "초당 17" + "(+9)"(GreenInk)    가방: 비움
├─ Action      (8,171) 140×44: BuyButton(Plate Green) 또는 StatusPlate
│   BuyButton:   왼쪽 "구매" Label 16 Ink, 오른쪽 CoinIcon 18 + 가격 Display 16 Ink
│   StatusPlate: 아이콘 + 문구 (아래 상태표)
├─ LockOverlay Frame(카드 전체, Ink 투명 0.35) + Lock 아이콘 + 사유 Caption 12 White      (잠금 상태만)
└─ Stamp       TextLabel "구매 완료!" (스탬프 연출용, 평소 숨김)
```

**타수 칩**: 곡괭이 카드의 `EffectChip`은 `Preview` 안에 하나만 둔다. 타수가 줄어드는 광석이 여럿이면 가장 낮은 등급(일반 광석)을 칩에 쓰고, 나머지는 카드를 탭했을 때 뜨는 작은 말풍선(P1)에 `돌 2타 → 1타`, `석탄 7타 → 4타` 식으로 나열한다. 타수가 1이 되지 않으면 칩은 `돌 {from}타 → {to}타` 형식(`shop.hits`)이다.

#### 5.7.4 카드 상태

판정 순서대로 첫 번째로 맞는 것을 쓴다. `t` = 현재 단계(`PickaxeTier` 또는 `BagTier`).

| 순서 | 상태 | 판정 | 카드 외형 | 하단 영역 |
|---|---|---|---|---|
| 1 | `Equipped` 사용 중 | `tier == t` | `Halo` Green 3dp, 오른쪽 위 `Check` 배지 | StatusPlate Green: `Check` + '사용 중' |
| 2 | `Owned` 보유 | `tier < t` | 전체 60% 투명 + 회색 톤 | StatusPlate Gray: '보유' |
| 3 | `Soon` / `LockedZone` | 해당 존이 아직 안 열림(`Config.ZoneEnabled[zone]`이 false면 `Soon`, 아니면 `LockedZone`) | `Halo` Purple 2dp + `LockOverlay` | `shop.state.soon` 또는 `shop.state.locked_zone`(존 이름) |
| 4 | `Next` 다음(살 수 있음) | `tier == t+1` 이고 `Coins ≥ 가격` | **`Halo`(Gold 링) + 리본 '다음!' + `Pulse`(3번 뒤 정지) + 스케일 1.04** | BuyButton Green |
| 5 | `NextShort` 다음(코인 부족) | `tier == t+1` 이고 `Coins < 가격` | `Halo` Gold(맥동 없음) + 리본 | BuyButton Gray(가격 글자 RedDeep) + `HintLine`에 `shop.need_more` |
| 6 | `LockedOrder` 순서 대기 | 그 밖(`tier > t+1`) | 70% 투명 + `Lock` | StatusPlate Gray: '이전 단계를 먼저 사요' |
| — | `Maxed` | 모든 단계 구매 | 마지막 카드가 `Equipped` | `HintLine`에 `shop.state.maxed` |

- **1주 차 처음 상태**: 곡괭이는 1(`Equipped`)·2(`Next`)·3(`Soon`), 가방은 1(`Equipped`)·2(`Next`)·3(`LockedOrder`)·4(`Soon`). **아직 안 열린 존의 카드는 첫 한 장만 `Soon`으로 보이고 나머지는 숨긴다**(스크롤 길이와 스포일러를 줄인다).
- `Next`/`NextShort`는 한 탭에 최대 1장이다. 열릴 때 스크롤러가 그 카드를 가운데로 0.3초(Quad Out) 끌어온다.

#### 5.7.5 표시 값 계산

값은 **`Config`에서 읽고**, 서버 값을 따로 계산해 믿지 않는다.

| 표시 | 공식 |
|---|---|
| 곡괭이 `데미지` (`StatA`) | `Config.Pickaxes[t].Damage` (기획안 4, 8) — 근력 보정은 1주 차에 없다 |
| `간격` (`StatB`) | `Config.Pickaxes[t].Interval` (0.50, 0.48). 변화량은 쓰지 않는다(작아서 의미가 적다) |
| `초당` (`StatC`) | `round(Damage / Interval)` (기획안 표의 8, 17) |
| 변화량 `(+4)`, `(+9)` | 다음 단계 값 − 현재 단계 값. GreenInk. `Next`/`NextShort` 카드에만 붙는다 |
| 타수 | 현재 존 광석마다 `hits(t, o) = ceil(o.Hp / Damage_t)`. 현재 → 다음에서 **줄어드는 광석**만 비교. 일반 광석이 1타가 되면 `EffectChip` '돌 한 방!' |
| 가방 `용량` | `Config.Bags[t].Capacity` (10, 13, 16). 펫·패스 보너스는 가방 바에서만 반영 |
| `운반` | `floor(용량 / 현재 존 일반 광석 무게)` → '돌 13개 운반' |
| 가격 | `Config.Pickaxes[t].Price`, `Config.Bags[t].Price` → `Format.coins` |

예: 곡괭이 2단계 카드는 '데미지 8 (+4) / 간격 0.48초 / 초당 17 (+9)'이고, 돌 HP 8이므로 2타 → 1타가 되어 칩 '돌 한 방!'이 붙는다(석탄 28 HP는 7타 → 4타, 구리 80 HP는 20타 → 10타).

#### 5.7.6 구매 흐름

1. 구매 버튼 탭 → 카드 `pending`(버튼 안에 점 3개 애니메이션, 다른 구매 버튼 잠금) → `BuyUpgrade(kind, tier)` 요청(§7.3).
2. **성공**: 카드 흰 번쩍 0.1초 + '구매 완료!' 스탬프(−4°, 스케일 1.4→1, 0.25초 Back Out), `ui_buy`, 코인 `−N`을 **즉시** 반영(§5.1), 카드 상태를 다시 계산(구매한 카드가 `Equipped`, 다음 카드가 `Next`로 승격, 스크롤러가 새 `Next`로 0.3초 이동), 토스트 `toast.buy_ok`. 곡괭이는 손에 든 모델이 바뀌는 월드 연출(개발·아트). 상점은 **열린 채** 둔다.
3. **실패**: 아래 표. 3초 안에 응답이 없으면 `toast.buy_fail`로 풀고 `pending`을 해제한다.

| 사유(제안) | 처리 |
|---|---|
| `NotEnoughCoins` | 버튼 `Shake`, `ui_deny`, 토스트 `toast.not_enough_coins`(필요 금액) |
| `WrongOrder`, `AlreadyOwned` | 조용히 카드 상태를 서버 값으로 다시 계산한다(UI가 앞서 있었던 것) |
| `ZoneLocked` | 토스트 `shop.state.locked_zone` |
| `Busy` | 토스트 `toast.busy` |
| 그 밖 | 토스트 `toast.buy_fail` |

- 확인 창은 없다(코인 구매는 한 번 탭). 로벅스 구매는 이후 Roblox 결제 창이 확인을 맡는다.

#### 5.7.7 상점 버튼과 배지

- `ShopButton`: Plate Gold 56×62. 위에 `Shop` 아이콘 36, 아래 라벨 `상점`(Caption 12 Ink).
- **배지 `!`**: Red 원 18×18, 오른쪽 위. 조건은 곡괭이 또는 가방의 '다음' 단계가 열려 있고 `Coins ≥ 가격`이며 그 단계를 아직 알린 적이 없을 때다. `Pulse` 3번 뒤 정지. 상점을 열면 그 '살 수 있는 상태'는 알린 것으로 치고 끈다(`lastNotifiedKey = kind..tier`). 새로 살 수 있는 것이 생기면 다시 켠다.
- 목표 트래커의 현재 단계가 '구매' 단계이면 배지를 강제로 켠다.

#### 5.7.8 데이터로 늘어나는 탭

```lua
-- ShopController가 읽는 탭 표(제안). 탭을 늘리려면 한 줄 추가한다.
local TABS = {
	{ id = "pickaxe", labelKey = "shop.tab.pickaxe", icon = "Pickaxe", source = Config.Pickaxes, attr = "PickaxeTier", kind = "ladder" },
	{ id = "bag",     labelKey = "shop.tab.bag",     icon = "Bag",     source = Config.Bags,     attr = "BagTier",     kind = "ladder" },
	-- 이후: { id = "pet", kind = "gacha" }, { id = "pass", kind = "robux" } ...
}
```

- 탭이 4개를 넘으면 `TabRail`이 세로로 스크롤한다.
- `CardScroller`: `ScrollingDirection = X`, `AutomaticCanvasSize = X`, `ScrollBarThickness = 0`.
- 게임패드: 카드·탭은 `Selectable`, 십자키로 이동, A로 구매, B로 닫기. `SelectionImageObject`는 금색 둥근 테두리.

### 5.8 첫 15분 목표 트래커 (P0)

#### 5.8.1 구조

```
ObjectiveCard (Plate Navy, 208×36 접힘 / 최대 120 펼침, Position (0,12, 0.28,0))
├─ Header      Frame, 높이 22
│   ├─ Badge     TextLabel Caption 12 Gold Bold  "목표 3/9"
│   └─ Chevron   TextButton 시각 28×28 + 히트 44×44, 도형 화살표 (접기/펼치기)
├─ StepText    TextLabel Label 16 White, 최대 2줄, TextWrapped
├─ Row3        진행량이 있는 단계는 Progress(Track 12dp + Fill Green + Caption "3/5"), 없으면 NextPreview(Caption 12 Slate "다음: 천 가방 사기")
└─ Footer      Frame, 높이 28
    ├─ RewardChip  Plate Gold 작은 칩: Coin 14 + "+20"
    └─ ActionChip  TextButton 시각 28 + 히트 44: 길 안내 단계는 '길 안내' 토글, 구매 단계는 '상점 열기'
```

- **펼침 약 120dp** = 위 여백 8 + Header 22 + StepText 34 + Row3 14 + Footer 28 + 요소 간격 8 + 립 5. **접힘 36dp** = 한 줄: `3/9` + 현재 문구 한 줄(Bold 14, 말줄임) + Chevron.
- 눌러서 동작하는 곳은 `Chevron`과 `ActionChip`뿐이다. 카드 나머지는 `Active = false`라 이동 스틱·카메라 입력을 막지 않는다.
- 접힘 상태는 세션 동안 기억한다. 새 단계가 시작되면 접혀 있어도 3초 자동으로 펼친다.

#### 5.8.2 연출

| 이벤트 | 연출 |
|---|---|
| 새 단계 시작 | 이전 문구가 왼쪽으로 밀려 나가고 새 문구가 오른쪽에서 들어온다(0.25초). 카드 `Bump` 1회 |
| 진행량 증가 | `Progress` `BarFill`, 숫자 `Bump` |
| 단계 완료 | ①`Fill` 100% + `Check` 팝 ②카드에 흰 띠가 좌→우로 훑는다(0.4초) ③`goal_done` ④목표 달성 배너(§5.10.2) ⑤보상은 `CoinPill`에서 `+N` ⑥0.6초 뒤 다음 단계 시작 |
| 전체 완료 | 종료 카드(아래) |

#### 5.8.3 1주 차 목표 단계 (9단계)

기획안 '첫 15분 흐름' 중 1주 차에 있는 단계만 담았다. 보상 열은 **초안**이고 합계는 기획안의 '튜토리얼 퀘스트 보상 약 100코인'에 맞췄다(PM·경제 확정 필요, §12).

| # | id | 문구 키 | 진행 표시 | 완료 조건(서버) | 안내 | 보상(초안) | 기획안 근거 |
|---|---|---|---|---|---|---|---|
| 1 | `first_ore` | `obj.first_ore` | 돌 n/3 | 광석 3개 채굴 | `node` 핀 + 가장자리 화살표 → `TutorialNode` | 10 | 0분: 화살표가 입구의 돌을 가리킨다 |
| 2 | `fill_bag` | `obj.fill_bag` | 가방 `BagKg/BagCapacity` | `BagFull` 최초 | 없음 | 5 | 0~1분 |
| 3 | `first_sell` | `obj.first_sell` | 없음 | 최초 판매 | `merchant` 비콘 + 핀 + 화살표 | 10 | 1분: 첫 판매 |
| 4 | `buy_bag2` | `obj.buy_item` (천 가방) | 가격 칩 15 | `BagTier ≥ 2` | 상점 버튼 배지 + 카드 `Next` | 10 | 1분: 천 가방 15코인 |
| 5 | `buy_pick2` | `obj.buy_item` (돌 곡괭이) | 가격 칩 25 | `PickaxeTier ≥ 2` | 〃 | 15 | 2분: 돌 곡괭이 25코인 |
| 6 | `one_hit` | `obj.one_hit` | 없음 | 한 방 컷 최초(`oneShot`) | 없음 | 10 | 2분: 돌이 한 방에 깨지는 첫 쾌감 |
| 7 | `buy_bag3` | `obj.buy_item` (가죽 가방) | 가격 칩 80 | `BagTier ≥ 3` | 〃 | 20 | 8분: 가죽 가방 80코인 |
| 8 | `deep_copper` | `obj.deep_copper` | 구리 n/3 | 구리 3개 채굴 | `deep` 비콘 + 핀 + 화살표 → `GuideDeep` | 20 | 8분: 심층 구리 채광 퀘스트 |
| 9 | `save_portal` | `obj.save_portal` (400) | 코인 n/400 | `Coins ≥ 400` 최초 | 없음 | 0 | 15분: 포탈 2 해금 400코인(총 Lv 10 조건은 2주 차) |

- 1주 차에 **없는** 단계: 5분의 '집·러닝머신·벤치프레스 안내, 기구 Lv2, 기구 속도 ×2 상품 노출', 0분의 '튜토리얼 펫', 15분의 '총 Lv 10 조건'. 모두 2주 차 이후 시스템이다.
- 단계 9가 이 구간의 **저축 목표**다. 8분 이후 살 것이 없어지는 빈 구간을 400코인 모으기로 채운다. 달성하면 토스트 `toast.soon_zone`('다음 지역은 곧 열려요!')과 종료 카드가 뜬다(§12 질문 3).
- **종료 카드**: 트래커가 `obj.done_all` + `obj.save_portal.sub` 칩으로 바뀌고 5초 뒤 접힌다. `TutorialStep = 10`(완료). 이후에는 일일 퀘스트 요약으로 소스를 바꾼다(§9).

#### 5.8.4 안내 연동과 서버 계약

- 각 단계의 `guide`(종류·태그)를 `GuideController.setTutorialTarget(kind, tag)`로 넘기고, 단계가 끝나면 해제한다. `ActionChip`의 '길 안내' 토글은 설정의 `GuideArrow`와 같은 값이다.
- 단계 정의(문구 키, 목표 수, 안내, 보상)는 `Config.Objectives` 한 표에 두고 서버·클라가 같이 읽는다. 완료 판정과 보상 지급은 **서버**가 한다.
- 서버 어트리뷰트 `TutorialStep`(1~9, 완료는 10), `TutorialProgress`와 완료 이벤트 `ObjectiveDone(stepId, reward)`(§7).
- 진행은 프로필에 저장한다(`Data.Tutorial.Step`). 이미 조건을 만족한 단계는 서버가 지나가며 보상을 준다(계정당 1회).
- 각 단계는 분석의 온보딩 퍼널 단계와 1:1이다(§7.7).

#### 5.8.5 첫 60초 스토리보드 (검수·QA용)

위 규칙이 합쳐졌을 때 한 판이 이렇게 흘러야 한다. 시뮬레이션 수치(돌 1코인·1kg·HP 8, 낡은 곡괭이 4데미지 0.5초, 작은 주머니 10kg)와 §5.8.3 보상 초안을 썼다.

| 시각 | 플레이어 | 화면에서 일어나는 일 |
|---|---|---|
| 0:00 | 접속 | `Loading`이 1초 이상 보이고 0.4초 페이드로 사라진다 |
| 0:03 | 스폰 | 코인 0, 가방 `0 / 10 kg`(Green). 목표 1 '화살표를 따라 돌을 캐요' 카드가 들어온다. 첫 돌에 핀 + 가장자리 화살표. 터치는 ActionButton 위 말풍선, PC는 하단 키 칩 |
| 0:10 | 돌 앞에서 누르고 있기 | 힌트 사라짐, HP 바, 스윙 펄스, 데미지 숫자 `-4` |
| 0:12 | 첫 돌이 깨짐(2타) | 광석 칩이 가방으로 날아가고 `1 / 10 kg`. 목표 진행 1/3 |
| 0:20 | 돌 3개 | 목표 1 완료(+10): 달성 배너, 코인 `+10`. 목표 2 '가방을 가득 채워요'로 넘어간다 |
| 0:28 | 가방 7 / 10 | 바가 Gold, 이동 감속 칩 `이동 −34%`(7/10 × 49%) |
| 0:35 | 가방 10 / 10 | 바 Red + '가득!', 배너 '가방 가득!', ActionButton 빨강. 목표 2 완료(+5) → 목표 3 '상인에게 광석을 팔아요' + 상인 비콘·핀·화살표 |
| 0:45 | 상인 12스터드 안 | 비콘·화살표 꺼지고 핀이 '여기서 팔아요', ActionButton이 초록 '판매'(+10) |
| 0:46 | 탭 | 영수증 `돌 ×10 +10`, 코인 날아감, 코인 15 → 25. 목표 3 완료(+10) → 코인 35 |
| 0:50 | 목표 4 '상점에서 천 가방 사기' | 상점 버튼에 `!` 배지 맥동, 트래커에 '상점 열기' 칩 |
| 0:55 | 상점 열기 | '가방' 탭이 먼저 열리고 천 가방 카드가 `다음!`으로 가운데에 와 있다(용량 13kg (+3), 돌 13개 운반, 가격 15) |
| 1:00 | 구매 | 코인 35 → 20, '구매 완료!' 스탬프, 가방 바 용량이 `13 kg`으로 바뀐다. 목표 4 완료(+10) → 목표 5 '상점에서 돌 곡괭이 사기' |

### 5.9 설정 (P0 일부, 이펙트 줄이기 자리)

`SettingsButton`(SideMenu 위쪽)으로 연다. 패널 420×288dp, Plate Cream.

```
Panel (Plate Cream, 420×288)
├─ Header   44dp: Title "설정" + CloseButton
├─ Rows     ScrollingFrame 세로, 행 높이 48, 간격 8, 좌우 패딩 12 (한 번에 약 4행이 보이고 위에서부터 P0 순서)
│   ├─ Row_LowFx       토글   이펙트 줄이기          (P0, 동작)
│   ├─ Row_Sfx         토글   효과음                 (P0)
│   ├─ Row_Language    분할   언어 자동/한국어/English (P0)
│   ├─ Row_Guide       토글   길 안내 표시           (P0)
│   ├─ Row_UiScale     분할   UI 크기 작게/보통/크게   (P1)
│   ├─ Row_ButtonSize  분할   채굴 버튼 크기 보통/크게  (P1, 터치일 때만 보임)
│   ├─ Row_Music       토글   배경음악  '준비 중'     (P2, 비활성)
│   └─ Row_LeftHand    토글   왼손 모드 '준비 중'      (P2, 비활성)
└─ Footer   28dp: "빌드 v0.1 · 서버 ab12cd"  (Caption 12 GrayDeep, game.JobId 앞 6자 — 15분 테스트 기록과 대조용)
```

- **토글**: Plate 56×28 알약 + 원형 손잡이. 켬 Green, 끔 Gray. 탭하면 손잡이가 0.12초 이동한다. 행 전체(높이 48)가 히트 영역이다.
- **분할 컨트롤**: 3칸이 이어진 알약(칸 높이 36, 히트는 행 높이 48), 선택된 칸이 Gold.
- **비활성(P2) 행**: 전체 60% 투명 + `common.soon` 배지. 눌러도 변화는 없고 `ui_deny`만 낮게.
- 값 기본: `LowFx = false`, `Sfx = true`, `Music = true`, `UiScale = 1.0`, `ActionButtonScale = 1.0`, `LeftHanded = false`, `Language = "auto"`, `GuideArrow = true`.

**이펙트 줄이기를 켜면**

| 항목 | 기본 | LowFx |
|---|---|---|
| 날아가는 코인·광석 칩 | 코인 3~14개 / 광석 칩 | 없음(숫자만 갱신) |
| 판매 영수증 | 행이 0.12초 간격으로 등장 | 한 번에 표시 |
| 코인 카운트업 | 0.35~1.0초 | 즉시 + `Bump` 1회 |
| 맥동(`Pulse`) | 3번 반복 | 정지(정적 강조) |
| `Shake`, 화면 플래시 | 사용 | 끔 |
| 안내 비콘, 타깃 링 | 투명도 맥동 | 정적 |
| 떠오르는 숫자 | 매 타격 + 스파크 | 매 타격(스파크 없음, 이동 거리 절반) |
| 모달 전환 | `PopIn` 0.22초 | 페이드 0.1초 |
| 월드 파티클(개발·아트) | 기본 | `UIState.lowFx`를 읽어 절반 이하로 줄인다 |
| 자동 제안(P2) | | 평균 프레임이 낮으면 토스트로 켜기를 권한다 |

**저장**: 값이 바뀌면 클라이언트가 `SettingsSet(key, value)`를 보내고, 서버가 허용 키와 값 범위만 검증해 `Data.Settings`에 저장한다. 접속하면 서버가 `Settings`를 어트리뷰트로 채워 준다(§7.5). 프로필 템플릿에 `Settings` 자리를 지금 만들어 두면 이후 설정이 늘어도 마이그레이션이 필요 없다(`Reconcile`이 새 키를 채운다).

### 5.10 공통 요소

#### 5.10.1 토스트 (`Toasts`, P0)

| 종류 | 바탕 | 아이콘 | 쓰는 곳 |
|---|---|---|---|
| `info` | Navy | Sky 점 | 안내 |
| `success` | Green(글자 Ink) | `Check` | 구매 완료 |
| `warn` | Gold(글자 Ink) | 느낌표 도형 | 코인 부족 |
| `error` | Red | 느낌표 도형 | 실패 |
| `goal` | Gold | `Check` + 보상 칩 | 목표 달성(§5.10.2) |
| `banner` | Red 또는 Gold, 76dp | 종류별 | 가방 가득, 다음 지역 안내 |

- 작은 토스트 240×36(Plate), 아이콘 16 + 텍스트 Bold 14 한 줄(말줄임). `SlideDown`, 2.2초 표시. 배너는 2.6초.
- **큐**: 동시에 최대 3개(배너 포함). 같은 키는 1.5초 안에 합친다(중복 제거). 우선순위는 `error` > `banner` > `goal` > `success` > `warn` > `info`. 더 높은 것이 오면 가장 오래된 낮은 것을 밀어낸다.
- 서버가 보내는 일반 알림 `Notify(kind, key, params)`도 같은 큐를 쓴다.

#### 5.10.2 목표 달성 배너

Plate Gold 240×56: `Check` 아이콘 + '목표 달성!'(Label 16 Ink) + 보상 칩 `+20`. 2.2초. 영수증·구매 연출과 겹치면 0.6초 뒤로 민다.

#### 5.10.3 로딩 화면 (`Loading`, P0)

- 구성: 배경 Navy→NavyDeep `UIGradient`, 워드마크(§3.9), 스피너(`Coin` 아이콘이 팽이처럼 도는 연출: 가로 스케일 1→−1 반복 1.2초), 팁 한 줄(4개 순환, 3초 간격, Body 14 Slate), 아래에 `빌드 v0.1`(Caption).
- **닫히는 조건**: `DataLoaded == true` + 캐릭터 스폰 + HUD 준비 완료 + 최소 표시 1.0초. 0.4초 페이드.
- 10초가 넘으면 `loading.slow` 문구를 덧붙인다. 저장 불러오기에 실패하면 서버가 `Kick`하고 메시지는 `kick.load_failed`(서버는 `player.LocaleId`로 한국어/영어를 고른다).
- 로딩 중에는 입력을 받지 않는다(`Active = true`로 덮는다).
- P2: `ReplicatedFirst`에서 더 일찍 띄우는 로딩 화면.

#### 5.10.4 깊이 칩 (`DepthChip`, P1)

- 3칸 알약 `입구 / 중층 / 심층`, 각 칸 66×20. 현재 칸은 Gold 면 + Ink 글자, 나머지는 NavyDeep + Slate 글자. 칸이 바뀔 때 `Bump`.
- 판정: 상인(태그 `ZoneEntrance`)까지의 거리 `d`로 `d < 90` 입구, `d < 185` 중층, 그 이상 심층. 기획안의 평균 거리 50/130/240스터드의 중간값이고 `Config.UI.Depth`로 조정한다(레벨 디자인과 합의 필요, §12).
- 목적: 기획안의 유일한 전략 결정('얼마나 깊이 들어갈까')을 늘 화면에 보이게 한다. 단계 8(심층 구리)에서 특히 쓸모 있다.

#### 5.10.5 존 도착 배너 (P2)

존 입장 시 큰 토스트로 존 이름('초원 채석장')을 보여 준다. 배너 템플릿을 재사용하고 키는 `zone.enter`.

---

## 6. GUI 계층과 소유자

### 6.1 ScreenGui 목록

공통 속성: `ResetOnSpawn = false`, `ZIndexBehavior = Sibling`, `AutoLocalize = false`, `IgnoreGuiInset`은 건드리지 않는다. 각 ScreenGui는 자기 컨트롤러 `LocalScript`를 자식으로 갖고(`StarterGui/<이름>/<이름>Controller`), 안에 `Templates`(Folder)와 `Canvas`(Frame)를 둔다. Roblox 기본 UI(상단바, 채팅)는 항상 PlayerGui 위에 그려진다.

| ScreenGui | DisplayOrder | ScreenInsets | 처음 `Enabled` | 컨트롤러 | 내용 |
|---|---|---|---|---|---|
| `Hud` | 10 | CoreUISafeInsets | true | `HudController` | StatusBlock, ObjectiveCard, SideMenu, ActionButton, DepthChip, TouchHint, KeyHint |
| `HudFx` | 20 | CoreUISafeInsets | true | `FxController` | EdgeArrow, FlyLayer, ScreenFlash |
| `ModalDim` | 39 | None | false | `ModalManager` | Dimmer |
| `Shop` | 40 | CoreUISafeInsets | false | `ShopController` | Panel |
| `Settings` | 50 | CoreUISafeInsets | false | `SettingsController` | Panel |
| `Toasts` | 60 | CoreUISafeInsets | true | `ToastController` | ToastStack (**모달 위**에 떠야 상점 안의 '코인이 부족해요'가 보인다) |
| `Dialog` (예약) | 70 | CoreUISafeInsets | false | (이후) | 확인 창 |
| `Loading` | 100 | None | true | `LoadingController` | 로딩 화면 |

### 6.2 인스턴스 계층

`Plate`(§3.3)로 표시한 것은 Base·Face·Gloss 구조를 따른다. 이름은 PascalCase이고 아래 이름 그대로 쓴다. 컨트롤러는 `FindFirstChild`/`WaitForChild`로 이 이름들에 붙는다.

**Hud**

```
Hud (ScreenGui, DisplayOrder 10)
├─ HudController                 LocalScript
├─ Templates                     Folder (런타임 복제용, 화면에 그려지지 않음)
└─ Canvas                        Frame, Size = fromScale(1/s, 1/s), 투명, Active = false
    ├─ Scale                     UIScale
    ├─ StatusBlock               Frame, 투명, AnchorPoint (0.5,0), 232×106
    │   ├─ CoinPill              Plate Navy 232×40
    │   │   ├─ CoinIcon
    │   │   ├─ Amount
    │   │   └─ DeltaPop
    │   ├─ BagBar                Plate Navy 232×34
    │   │   ├─ BagIcon
    │   │   └─ Track ─ Fill (─ Gloss) · Label
    │   └─ SlowChip              Plate Navy 128×20, 평소 숨김 ─ Text
    ├─ ObjectiveCard             Plate Navy 208×36~120
    │   ├─ Header ─ Badge · Chevron
    │   ├─ StepText
    │   ├─ Row3 ─ Progress (Track · Fill · Count) / NextPreview
    │   └─ Footer ─ RewardChip · ActionChip
    ├─ SideMenu                  Frame 56×132, UIListLayout(세로, 아래 정렬, 간격 8)
    │   ├─ SettingsButton        Plate Navy 56×62 ─ Icon(Gear) · Label
    │   └─ ShopButton            Plate Gold 56×62 ─ Icon(Shop) · Label · Badge
    ├─ ActionButton              (§5.3.2) 터치 전용
    ├─ DepthChip                 200×24 ─ Seg_Entrance · Seg_Middle · Seg_Deep   (P1)
    ├─ TouchHint                 Plate Navy 130×30 ─ Text · Pin                   (터치)
    └─ KeyHint                   Plate Navy 최대 320×28 ─ KeyCap(Plate Cream) · Label   (PC·패드)
```

**HudFx**

```
HudFx (ScreenGui, DisplayOrder 20)
├─ FxController                  LocalScript
├─ Templates                     Folder ─ FlyingCoin(Coin 20×20) · OreChip(16×16)
└─ Canvas ─ Scale
    ├─ EdgeArrow                 Frame 44×44, 평소 숨김 ─ Pin 모양 · DistLabel
    ├─ FlyLayer                  Frame 전체 크기, 투명 (날아가는 코인·칩이 여기에 복제된다)
    └─ ScreenFlash               Frame 전체 크기, White, 투명 1 (한 방 컷 0.08초 번쩍, LowFx는 끔)
```

**Toasts**

```
Toasts (ScreenGui, DisplayOrder 60)
├─ ToastController               LocalScript
├─ Templates                     Folder ─ ToastSmall(240×36) · ToastBanner(240×76) · ToastGoal(240×56)
└─ Canvas ─ Scale
    └─ ToastStack                Frame, AnchorPoint (0.5,0), Position (0.5,0,0,122), 폭 240, 높이 자동,
                                 UIListLayout(세로, 가운데, 간격 6)
```

**ModalDim**

```
ModalDim (ScreenGui, DisplayOrder 39, ScreenInsets = None, Enabled = false)
├─ ModalManager                  LocalScript
└─ Dimmer                        TextButton 전체 크기, Ink, 투명 0.45, Text = "", AutoButtonColor = false, Active = true
```

**Shop**

```
Shop (ScreenGui, DisplayOrder 40, Enabled = false)
├─ ShopController                LocalScript
├─ Templates                     Folder ─ ItemCard(§5.7.3) · TabButton
└─ Canvas ─ Scale
    └─ Panel                     Plate Cream 640×320, AnchorPoint (0.5,0.5), Position (0.5,0,0.5,0)
        ├─ Fit                   UIScale  (min(1, (캔버스폭−16)/640, (캔버스높이−16)/320))
        ├─ Header ─ Title · CoinMini (CoinIcon · Amount) · CloseButton
        ├─ TabRail               Frame + UIListLayout ─ TabButton × n
        ├─ CardScroller          ScrollingFrame ─ UIListLayout(가로) · UIPadding ─ ItemCard × n
        ├─ ScrollLeft · ScrollRight
        └─ HintLine
```

**Settings**

```
Settings (ScreenGui, DisplayOrder 50, Enabled = false)
├─ SettingsController            LocalScript
├─ Templates                     Folder ─ RowToggle · RowSegmented
└─ Canvas ─ Scale
    └─ Panel                     Plate Cream 420×288
        ├─ Fit                   UIScale
        ├─ Header ─ Title · CloseButton
        ├─ Rows                  ScrollingFrame + UIListLayout ─ Row_LowFx · Row_Sfx · Row_Language · Row_Guide ·
        │                                                        Row_UiScale · Row_ButtonSize · Row_Music · Row_LeftHand
        └─ Footer ─ VersionLabel
```

**Loading**

```
Loading (ScreenGui, DisplayOrder 100, ScreenInsets = None)
├─ LoadingController             LocalScript
└─ Canvas ─ Scale
    └─ Backdrop                  Frame 전체 크기, Navy + UIGradient, Active = true
        ├─ Wordmark              Frame ─ Line1("SIMPLE MINER") · Line2("TYCOON") · SubLabel
        ├─ Spinner               IconKit.Coin 48
        ├─ TipLabel
        └─ VersionLabel
```

**이름 규칙**: 인스턴스는 PascalCase, 월드 GUI는 `World_` 접두, 컨트롤러는 `~Controller`, 복제용 원본은 각 ScreenGui의 `Templates` 폴더, 캔버스는 `Canvas`, 스케일은 `Scale`(모달 패널 안의 축소용은 `Fit`). 숨김은 `Visible = false`(ScreenGui는 `Enabled`)로 하고 인스턴스를 지우지 않는다.

**고정 자식**: 정사각·원형 요소(`ActionButton`, 아이콘, 배지, 닫기 버튼, 토글 손잡이)에는 `UIAspectRatioConstraint`(1)가 `AspectRatio`라는 이름의 자식으로 들어간다. 판(`Plate`)에는 `UICorner`와 `UIStroke`가, 바 `Track`·`Fill`에는 `UICorner`가 자식으로 들어간다. 글자 외곽선이 필요한 TextLabel에는 `UIStroke`(`Contextual`)가 들어간다. 이 자식들은 위 트리에서 생략했다.

### 6.3 월드 GUI

플레이어 화면에만 보이는 것들이다. 클라이언트가 만든 인스턴스는 서버로 복제되지 않는다. Part는 `Workspace.ClientFx` 폴더에 둔다.

| 이름 | 종류 | 부모 | 소유 | 비고 |
|---|---|---|---|---|
| `World_NodeHp` | BillboardGui | PlayerGui 직속 | `WorldUiController` | 1개를 대상에 옮겨 붙인다 |
| `World_FloatText` | BillboardGui 풀(8) | PlayerGui 직속 | `WorldUiController` | 데미지·획득 숫자 |
| `World_TargetRing` | Part | `Workspace.ClientFx` | `WorldUiController` | P1 |
| `World_MerchantTag` | BillboardGui | PlayerGui 직속(`Adornee` = 상인) | `WorldUiController` | |
| `World_SellReceipt` | BillboardGui | PlayerGui 직속(`Adornee` = 상인) | `WorldUiController` | 판매 결과를 받아 그린다 |
| `World_GuidePin` | BillboardGui | PlayerGui 직속(`Adornee` = 목표) | `GuideController` | |
| `World_GuideBeacon` | Part | `Workspace.ClientFx` | `GuideController` | |

BillboardGui 안에도 `Scale`(UIScale)을 두고 `UIScaler`에 등록해 HUD와 같은 `s`로 키운다.

### 6.4 컨트롤러와 서비스

컨트롤러는 ModuleScript(`start()`)로 만들고 ScreenGui당 `LocalScript` 하나가 불러 쓴다(제안). 서비스는 StarterPlayerScripts 아래에 둔다.

| 이름 | 위치(제안) | 소유하는 UI | 읽는 상태(7장) | 보내는 것·부르는 것 |
|---|---|---|---|---|
| `UIBootstrap` | StarterPlayerScripts (LocalScript) | CoreGui 설정, 모듈 초기화, 로케일 | `Settings`, `LocaleId` | |
| `InputController` | StarterPlayerScripts/Services | (UI 없음) 입력 모드, 채굴 홀드, E·X·B·Y·R2 | `BagFull`, `UIState.modal` | `MineStart`, `MineStop`, keepalive |
| `UIScaler`, `TouchLayout` | ReplicatedStorage/UI | 모든 `Canvas`의 `Scale`, 터치 배치 | 뷰포트, `UIState` | |
| `HudController` | Hud | Hud 구성·가시성, 아래 서브 컨트롤러 시작 | | |
| `CoinController` | Hud (모듈) | `CoinPill` | `Coins` | |
| `BagController` | Hud (모듈) | `BagBar`, `SlowChip` | `BagKg`, `BagCapacity`, `BagFull`, `Str` | |
| `ActionController` | Hud (모듈) | `ActionButton`, `TouchHint`, `KeyHint` | `BagFull`, `BagKg`, `BagValue`, 상인과의 거리, `UIState` | `InputController`, `Sell` |
| `SideMenuController` | Hud (모듈) | `SideMenu`, 배지 | `Coins`, `PickaxeTier`, `BagTier`, `TutorialStep` | `ShopController.open`, `SettingsController.open` |
| `ObjectiveController` | Hud (모듈) | `ObjectiveCard` | `TutorialStep`, `TutorialProgress`, 이벤트 `ObjectiveDone` | `GuideController.setTutorialTarget` |
| `DepthController` | Hud (모듈) | `DepthChip` | 플레이어 위치, `ZoneEntrance`, `Config.UI.Depth` | |
| `FxController` | HudFx | `EdgeArrow`, `FlyLayer`, `ScreenFlash` | `GuideController` 결과, `UIState.lowFx` | |
| `ToastController` | Toasts | `ToastStack` | 이벤트 `Notify`, 로컬 호출 | |
| `ModalManager` | ModalDim | `Dimmer`, '모달은 하나' 규칙 | | |
| `ShopController` | Shop | Shop 전체 | `Coins`, `PickaxeTier`, `BagTier`, `Zone`, `Config` | `BuyUpgrade` |
| `SettingsController` | Settings | Settings 전체 | `Settings` | `SettingsSet` |
| `LoadingController` | Loading | Loading 전체 | `DataLoaded` | |
| `WorldUiController` | StarterPlayerScripts/Services | `World_*`(안내 제외) | 노드 어트리뷰트, 이벤트 `MineHit`, `SellResult` | |
| `GuideController` | StarterPlayerScripts/Services | `World_GuidePin`, `World_GuideBeacon`, EdgeArrow 계산 | `BagFull`, 안내 우선순위, 위치 | `FxController.setEdgeArrow` |
| `Telemetry` (스텁) | ReplicatedStorage/UI | | | 이벤트 기록(§7.7) |

### 6.5 구현 메모 (자주 밟는 함정)

1. 입력을 받는 것만 `Active = true`(버튼류). HUD 판과 장식은 전부 `Active = false`여야 이동 스틱·카메라 드래그가 막히지 않는다.
2. 버튼은 `TextButton`/`ImageButton`, `AutoButtonColor = false`, `Text = ""`. 눌림 연출은 `Tap` 토큰으로 직접 만든다.
3. 어트리뷰트 변경 신호는 **값이 같으면 발생하지 않는다**. 시작할 때 초기값을 한 번 직접 읽고 나서 신호를 연결한다.
4. UI는 폴링하지 않는다(어트리뷰트 신호와 리모트로만 갱신). 예외는 `GuideController`의 30Hz 갱신 하나와 대상 선택 10Hz.
5. Tween은 새로 만들기 전에 이전 것을 `Cancel`하고, 컴포넌트가 사라질 때도 정리한다.
6. `StarterGui:SetCoreGuiEnabled`는 시작 직후 실패할 수 있다. `pcall`로 감싸고 몇 번 재시도한다.
7. 곡괭이를 `Tool`로 쓰면 `ManualActivationOnly = true`.
8. `Highlight`는 클라이언트에서 동시에 255개까지만 그려진다(`Enabled = false`여도 한 칸을 쓴다). 월드의 툰 외곽선과 같이 쓰는 한도다.
9. `ViewportFrame`은 만들 때 한 번만 채우고, 카메라·조명은 공용 함수로 맞춘다. 동시에 4개 이하.
10. 같은 값이 여러 곳에서 바뀌는 상태(입력 모드, 모달, LowFx, 로케일, 스케일)는 `UIState` 한 곳에서만 쓰고 다른 곳은 구독한다.
11. 화면 좌표 변환은 §5.5.2의 `WorldToViewportPoint − Canvas.AbsolutePosition` 방식을 쓴다. 인셋 때문에 어긋나면 이 변환부터 확인한다.
12. 모든 글자 크기·위치는 캔버스 dp다. 코드에 픽셀 숫자를 직접 쓰지 말고 `Theme`·`Config.UI`의 값을 쓴다.

---

## 7. 상태·원격 계약 (UI가 읽는 것)

이름은 **제안**이다. 개발팀이 정하면 이 표를 고친다. 규칙은 하나다. **UI는 값을 계산해서 믿지 않고 서버 값을 보여 준다.** 표시용 계산(타수, 감속 %, 가격 표기)만 `Config` 공식으로 한다.

### 7.1 Player 어트리뷰트 (서버가 쓰고 클라이언트가 읽는다)

CEO 초안(`RebirthStars`)이 이미 `Rebirths` 어트리뷰트를 쓰므로 같은 방식이다.

| 이름 | 타입 | 뜻 | 읽는 UI |
|---|---|---|---|
| `DataLoaded` | boolean | 프로필 로드 완료 | `Loading` |
| `Coins` | number | 보유 코인 | CoinPill, Shop, SideMenu 배지, 목표 9 |
| `BagKg` | number | 현재 적재 무게(kg) | BagBar, ActionButton, 목표 2 |
| `BagCapacity` | number | **실제** 용량(가방 × (1 + 펫 + 패스)) | BagBar, Shop |
| `BagValue` | number | 지금 팔면 받는 코인(서버 계산, 보너스 포함) | ActionButton, KeyHint |
| `BagFull` | boolean | 서버가 더 못 담는 상태 | BagBar, 배너, 안내, ActionButton |
| `PickaxeTier` | number | 상점 곡괭이 단계(1~16) | Shop, SideMenu 배지 |
| `BagTier` | number | 가방 단계(1~14) | Shop, SideMenu 배지 |
| `Zone` | number | 현재 존 번호(1주 차 1) | Shop(광석 표), Strings(존 이름) |
| `Str` | number | 근력 레벨(1주 차 1) | SlowChip 감속 % |
| `TutorialStep` | number | 현재 목표 단계(완료 10) | ObjectiveCard, 힌트, 상점 기본 탭 |
| `TutorialProgress` | number | 현재 단계 진행량 | ObjectiveCard |
| `Settings` | 문자열(JSON) 또는 개별 `Setting_*` | 저장된 설정 | SettingsController |
| `Rebirths` | number | 환생 횟수(이후) | ★ 배지, 이름표 |

### 7.2 월드 어트리뷰트와 태그

| 대상 | 이름 | 뜻 | 읽는 UI |
|---|---|---|---|
| 노드(Model) | 태그 `MineNode` | 채굴 가능 노드 | 대상 선택 |
| 노드 | `NodeId`(string), `OreId`(string), `Grade`(1~3) | 식별·종류·등급 | HP 바 이름·색 |
| 노드 | `Hp`, `MaxHp`(number) | 서버가 타격마다 갱신 | HP 바 |
| 노드 | `Weight`(number, kg) | 광석 무게 | 획득 숫자 |
| 상인 | 태그 `Merchant` | 판매 상대 | 판매, 안내 |
| 존 입구 | 태그 `ZoneEntrance` | 깊이 판정 기준점 | DepthChip |
| 첫 돌 | 태그 `TutorialNode` | 목표 1의 안내 대상 | 안내 |
| 심층 표시점 | 태그 `GuideDeep` | 목표 8의 안내 대상 | 안내 |

레벨 디자인 요청: 위 태그를 붙인 오브젝트를 존 1에 둔다. 상인과 가장 가까운 노드는 25스터드 이상 떨어뜨린다(판매 모드와 채굴 모드가 겹치지 않게).

### 7.3 리모트 메시지

종류(RemoteEvent / RemoteFunction)는 개발팀이 고른다. UI가 필요로 하는 **필드만** 고정한다.

| 방향 | 이름 | 필드 | 뜻 |
|---|---|---|---|
| C→S | `MineStart` | `nodeId` | 이 노드를 캐기 시작 |
| C→S | `MineStop` | — | 홀드 종료 |
| C→S | (keepalive) | — | 홀드 중 0.5초마다. 1초 없으면 서버가 종료 |
| C→S | `Sell` | — | 판매 요청. 결과는 `SellResult` |
| C→S | `BuyUpgrade` | `kind`(`"pickaxe"`/`"bag"`), `tier` | 구매. 결과 `{ ok, reason }` |
| C→S | `SettingsSet` | `key`, `value` | 설정 저장(서버가 허용 키·범위 검증) |
| S→C | `MineHit` | `nodeId`, `damage`, `hpAfter`, `broke`, `oneShot` | 타격 결과. 숫자·HP 바·한 방 연출 |
| S→C | `SellResult` | `ok`, `reason?`, `total`, `items = {{ ore, count, coins }...}` | 판매 결과. 영수증 |
| S→C | `ObjectiveDone` | `stepId`, `reward` | 목표 달성 연출 |
| S→C | `Notify` | `kind`, `key`, `params` | 일반 토스트 |

- `oneShot`: 가득 찬 HP의 노드를 한 번의 타격으로 깬 경우 true.
- 응답이 3초 안에 안 오면 UI는 실패로 풀고(`toast.buy_fail` 등) 서버 값을 다시 읽는다.

### 7.4 Config에서 읽는 것

UI 숫자도 코드가 아니라 `Config`에 둔다(개발팀 규칙: 숫자는 모두 Config).

```lua
-- ReplicatedStorage/Config (UI가 읽는 부분, 제안)
Config.Pickaxes[tier] = { NameKey, Damage, Interval, Price, Zone }   -- 기획안 곡괭이 표
Config.Bags[tier]     = { NameKey, Capacity, Price, Zone }            -- 기획안 가방 표
Config.Ores[oreId]    = { NameKey, Grade, Hp, Weight, Value, Zone }   -- 기획안 광물 표
Config.ZoneEnabled[zone] = true/false                                   -- 1주 차는 1만 true
Config.Mining   = { Range = 10, TargetCone = 120, Hysteresis = 2, Keepalive = 0.5 }
Config.Merchant = { SellRange = 12 }
Config.Weight   = { Max = 0.5, K = 50 }                                 -- 감속 P = Max × K / (K + Str)
Config.Objectives = { ... }                                              -- §5.8.3 표
Config.UI = {
	Bag   = { WarnAt = 0.60, HeavyAt = 0.90, SlowChipMinPct = 5 },
	Depth = { MiddleFrom = 90, DeepFrom = 185 },                         -- 스터드, 상인 기준
	Toast = { Duration = 2.2, BannerDuration = 2.6, MaxVisible = 3, Dedupe = 1.5 },
	Count = { Min = 0.35, Max = 1.0 },
	Guide = { NearHide = 14, MetersPerStud = 0.28, EdgeFps = 30 },
	Fx    = { FloatTextPool = 8, FlyingCoinPool = 16, CoinsPerSellMax = 14 },
}
```

### 7.5 프로필에 필요한 자리 (ProfileStore 템플릿)

지금 자리를 만들어 두면 이후 시스템이 붙어도 데이터 마이그레이션이 필요 없다(`Reconcile`이 새 키를 채운다).

| 키 | 내용 | 1주 차에서 하는 일 |
|---|---|---|
| `Settings` | `{ LowFx, Sfx, Music, UiScale, ActionButtonScale, LeftHanded, Language, GuideArrow }` | 설정 저장 |
| `Tutorial` | `{ Step, Progress }` | 목표 진행 저장 |
| `Seen` | `{ OneHit, BagFull, ShopIntro }` (한 번만 보여 줄 연출 기록) | 첫 한 방 토스트 등 |

### 7.6 UIState (클라이언트 로컬)

한 모듈이 가진다. 다른 컨트롤러는 읽고 구독만 한다.

| 필드 | 값 | 바뀌는 때 |
|---|---|---|
| `inputMode` | `"Touch"`, `"MouseKeyboard"`, `"Gamepad"` | 마지막 입력 장치가 바뀔 때 |
| `modal` | `nil` 또는 `"Shop"`, `"Settings"` | `ModalManager` |
| `lowFx` | boolean | 설정 |
| `locale` | `"ko"`, `"en"` | 설정 또는 `LocalizationService.RobloxLocaleId`(자동) |
| `userScale` | 0.9 / 1.0 / 1.15 | 설정 |
| `displayCoins` | number | `CoinController`(카운트업 값) |
| `guideTarget` | 종류·태그·우선순위 | `GuideController` |

### 7.7 분석 이벤트 (스텁 → 이후 AnalyticsService)

UI는 지금부터 `Telemetry.ui(name, fields)`만 부르고, 안은 비워 둔다. 나중에 `AnalyticsService`를 붙일 때 UI 코드는 그대로다.

| 이벤트 | 시점 | 이후 연결 |
|---|---|---|
| `tutorial_step(id, index)` | 목표 단계 시작·완료 | `LogOnboardingFunnelStepEvent`(1~9단계) |
| `shop_open(tab, source)` | 상점 열림(버튼·키·트래커) | `LogFunnelStepEvent`(상점 진입) |
| `shop_buy_attempt(kind, tier)` / `shop_buy_ok` / `shop_buy_fail(reason)` | 구매 시도·결과 | `LogFunnelStepEvent`(구매), `LogEconomyEvent` |
| `bag_full_shown` | 배너 표시 | |
| `sell_press`, `sell_ok(total)` | 판매 | `LogEconomyEvent` |
| `settings_open`, `lowfx_toggle(on)` | 설정 | |
| `ui_hint_shown(kind)` | 입력 힌트 표시 | |

15분 테스트의 이탈 지점은 `tutorial_step`의 마지막 도달 단계로 바로 읽을 수 있다.

---

## 8. Strings 표

### 8.1 규칙

- 구현은 Luau 모듈 `Strings`(`Strings.t(key, params)`)이고, 이 표가 그 원본이다. 로케일은 `LocalizationService.RobloxLocaleId`가 `ko`로 시작하면 한국어, 그 밖에는 영어이며, 설정의 '언어'가 `auto`가 아니면 그 값이 이긴다. 키가 없으면 영어 → 키 이름 순으로 폴백한다.
- 키는 `영역.이름` 소문자 스네이크(`shop.need_more`). 치환자는 `{name}`이다. 번역 텍스트에 숫자 서식을 넣지 않는다(`Format`이 만든 문자열을 치환한다).
- 문체: 한국어는 '~요' 체, 느낌표는 하나 이하. 영어는 짧은 명령형·현재형. 라벨 폭은 영어 기준 +30%.
- 서버 메시지(`kick.*`)는 서버가 `player.LocaleId`로 같은 표를 읽는다.
- 한국어 조사(은/는, 을/를)가 바뀌는 자리에는 치환자를 넣지 않는다(`obj.buy_item`처럼 '상점에서 {name} 사기'로 조사를 피한다).
- 콘텐츠 이름(광석, 곡괭이, 가방, 존)은 §8.8에 있다. 영어 이름은 제안이다.

### 8.2 공통·HUD

| 키 | 한국어 | English |
|---|---|---|
| `common.close` | 닫기 | Close |
| `common.ok` | 확인 | OK |
| `common.on` | 켬 | On |
| `common.off` | 끔 | Off |
| `common.soon` | 준비 중 | Coming soon |
| `common.loading` | 불러오는 중… | Loading… |
| `hud.coins` | 코인 | Coins |
| `hud.bag` | 가방 | Bag |
| `hud.shop` | 상점 | Shop |
| `hud.settings` | 설정 | Settings |
| `hud.mine` | 채굴 | Mine |
| `hud.sell` | 판매 | Sell |
| `hud.full` | 가득 | Full |
| `hud.depth.entrance` | 입구 | Entrance |
| `hud.depth.middle` | 중층 | Middle |
| `hud.depth.deep` | 심층 | Deep |
| `bag.kg` | {cur} / {cap} kg | {cur} / {cap} kg |
| `bag.full_label` | 가득! {cur} / {cap} kg | FULL! {cur} / {cap} kg |
| `bag.slow` | 이동 −{pct}% | Speed −{pct}% |

### 8.3 채굴·노드·입력 힌트

| 키 | 한국어 | English |
|---|---|---|
| `mine.hint.touch` | 버튼을 꾹 누르면 캐요 | Hold the button to mine |
| `mine.hint.mouse` | 마우스 왼쪽 버튼을 꾹 누르세요 | Hold the left mouse button |
| `mine.hint.gamepad` | R2를 꾹 누르세요 | Hold R2 |
| `mine.no_target` | 광석에 가까이 가세요 | Get closer to an ore |
| `mine.bag_full` | 가방이 가득 찼어요 | Your bag is full |
| `mine.one_hit` | 한 방! | One hit! |
| `key.mouse_left` | 좌클릭 꾹 | Hold LMB |
| `key.interact` | E | E |
| `key.shop` | B | B |
| `rarity.common` | 일반 | Common |
| `rarity.uncommon` | 고급 | Uncommon |
| `rarity.rare` | 희귀 | Rare |
| `rarity.epic` | 영웅 | Epic |
| `rarity.legendary` | 전설 | Legendary |
| `rarity.mythic` | 신화 | Mythic |
| `rarity.secret` | 비밀 | Secret |

### 8.4 토스트·안내

| 키 | 한국어 | English |
|---|---|---|
| `toast.bag_full.title` | 가방 가득! | Bag full! |
| `toast.bag_full.sub` | 상인에게 가서 팔아요 | Go sell to the merchant |
| `toast.not_enough_coins` | 코인이 부족해요 (필요 {need}) | Not enough coins (need {need}) |
| `toast.nothing_to_sell` | 팔 광석이 없어요 | Nothing to sell |
| `toast.merchant_far` | 상인에게 더 가까이 가세요 | Move closer to the merchant |
| `toast.buy_ok` | {name} 구매 완료! | Bought {name}! |
| `toast.buy_fail` | 구매하지 못했어요. 다시 해 주세요 | Couldn't buy it. Please try again |
| `toast.busy` | 잠시만요… | One moment… |
| `toast.step_done` | 목표 달성! | Goal complete! |
| `toast.reward` | +{n} 코인 | +{n} coins |
| `toast.soon_zone` | 다음 지역은 곧 열려요! | The next area opens soon! |
| `error.generic` | 문제가 생겼어요. 다시 해 주세요 | Something went wrong. Please try again |
| `guide.merchant` | 상인 | Merchant |
| `guide.first_rock` | 첫 돌 | First rock |
| `guide.deep` | 심층 | Deep area |
| `guide.sell_here` | 여기서 팔아요 | Sell here |
| `guide.dist` | {m}m | {m}m |
| `guide.toggle` | 길 안내 | Guide |
| `zone.enter` | {zone}에 도착! | Arrived at {zone}! |

### 8.5 판매·상점

| 키 | 한국어 | English |
|---|---|---|
| `sell.merchant_name` | 광석 상인 | Ore Merchant |
| `sell.action` | 판매 | Sell |
| `sell.action_amount` | 판매 +{n} | Sell +{n} |
| `sell.key_hint` | {key} 판매 +{n} | {key} Sell +{n} |
| `sell.empty` | 가방이 비었어요 | Bag is empty |
| `sell.done` | 판매 완료! | Sold! |
| `sell.row` | {ore} ×{n} | {ore} ×{n} |
| `sell.more` | 외 {n}종 | +{n} more |
| `shop.title` | 상점 | Shop |
| `shop.tab.pickaxe` | 곡괭이 | Pickaxes |
| `shop.tab.bag` | 가방 | Bags |
| `shop.tier` | {n}단계 | Tier {n} |
| `shop.stat.damage` | 데미지 {n} | Damage {n} |
| `shop.stat.interval` | 간격 {s}초 | Swing {s}s |
| `shop.stat.dps` | 초당 {n} | {n} per sec |
| `shop.stat.capacity` | 용량 {n}kg | Capacity {n} kg |
| `shop.stat.carry` | {ore} {n}개 운반 | Carries {n} {ore} |
| `shop.state.equipped` | 사용 중 | In use |
| `shop.state.owned` | 보유 | Owned |
| `shop.state.next` | 다음! | Next! |
| `shop.state.locked_order` | 이전 단계를 먼저 사요 | Buy the previous tier first |
| `shop.state.locked_zone` | {zone} 해금 필요 | Unlock {zone} first |
| `shop.state.soon` | 곧 공개 | Coming soon |
| `shop.state.maxed` | 모두 샀어요! | All bought! |
| `shop.buy` | 구매 | Buy |
| `shop.need_more` | {n} 코인 더 필요해요 | Need {n} more coins |
| `shop.one_hit` | {ore} 한 방! | {ore}: 1 hit! |
| `shop.hits` | {ore} {from}타 → {to}타 | {ore}: {from} → {to} hits |
| `shop.hint.affordable` | 살 수 있는 게 있어요! | You can afford an upgrade! |
| `shop.pending` | 구매 중… | Buying… |
| `shop.bought` | 구매 완료! | Purchased! |

### 8.6 목표(튜토리얼)

| 키 | 한국어 | English |
|---|---|---|
| `obj.header` | 목표 {i}/{n} | Goal {i}/{n} |
| `obj.next` | 다음: {text} | Next: {text} |
| `obj.first_ore` | 화살표를 따라 돌을 캐요 | Follow the arrow and mine rocks |
| `obj.fill_bag` | 가방을 가득 채워요 | Fill up your bag |
| `obj.first_sell` | 상인에게 광석을 팔아요 | Sell your ore to the merchant |
| `obj.buy_item` | 상점에서 {name} 사기 | Buy {name} at the shop |
| `obj.one_hit` | 돌을 한 방에 깨 봐요! | Smash a rock in one hit! |
| `obj.deep_copper` | 심층에서 구리 캐기 | Mine copper in the deep area |
| `obj.save_portal` | 코인 {goal} 모으기 | Save up {goal} coins |
| `obj.save_portal.sub` | 포탈 2 '사막 협곡'은 곧 열려요 | Portal 2 'Desert Canyon' opens soon |
| `obj.progress` | {cur}/{goal} | {cur}/{goal} |
| `obj.done_all` | 첫 목표를 모두 끝냈어요! | All starter goals complete! |
| `obj.open_shop` | 상점 열기 | Open shop |

### 8.7 설정·로딩·서버 메시지

| 키 | 한국어 | English |
|---|---|---|
| `settings.title` | 설정 | Settings |
| `settings.lowfx` | 이펙트 줄이기 | Reduce effects |
| `settings.lowfx.desc` | 기기가 느릴 때 켜 보세요 | Turn on if your device lags |
| `settings.sfx` | 효과음 | Sound effects |
| `settings.music` | 배경음악 | Music |
| `settings.ui_scale` | UI 크기 | UI size |
| `settings.opt.small` | 작게 | Small |
| `settings.opt.normal` | 보통 | Normal |
| `settings.opt.large` | 크게 | Large |
| `settings.button_size` | 채굴 버튼 크기 (보통·크게는 `settings.opt.*` 재사용) | Mine button size |
| `settings.left_hand` | 왼손 모드 | Left-hand mode |
| `settings.language` | 언어 | Language |
| `settings.language.auto` | 자동 | Auto |
| `settings.language.ko` | 한국어 | 한국어 |
| `settings.language.en` | English | English |
| `settings.guide` | 길 안내 표시 | Show guide arrows |
| `settings.version` | 빌드 {ver} · 서버 {id} | Build {ver} · Server {id} |
| `loading.title` | 광산을 여는 중… | Opening the mine… |
| `loading.slow` | 조금 오래 걸리고 있어요… | Taking a bit longer… |
| `loading.tip.1` | 버튼을 꾹 누르면 곡괭이가 자동으로 휘둘러져요 | Hold to swing your pickaxe automatically |
| `loading.tip.2` | 가방이 가득 차면 상인에게 가서 팔아요 | When your bag is full, sell to the merchant |
| `loading.tip.3` | 곡괭이를 올리면 돌이 한 방에 깨져요 | Upgrade your pickaxe to smash rocks in one hit |
| `loading.tip.4` | 깊이 들어갈수록 비싼 광석이 나와요 | Dig deeper for more valuable ore |
| `kick.load_failed` | 저장 데이터를 불러오지 못했어요. 잠시 뒤 다시 접속해 주세요. | Couldn't load your save data. Please rejoin in a moment. |
| `kick.session_locked` | 다른 서버에서 접속 중이에요. 잠시 뒤 다시 접속해 주세요. | You're still in another server. Please rejoin shortly. |

### 8.8 콘텐츠 이름 (한국어는 기획안, 영어는 제안)

**존**

| # | 한국어 | English |
|---|---|---|
| 1 | 초원 채석장 | Grassland Quarry |
| 2 | 사막 협곡 | Desert Canyon |
| 3 | 얼음 동굴 | Ice Cave |
| 4 | 정글 유적 | Jungle Ruins |
| 5 | 화산 심층 | Volcanic Depths |
| 6 | 수정 심연 | Crystal Abyss |
| 7 | 천공 섬 | Sky Island |
| 8 | 운석 분화구 | Meteor Crater |

**광석 (일반 / 고급 / 희귀)**

| 존 | 한국어 | English |
|---|---|---|
| 1 | 돌 / 석탄 / 구리 | Stone / Coal / Copper |
| 2 | 사암 / 철 / 토파즈 | Sandstone / Iron / Topaz |
| 3 | 빙석 / 은 / 사파이어 | Frost Stone / Silver / Sapphire |
| 4 | 이끼석 / 금 / 에메랄드 | Mossy Stone / Gold / Emerald |
| 5 | 현무암 / 흑요석 / 루비 | Basalt / Obsidian / Ruby |
| 6 | 석영 / 자수정 / 다이아몬드 | Quartz / Amethyst / Diamond |
| 7 | 구름석 / 미스릴 / 오리할콘 | Cloudstone / Mithril / Orichalcum |
| 8 | 운석 / 별조각 / 코스믹 코어 | Meteorite / Star Shard / Cosmic Core |

**곡괭이 (1~16)**

| 단계 | 한국어 | English | 단계 | 한국어 | English |
|---|---|---|---|---|---|
| 1 | 낡은 곡괭이 | Worn Pickaxe | 9 | 흑요석 곡괭이 | Obsidian Pickaxe |
| 2 | 돌 곡괭이 | Stone Pickaxe | 10 | 루비 곡괭이 | Ruby Pickaxe |
| 3 | 구리 곡괭이 | Copper Pickaxe | 11 | 다이아 곡괭이 | Diamond Pickaxe |
| 4 | 철 곡괭이 | Iron Pickaxe | 12 | 크리스탈 곡괭이 | Crystal Pickaxe |
| 5 | 강철 곡괭이 | Steel Pickaxe | 13 | 미스릴 곡괭이 | Mithril Pickaxe |
| 6 | 은 곡괭이 | Silver Pickaxe | 14 | 오리할콘 곡괭이 | Orichalcum Pickaxe |
| 7 | 금 곡괭이 | Gold Pickaxe | 15 | 별빛 곡괭이 | Starlight Pickaxe |
| 8 | 에메랄드 곡괭이 | Emerald Pickaxe | 16 | 코스믹 곡괭이 | Cosmic Pickaxe |

**가방 (1~14)**

| 단계 | 한국어 | English | 단계 | 한국어 | English |
|---|---|---|---|---|---|
| 1 | 작은 주머니 | Small Pouch | 8 | 철제 컨테이너 | Steel Container |
| 2 | 천 가방 | Cloth Bag | 9 | 정글 배낭 | Jungle Backpack |
| 3 | 가죽 가방 | Leather Bag | 10 | 화산 배낭 | Volcano Backpack |
| 4 | 광부 배낭 | Miner's Backpack | 11 | 수정 컨테이너 | Crystal Container |
| 5 | 강화 배낭 | Reinforced Backpack | 12 | 천공 배낭 | Sky Backpack |
| 6 | 대형 배낭 | Large Backpack | 13 | 차원 배낭 | Dimensional Backpack |
| 7 | 탐험가 배낭 | Explorer's Backpack | 14 | 코스믹 배낭 | Cosmic Backpack |

---

## 9. 확장 훅 (2주 차 이후가 끼워지는 자리)

원칙: **기능이 늘면 데이터와 모달이 늘고, 1주 차 코드는 고치지 않는다.** 아래 자리는 지금 구조에 이미 있다.

| 이후 기능 | UI가 들어갈 자리 | 추가할 것 | 1주 차 코드 수정 |
|---|---|---|---|
| 근력·스피드·훈련 기구, 집 | `BagBar` 감속 칩이 이미 `Str`를 읽는다. 훈련 화면은 새 ScreenGui `Training`(DisplayOrder 12): '다음 레벨까지 남은 시간', 서버 내 근력 순위(기획안). `SideMenu`에 집 버튼 한 줄 | 새 ScreenGui, 버튼 행 | 없음 |
| 펫·캠프·수레 | Shop 탭 `pet`, `SideMenu` 펫 버튼, `ActionButton` 맥락 모드 '정산'(수레). 가방 용량은 이미 **실제 용량**을 읽으므로 펫 보너스가 그대로 반영된다 | 모달 `Pets`(`ModalManager` 사용), 프로필 `Pets` | 없음 |
| 포탈 2~8 | `ActionButton` 모드 '이동', 모달 `PortalPanel`(존 카드: 비용·필요 총 Lv·잠금), 안내 종류 `portal`(Sky), Strings `portal.*`. 목표 9단계가 포탈 해금으로 이어진다 | 모달, 데이터 | 없음 |
| 환생(★) | `CoinPill` 왼쪽에 `StarBadge`(★N). 색 구간은 CEO 초안과 같다(1~4 브론즈, 5~9 골드, 10+ 보라). 모달 `Rebirth`(토큰 트리) | 배지, 모달 | 없음 |
| 가챠·패스·로벅스 상품 | Shop 탭 `pass`·`boost`·`gacha`. 카드 컴포넌트를 재사용하고 '확률 보기', 천장 카운터 상시 표시, PolicyService 분기('확정 구매' 탭)를 얹는다. 로벅스 가격 버튼은 `Theme`에 `RobuxPrice` 토큰 추가(공식 아이콘 가이드 확인 후) | 탭 데이터, 확률 모달 | 없음 |
| 일일·주간 퀘스트, 출석, 플레이타임 보상 | 튜토리얼이 끝난 뒤 `ObjectiveCard`의 데이터 소스를 일일 퀘스트 요약으로 바꾼다. 모달 `Quests` | 소스 어댑터 | 소스 교체만 |
| 도감, 리더보드 | Roblox 플레이어 목록(leaderstats, '환생' 칸), 모달 `Codex` | | 없음 |
| 분석 | `Telemetry` 스텁이 이미 호출된다(§7.7) | `AnalyticsService` 연결 | 스텁 안쪽만 |
| 콘솔(텐푸트) | `GuiService:IsTenFootInterface()`이면 `UIScaler`에 ×1.2, 선택 이동 흐름 점검 | | `UIScaler` |
| 새 언어 | `Strings`에 열 추가 | | 없음 |
| 존별 테마색 | `Theme`에 존 포인트색 슬롯(`ZoneAccent`)을 두면 UI 포인트색을 존마다 바꿀 수 있다 | | `Theme` |
| 사이드 메뉴 버튼 4개 이상 | 점프 위 세로 열은 최대 3개. 넘으면 '더보기' 버튼으로 묶는다 | | `SideMenuController` 규칙 |
| 곡괭이 16단계, 가방 14단계 | 같은 카드, 같은 탭. 카드가 늘어도 가로 스크롤이 받는다 | | 없음 |

---

## 10. QA와 수용 기준

### 10.1 기기 매트릭스

| 기기 | 뷰포트 | 확인할 것 |
|---|---|---|
| iPhone(노치) 가로 | 844×390 | 노치·홈 표시줄 안전 영역, 점프 버튼과 ActionButton 간격, 채팅창과 목표 카드 |
| 작은 안드로이드(16:9) | 640×360 | 최소 캔버스 겹침, 12dp 글자 가독성 |
| 큰 안드로이드(20:9) | 약 915×412 | 와이드 배치 |
| iPad | 1024×768 | 큰 점프 버튼 기준 배치, `s = 1.5` |
| PC 1080p | 1920×1080 | 플레이어 목록과 SideMenu, 호버, 키 힌트 |
| PC 720p 창 | 1280×720 | 상점 패널 `Fit` |
| 게임패드(PC) | — | R2·X·Y·B, 상점 선택 이동 |

### 10.2 15분 테스트 이탈 방어

게이트는 '5명이 15분을 하고 아무도 이탈하지 않는다'이다. 이탈이 날 만한 지점마다 UI 대응과 확인 방법을 정했다.

| 시점 | 이탈 위험 | UI 대응 | 확인 |
|---|---|---|---|
| 0:00 | '뭘 하라는 거지?' | 목표 1 + 첫 돌 핀·화살표 + 입력 힌트 | 첫 스윙까지 20초 이내 |
| 0:10 | 모바일에서 채굴을 시작하지 못한다 | 큰 버튼, 첫 힌트, 히트 영역 128 | 5명 모두 도움 없이 첫 스윙 |
| 0:40 | 가방이 가득 차 멈춘 뒤 헤맨다 | 배너, 버튼 빨강, 비콘·핀·화살표 | 가득 후 상인 도착까지 40초 이내 |
| 1:00 | 판매 뒤 '그래서 뭐?' | 영수증, 코인 비행, 상점 배지, 다음 목표 | 판매 후 10초 안에 상점을 연다 |
| 1:30 | 상점에서 뭘 살지 모른다 | '다음!' 카드, 변화량, '한 방' 칩 | 구매까지 탭 3번 이내 |
| 2:00 | 샀는데 달라진 게 없다 | 한 방 연출, 목표 6 | 구매 직후 첫 한 방 |
| 8:00 | 심층까지 가다 길을 잃는다 | 깊이 칩, 비콘, 상인 방향 힌트 | 심층 목표 완료율 |
| 8~15분 | 할 게 없다(콘텐츠 소진) | 목표 9 '400코인 모으기' + '곧 열려요' | 이 구간 이탈 0 |
| 상시 | 버튼이 가려지거나 겹친다 | 점프 버튼 기준 배치, 채팅창 아래 | 기기 매트릭스 통과 |
| 상시 | 느려서 끊긴다 | LowFx, 성능 예산 | 최저 사양 폰 30fps 이상 |

### 10.3 수용 기준

| ID | 항목 | 끝났다고 보는 조건 |
|---|---|---|
| AC-01 | 캔버스·치수 | 6개 캔버스에서 상시 요소가 겹치지 않고, 터치 타깃 44dp 이상, 글자 12dp 이상 |
| AC-02 | 코인 | 증가는 카운트업, 감소는 즉시, 10,000 이상은 K/M/B/T 표기 |
| AC-03 | 가방 바 | 4단계 색이 임계값(60%, 90%)에서 바뀌고, 가득에서 배너·버튼 빨강·상인 안내가 동시에 켜진다. 감속 칩이 `Str = 1`에서 가득 49%를 표시 |
| AC-04 | 채굴 입력 | 마우스·터치·R2 모두 홀드로 시작·종료. 손가락이 히트 영역을 벗어나도 유지. 모달·메뉴·포커스 상실 때 즉시 `MineStop` |
| AC-05 | 대상 선택 | 사거리 안 자동 대상, 깨지면 홀드를 놓지 않고 다음 대상으로 이어짐 |
| AC-06 | HP 바 | 타격마다 감소 + Trail, 깨질 때 페이드, 대상 해제 때 규칙대로 숨김 |
| AC-07 | 안내 | 상인·첫 돌·심층 안내가 화면 안·밖·카메라 뒤에서 올바른 방향을 가리키고, 14스터드 안에서 비콘이 숨는다 |
| AC-08 | 판매 | 사거리 안에서 판매 모드로 전환, 영수증 약 2초, 실패 사유별 토스트, 연타해도 중복 판매 없음 |
| AC-09 | 상점 | 카드 6상태가 조건대로 나오고, '다음' 카드로 자동 스크롤, 구매 성공·실패 흐름, 열려 있는 동안 채굴 입력 무시 |
| AC-10 | 트래커 | 9단계가 순서대로 진행·저장되고 재접속 때 이어진다. 안내와 연동 |
| AC-11 | 설정 | 이펙트 줄이기가 §5.9 표대로 연출을 줄이고, 언어가 즉시 바뀌며, 재접속 뒤에도 유지 |
| AC-12 | 로딩 | `DataLoaded` 전에는 입력을 막고, 실패하면 메시지가 뜬다 |
| AC-13 | 한글 | 모든 한글 문자열이 깨지지 않고 외곽선 포함 가독(실기 확인) |
| AC-14 | 접근성 | 색만으로 상태를 구분하는 곳이 없다(문구·아이콘 동반), 대비 기준(§3.1) 충족 |
| AC-15 | 성능 | 아래 예산 이내 |

### 10.4 성능 예산

- 상시 GuiObject 300개 이하(Hud + HudFx + Toasts), `UIStroke` 60개 이하, 동시에 보이는 `ViewportFrame` 4개 이하.
- 상시 반복 Tween 3개 이하, 프레임 단위 갱신은 `GuideController` 한 곳(30Hz).
- 풀 크기: 떠오르는 숫자 8, 날아가는 코인 16, 토스트 4.
- 목표: 최저 사양 폰 30fps 이상, PC 60fps. QA에 저사양 폰 1대를 포함한다.

### 10.5 실기로 확인할 가정

이 문서가 값을 가정해서 쓴 곳이다. 확인되면 해당 절을 고친다.

1. Roblox 기본 점프 버튼의 크기·위치(작은 화면 70px / 오른쪽 95·아래 90, 큰 화면 120px / 170·210)와 `FindFirstChild("JumpButton", true)`로 찾을 수 있는지(§2.4)
2. 채팅창 기본 크기(왼쪽 위 30%×25% 가정)와 모바일에서의 표시 방식(§2.2)
3. 상단바·노치·홈 표시줄 인셋과 캔버스 dp 크기(§2.1)
4. 한글 폴백 폰트의 굵기와 모양, 외곽선과 함께 읽히는지(§3.4)
5. `WorldToViewportPoint` 좌표와 `AbsolutePosition`의 기준이 같은지(§5.5.2)
6. 안드로이드가 보고하는 뷰포트 크기 방식(§2.1)과 `UIScale`이 UIStroke·UICorner를 키우는지
7. ★ 같은 글리프가 기기에서 보이는지
8. `ViewportFrame` 4개와 `UIStroke` 60개의 저사양 폰 부하
9. 동적 이동 스틱이 터치를 받는 영역(왼쪽 40% × 아래 2/3 가정)과 그 위에 놓인 `Active = false` UI가 입력을 막지 않는지(§2.2)

---

## 11. 구현 순서

**수직 슬라이스 우선**: 먼저 '캐고 팔고 코인이 오른다'가 폰에서 돌게 하고, 그 위에 상점과 목표를 얹는다.

| 단계 | 내용 | 담당(제안) | 끝났다는 기준 |
|---|---|---|---|
| 0 | 기반 모듈: `Theme`, `Format`, `Strings`, `UIState`, `UIScaler`, `TouchLayout`, `IconKit`, `Sfx`·`Telemetry` 스텁 | 디자인(`Theme`, `IconKit`, `Format`), 개발(나머지) | 빈 `Canvas`가 6개 캔버스에서 올바른 dp로 보인다 |
| 1 | UI 빌드 스크립트: §6.2 트리를 만드는 **다시 돌려도 같은 결과**인 Luau(`departments/design/build/ui/`) | 디자인 | 두 번 돌려도 같은 트리, 이름이 스펙과 일치 |
| 2 | 루프 슬라이스: `CoinPill` + `BagBar` + `ActionButton`·입력 + HP 바 + 판매 모드 + `Loading` | 개발 | 캐고 팔고 코인이 오르는 루프가 폰·PC에서 돈다 |
| 3 | 가방 가득 배너 + 안내(비콘·핀·화살표) | 개발 | 가득 → 상인 도착 → 판매 |
| 4 | 상점(곡괭이·가방, 6상태, 구매 흐름) + `SideMenu` 배지 | 개발 | 구매하면 용량·데미지가 바로 바뀐다 |
| 5 | 목표 트래커 + 입력 힌트 + 목표 달성 배너 | 개발 | 9단계 진행·저장 |
| 6 | 설정(LowFx 등) + 토스트 큐 + 깊이 칩 | 개발 | LowFx 표 충족 |
| 7 | QA 패스(§10) → PM 검수 | PM, 디자인 | AC-01~15 통과 |

- 각 단계가 끝나면 스크린샷을 §4 배치도와 대조한다.
- Studio는 하나다. `StarterGui` 안에서 **디자인팀은 인스턴스 트리만, 개발팀은 `~Controller` 스크립트만** 고친다. 빌드 스크립트는 `~Controller` 스크립트를 지우거나 덮어쓰지 않는다(트리만 다시 만든다). 스크립트는 `departments/dev/src/StarterGui/…`에 같은 경로로 미러한다.

---

## 12. 열린 질문

막히지 않도록 질문마다 **지금 쓰는 기본값**을 적었다.

| # | 질문 (대상) | 지금 기본값 |
|---|---|---|
| 1 | 한글 디스플레이 폰트를 올릴까? 업로드 절차·계정 확인(CEO) | 내장 폰트 + 폴백 + 외곽선으로 진행. 실기에서 어색하면 주아·도현 같은 오픈 폰트(SIL OFL로 알려짐, 라이선스 원문 확인 필요)를 폰트 패밀리 에셋으로 올리는 방안을 다시 올린다 |
| 2 | 튜토리얼 보상 약 100코인의 단계별 배분(PM) | §5.8.3 초안(10/5/10/10/15/10/20/20/0) |
| 3 | 8~15분 콘텐츠 소진 구간을 '400코인 모으기 + 곧 열려요'로 채워도 되나(CEO) | 그렇게 한다. 대안은 임시 반복 목표 |
| 4 | 상점을 어디서나 열어도 되나, 상인 근처로 제한하나(CEO) | 어디서나(기획안의 '엄지가 닿는 상점 버튼'). 집 상점이 생길 때 다시 정한다 |
| 5 | 모바일 채굴을 큰 버튼으로 확정해도 되나, '탭하면 계속 휘두르는 홀드 고정'을 접근성 옵션으로 둘까(CEO) | 큰 버튼 확정. 홀드 고정은 자동 채굴과 닿아 있어 보류 |
| 6 | 판매는 명시적 탭·E가 맞나, 상인 앞 자동 판매가 낫나(CEO, PM) | 명시적 판매. 시뮬레이션의 '판매 2초'는 연출 길이로만 반영하고 이동·채굴을 막지 않는다. `T_SELL`과 어긋나면 `Config`로 조정 |
| 7 | 채팅창·점프 버튼·플레이어 목록 실제 크기·위치(개발 QA) | §2.2·§2.4 가정값 사용 후 실기에서 갱신 |
| 8 | 깊이 칩 경계(90/185스터드), 상인-노드 최소 거리 25스터드, 월드 태그 목록(§7.2)(레벨 디자인) | 초안값 사용 |
| 9 | 3D 아이콘 모델(곡괭이 2종 게임용, 가방 3종, 코인)을 누가 언제 만드나(PM) | 디자인팀이 만든다고 가정. 없으면 폴백 아이콘 |
| 10 | 화면 방향을 가로로 고정해도 되나(CEO) | 가로 고정(`LandscapeSensor`) |
| 11 | 눌러볼 수 있는 HTML 시안이 필요한가(CEO) | ASCII 배치도로 진행. 요청하면 만든다 |
| 12 | 설정을 서버 프로필에 저장하는 것까지 1주 차에 하나(개발) | 저장까지 한다(프로필 `Settings` 자리 + `SettingsSet`) |

---

## 13. 변경 기록과 근거

| 날짜 | 버전 | 내용 |
|---|---|---|
| 2026-11-09 | v0.1 | 초안 작성(디자인팀 UI/UX). 1주 차 HUD·상점·목표·설정 규격, Strings 표, 확장 훅 |

**근거**

- 기획안 v0.1(코어 루프, 첫 15분 흐름, 곡괭이·가방 표, 무게 공식, 기술 구조, 접근성), `docs/GAME_DESIGN.md`(아트 결정), 시뮬레이터(`sim/balance.py`)의 존 1 수치
- Studio `ServerStorage.ArtReference`(읽기 전용 확인): 잔디 `#5FCD55`, 크리스탈 `#28D7FF`, 월드 툰 외곽선(검정 `Highlight`), 월드 라벨 폰트(GothamSSm Bold/Regular)
- Roblox Creator Hub: [On-screen containers (ScreenInsets 기본값 CoreUISafeInsets)](https://create.roblox.com/docs/en-us/ui/on-screen-containers), [Cross-platform design (기본 모바일 조작 구역, 점프 버튼 기준 배치, 맥락 버튼)](https://create.roblox.com/docs/building-and-visuals/ui/cross-platform-design), [Size modifiers (UIScale이 UIStroke·UICorner까지 키운다, 최소 글자 크기)](https://create.roblox.com/docs/en-us/ui/size-modifiers), [Highlight (동시 255개 한도)](https://create.roblox.com/docs/en-us/reference/engine/classes/Highlight), [Enum.Font](https://create.roblox.com/docs/reference/engine/enums/Font), [Enum.ScreenInsets](https://create.roblox.com/docs/reference/engine/enums/ScreenInsets)
- Roblox DevForum: [Humanoid names do not render with correct CJK glyphs](https://devforum.roblox.com/t/humanoid-names-do-not-render-with-correct-cjk-glyphs/674438) (CJK 폴백이 로케일을 따른다는 사례)
- §4.3의 겹침 검증은 §4.1의 앵커 공식을 6개 캔버스에 대입해 계산한 값이다.

