# SimpleMinerTycoon · 1주 차 UI/UX 스펙

| 항목 | 내용 |
|---|---|
| 버전 | v0.2.2 (2026-12-05, 웨이브 4c) |
| 작성 | 디자인팀 · UI/UX 디자이너 |
| 읽는 사람 | 개발팀(클라이언트 컨트롤러), 디자인팀(UI 빌드 스크립트), PM(검수) |
| 단계 | 1주 차 프로토타입 → 게이트 '15분 테스트'(5명 중 이탈 0) |
| 기준 문서 | 기획안 v0.3 (`docs/SimpleMinerTycoon_기획안.md`), 결정 기록 (`docs/GAME_DESIGN.md`), **구현 계획 (`docs/plans/phase1-plan.md`, 이 문서와 다르면 계획이 이긴다)** |
| 상태 | 웨이브 1 T06이 계획 기준으로 갱신(2026-11-10). StarterGui 트리와 `Theme`·`IconKit`은 Studio에 만들었고 이름·계층의 원본은 `departments/design/build/ui/ui_tree_dump.txt`다 |

이 문서만 보고 StarterGui를 만들 수 있게 썼다. 가격·데미지·용량·사거리 같은 숫자의 원본은 기획안과 `Config`이고, 이 문서는 **어떻게 보여 주고 어떻게 만지는가**만 정한다. 어트리뷰트·리모트·컨트롤러 이름은 구현 계획(`docs/plans/phase1-plan.md` 2장, 4장)이 정했고 6~7장은 그 이름을 따른다. 인스턴스 이름과 계층은 Studio 트리를 그대로 덤프한 `departments/design/build/ui/ui_tree_dump.txt`가 원본이다. 계획과 어긋난 곳은 계획 기준으로 고쳤고, 못 고친 절 머리에는 '계획 우선' 한 줄이 있다.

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
| 배경음악(음악이 생길 때까지 설정 행은 숨김), 이펙트 자동 제안 | P2 |

---

## 1. 범위와 원칙

### 1.1 1주 차에 있는 것과 없는 것

| 있음 (이 문서가 만든다) | 없음 (자리만 남긴다, 9장) |
|---|---|
| 존 1 홀드 채굴, kg 가방과 무게 감속 | 집, 훈련 기구, 근력·스피드 |
| 입구 상인 판매 | 펫, 펫 캠프, 광산 수레 |
| 곡괭이 1~2단계, 가방 1~3단계 상점 | 포탈 2~8, 존 기믹 |
| 첫 15분 목표(튜토리얼), 안내 화살표 | 환생(★), 끝없는 심연 |
| ProfileStore 저장에 필요한 로딩·에러 화면 | 랜덤 상자(`randombox`), 패스, 로벅스 상품, 정책 분기 |
| 설정 7개(이펙트 줄이기, 효과음, 음악, 언어, 길 안내, UI 크기, 채굴 버튼 크기) | 일일·주간 퀘스트, 출석, 도감, 리더보드, 분석 이벤트(1주 차에는 만들지 않는다) |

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
| Frontend Design (실제 작동하는 화면) | §6 계층·소유자. Roblox에서는 StarterGui 인스턴스(스크립트 없음)와 `Client.Controllers` 모듈이 이 역할 |
| Transitions (모션: 부드러운 전환) | §3.6 모션 토큰, §5 각 컴포넌트 연출 |
| Web Artifacts (바로 눌러보는 시안) | 이번 범위 밖. ASCII 배치도로 대신하고, HTML 시안은 §12에서 제안 |
| Brand Guidelines (색·글꼴·로고 고정) | §3.1~3.5, §3.9 |

### 1.4 읽는 법

- **dp**: 캔버스 단위. `UIScale = 1.0`일 때 1dp = 1px. 실제 크기는 UIScale이 곱해진다.
- **P0/P1/P2**: 0.2 표 참고.
- **제안**: 이 문서가 임시로 정한 이름(구현 계획에 없는 것). 계획이 정한 이름은 제안이 아니다.
- 코드 조각은 Luau이고 의사코드 수준이다. 그대로 복붙하라는 뜻이 아니라 동작을 정확히 말하기 위한 것이다.

---

## 2. 화면 규격

### 2.1 기준 기기와 캔버스

| 분류 | 예 | 뷰포트 | 입력 | UIScale `s` | 캔버스(dp, 추정) |
|---|---|---|---|---|---|
| 폰 가로 기준 | iPhone 14 | 844×390 | 터치 | 1.00 | 약 750×311(실폰 추정). 기기 시뮬레이터 843×390은 843×332(실측) |
| 폰 가로 최소 | 16:9 안드로이드 | 640×360 | 터치 | 0.92 | 약 693×327 |
| 폰 가로 와이드 | 21:9 폰 | 약 960×390 | 터치 | 1.00 | 약 870×318 |
| 태블릿 가로 | iPad | 1024×768 | 터치 | 1.50(상한) | 약 683×454 |
| PC | 1080p, 720p | 1920×1080, 1280×720 | 마우스+키보드 | 1.50, 1.00 | 약 1280×681(1080p), 1280×662(720p). Studio Play 788×675는 약 841×658(s 0.9375, 실측) |
| 게임패드 | PC에 연결한 패드 | PC와 같음 | 패드 | PC와 같음 | 콘솔(텐푸트)은 1주 차 대상 아님 |

- 캔버스 크기는 안전 영역(상단바·노치·홈 표시줄 제외)을 `s`로 나눈 값이다. **상단바(위 여백)는 58px**로 확인했다(T18, 2026-11-21: Studio PC 788×675와 기기 시뮬레이터 843×390 모두 `GuiService:GetGuiInset()` 위 58, 좌우·아래 0. W4-49·W4-52. 처음에 가정한 36은 틀렸다). 하단 21px·노치 좌우 47px는 아직 가정이다(기기 시뮬레이터의 사용자 정의 기기에는 노치·홈 표시줄 여백이 없다). 실폰 값은 T18M에서 확인한다(§10.5-3). `s`는 안전 영역이 아니라 뷰포트 높이로 정하므로(§2.3) 높이 390 실폰의 캔버스는 약 750×311로 설계 최소 높이 320보다 낮을 수 있다(§4.3).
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
| 왼쪽 아래 40%×아래 2/3 (가정) | 모바일 이동 스틱(터치 시작점에 나타나는 동적 스틱) | 누르는 UI 금지. 누르지 않는 UI만 허용(`Active=false`). 겹치는 예외는 `ObjectiveCard`의 `Chevron`·`ActionChip` 히트 영역뿐이고 실기에서 확인한다(§4.3, §10.5-9) |
| 오른쪽 아래 | 점프 버튼(작은 화면 70px, 큰 화면 120px. 가정) | 채굴 버튼·사이드 메뉴를 **점프 버튼 기준으로 상대 배치**(§2.4) |
| 오른쪽 위(PC) | 플레이어 목록 | 사이드 메뉴를 세로 중앙으로 내려 피한다 |
| 아래 중앙(PC) | 기본 백팩 핫바 | `SetCoreGuiEnabled(Backpack, false)` |
| 체력바 | 기본 Health | `SetCoreGuiEnabled(Health, false)` (전투가 없다) |

- 이동 스틱 방식은 플레이어 설정(기본: 동적 스틱)을 존중한다. 어느 방식이든 왼쪽 아래 40%를 비워 두면 안전하다.
- 플레이어 목록과 채팅은 켜 둔다(이후 리더보드의 '환생' 칸과 ★ 채팅 태그가 여기에 붙는다).

### 2.3 dp 캔버스와 UIScale

규칙:

1. 모든 ScreenGui는 `Canvas`(Frame) 하나만 GuiObject 직계 자식으로 두고(복제용 `Templates` 폴더는 따로 둔다. 전체 화면 딤 `ModalDim`은 `Dimmer` 하나뿐이라 Canvas가 없다), 모든 UI는 그 안에 만든다. `Canvas` 안에 `UIScale`(이름 `Scale`)을 둔다.
2. `Canvas.Size = UDim2.fromScale(1/s, 1/s)`, `Scale.Scale = s`. 곱하면 정확히 화면 크기가 되고, 안쪽 오프셋은 dp가 된다.
3. 캔버스 안에서 **위치는 앵커 + 스케일 + 오프셋**, **크기는 대부분 오프셋(dp)**. 가로로 꽉 채우는 줄만 `UDim2.new(1, -2*pad, 0, h)`.
4. 정사각형·원은 `UIAspectRatioConstraint(AspectRatio = 1)`을 같이 단다(버튼, 아이콘, 배지).
5. `UISizeConstraint`는 캔버스 안에서 쓰지 않는다. UIScale과 함께일 때 최소·최대가 dp인지 px인지 문서에 적혀 있지 않았다. 상한·하한은 `UIScaler`와 아래 `Fit`으로 처리한다. 예외 둘: `UITextSizeConstraint`(`MinTextSize = 12`)와 설정 패널의 `Panel.SizeLimit`(최대 높이만, W2-49. 최대 높이 415 = 내용에 맞춘 413 + 줄 창 여유 2dp, W3-52). Studio에서 실측해 확인했다(2026-11-14, 웨이브 2d): 상위 `Canvas`의 UIScale 아래에서 `MaxSize`는 dp(배율 전) 단위다(Canvas UIScale 2, 자식 `MaxSize` 150 → `AbsoluteSize` 300). 다른 곳에 쓰려면 먼저 같은 방법으로 재 본다.
6. **UIScale이 달린 프레임 자신의 Size에 스케일 값을 넣으면 부모를 넘친다**(그 프레임 자신이 s배가 된다). `Canvas`만 `1/s`로 상쇄하는 예외다. 자식의 스케일 값은 부모 크기에 비례할 뿐이라 안전하다.
7. 모달 패널(상점, 설정)은 고정 dp 크기로 만들고 패널 안에 `Fit`(UIScale)을 둔다. `Fit = min(1, (캔버스폭−16)/패널폭, (캔버스높이−16)/패널높이)`.
8. `TextScaled`는 쓰지 않는다(레이아웃이 흔들린다). 고정 `TextSize`(dp)와 `TextTruncate`를 쓴다.
9. UIScale은 자식의 `UIStroke` 두께와 `UICorner` 반지름도 같이 키운다(공식 설명). 외곽선 3dp는 어떤 `s`에서도 같은 비율이다.

```lua
-- ReplicatedStorage.Shared.UI.UIScaler (T16이 만든다. 공개 함수는 compute·bind·current·refresh)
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
	-- 입력 모드와 사용자 배율은 UIScaler.bind(source)로 받은 source에서 읽는다(source = { get, changed }, UIScaler.luau 머리 주석)
	local s = computeScale(workspace.CurrentCamera.ViewportSize.Y, source.get("inputMode"), source.get("userScale"))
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

- `StarterGui.ScreenOrientation = LandscapeSensor`로 고정했다(T06이 Edit에서 설정, 2026-11-10). 세로로 열려도 앵커 배치라 깨지지는 않지만 검증 대상이 아니다. 개발 중 Studio 화면을 전체 화면 로딩 판이 가리지 않도록 `StarterGui.ShowDevelopmentGui`도 `false`로 꺼 두었다.
- 시작할 때 한 번 `pcall`로 감싸서 `HudController`(T16)가 실행한다: `StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)`, `...Health, false`. 플레이어 목록·채팅·이모트는 기본 그대로.
- 곡괭이를 `Tool`로 만든다면 `ManualActivationOnly = true`로 두어 기본 클릭·탭 활성화가 우리 입력과 겹치지 않게 한다.

---

## 3. 비주얼 시스템

월드는 '각진 로우폴리 지형 + 둥근 카툰 캐릭터·이펙트, 검정 툰 외곽선(`Highlight`), 고채도 팔레트'다. UI는 카툰 쪽에 선다: **둥근 판, 굵은 Ink 외곽선, 바닥 립, 고대비**. 월드 값 몇 개를 UI 색에 그대로 가져와 이어 붙인다(잔디 `#5FCD55` = Green, 크리스탈 `#28D7FF` = Sky).

### 3.1 색

```lua
-- ReplicatedStorage.Shared.UI.Theme (T06, 웨이브 1 끝 동결). 색은 여기서만 정의하고, 다른 곳은 이름으로만 쓴다.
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
Theme.BagTierColor = { Colors.Gray, Colors.Sky, Colors.Brown }  -- 가방 1~3단계(작은 주머니, 천 가방, 가죽 가방) 평면 아이콘 몸통 색. 상점 가방 카드가 IconKit.build("Bag", 48, 이 색)으로 쓴다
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
| 강조 링 `Halo` | 카드보다 사방 4dp 큰 투명 Frame + `UICorner`(반지름 +4) + `UIStroke` Gold 3dp | 다음 업그레이드 카드. 자식이라 레이아웃에 영향이 없다. 바깥으로 4 + 3 = 7dp까지 그려지므로 이를 자르는 부모(`ScrollingFrame`)는 카드 둘레에 8dp 이상 여백을 둔다(§5.7.4) |
| 딤 | Ink, 투명 0.45 | 모달 뒤 |
| 기울임 | −2°~−4° | 리본·스탬프 한두 곳만 |
| 간격 | 4dp 격자(4/8/12/16/24), 아이콘과 글자 6 | |

값은 `Theme.Shape`에 있다: `PlateStroke` 3, `ChipStroke` 2, `TextStroke` 2, `TextStrokeBig` 2.5, `PlateCorner` 16, `CardCorner` 14, `ButtonCorner` 12, `ChipCorner` 8, `FullCorner`(`UDim.new(0.5, 0)`), `Lip` 5, `PressFace` 3, `PressLip` 2, `DimTransparency` 0.45, `HaloGrow` 4, `HaloStroke` 3, `Tilt`(`Soft` −2, `Strong` −4), `Grid`, `IconGap` 6. 컨트롤러는 픽셀 숫자를 코드에 쓰지 않고 이 값을 쓴다(§6.5-12).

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
| Hero | 32 | Bold + 외곽선 2.5 | 예비(웨이브 4c부터 배너 제목은 Title 20) |
| Number | 24 | Display | 코인 금액 |
| Title | 20 | Bold | 모달 제목, 배너 제목(외곽선 2.5, 두 줄까지) |
| Label | 16 | Bold | 버튼, 카드 이름, 목표 문구 |
| Body | 14 | Body | 설명, 스탯 |
| Caption | 12 | Body 또는 Bold | 칩, 단위, 보조. **최소 12** |

값은 `Theme.Type`에 있다: `Hero`·`Number`·`Title`·`Label`·`Body`·`Caption` = `{ Size, Font, Stroke? }`(`Hero`만 `Stroke` 2.5). 폰트는 `Theme.Font.Display`·`Bold`·`Body`이고, 위 표에 없는 조합(Bold 14, Display 18 등)은 이 문서에 적힌 크기와 `Theme.Font`를 쓴다.

- 이름·제목은 `TextTruncate = AtEnd`, 설명은 `TextWrapped = true`. 줄 간격 1.0~1.1.
- 예외 둘: 배너 제목(§5.5.1)은 높이 40(Title 20 두 줄) 고정 칸에서 두 줄까지 감싸고(`TextWrapped`) 말줄임과 자동 높이(`AutomaticSize`)를 쓰지 않는다. 목표 문구 `StepText`(§5.8.1)는 높이 34에서 두 줄까지 감싸고 말줄임을 쓴다.
- 영어는 한국어보다 길다. 라벨 폭은 영어 기준 +30% 여유를 둔다.

**숫자 서식 (`Shared.Format` 모듈, T04)** — 기획안의 '2,100', '11K', '2.9M' 표기와 같은 규칙이다.

| 함수 | 규칙 | 예 |
|---|---|---|
| `coins(n)` | 10,000 미만은 천 단위 쉼표, 이상은 K·M·B·T로 유효숫자 3자리까지, 끝 0 제거 | 15 → `15`, 2100 → `2,100`, 11000 → `11K`, 2900000 → `2.9M`, 12345678 → `12.3M`, 1e9 → `1B` |
| `kg(x)` | 소수 1자리 반올림, `.0` 제거 | 7.2 → `7.2`, 10 → `10` |
| `pct(x)` | 정수 반올림 | 0.237 → `24` |
| `interval(s)` | 소수 2자리 | `0.48` |
| `dps(x)` | 정수 반올림, 10,000 이상은 `coins` 규칙 | `17`, `1,026`, `16K` |
| `meters(studs)` | `round(studs × 0.28)` + `m` | 300 → `84m` |

### 3.5 아이콘 킷 v0

이번 주는 **업로드 이미지 없이** Frame·UIStroke·UICorner·회전한 Frame으로 만든다(`IconKit.build(name, sizeDp, color?)`가 정사각 Frame을 돌려준다. `color`는 주색(몸통)만 바꾼다). 이모지는 플랫폼마다 모양이 달라 쓰지 않는다. ▲ ✓ ✕ 같은 글리프도 기기별 폰트를 확인하기 전이라 도형으로 만든다(★ 환생 표시만 CEO 초안이 이미 쓰는 글리프다). 이후 이미지 에셋이 생기면 `IconKit` 안쪽만 `ImageLabel`로 바꾼다.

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
| `Alert` | 원(White) + Ink 느낌표(막대 + 점), Ink 2dp 외곽선. 경고·오류 토스트용 |
| `Chevron` | 가는 둥근 사각 둘을 V자로 이은 화살표(White, Ink 밑판 외곽선). 기본은 아래를 본다. 접기·스크롤용이고 방향은 호출한 쪽이 `Rotation`으로 돌린다 |

곡괭이 카드 미리보기는 `ViewportFrame` + `ReplicatedStorage.Assets.Pickaxes`의 Tool 사본을 쓴다. **가방 카드는 1주 차에 평면 아이콘** `IconKit.build("Bag", 48, Theme.BagTierColor[tier])`을 쓴다(3D 가방 모델은 2주 차, Q27). 채굴 버튼 아이콘은 `IconKit`의 `Pickaxe`·`Coin`·`Shop`이다. 동시에 보이는 `ViewportFrame`은 4개 이하.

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
| 모달 | 딤 페이드 0.15초(투명 1→0.45, `Theme.Shape.DimTransparency`) + 패널 `PopIn` | 상점, 설정 |

- **동시 맥동은 2개 이하**(ActionButton > 트래커 > 상점 배지). 반복 `Pulse`는 3번 뒤 멈추고 정적 강조로 남긴다.
- 같은 속성의 Tween은 겹치지 않는다. 새로 만들기 전에 이전 것을 `Cancel`한다.
- 이펙트 줄이기(LowFx)를 켜면 모든 시간 ×0.5, `Shake`·`Pulse`·날아가는 요소를 뺀다(§5.9 표).
- 값은 `Theme.Motion`에 있다: `Tap`(`Press`·`Release`·`FaceDrop`·`Scale`), `Hover`, `PopIn`, `PopOut`, `SlideDown`(`Enter`·`Exit`·`Offset`), `Bump`, `Shake`, `CountUp`(`Base`·`PerLog10`·`Min`·`Max`), `Pulse`, `Float`, `BarFill`, `Modal`(`DimFade`·`LowFxFade`), `LowFxTimeScale`. 시간 항목은 `{ Time, Style, Direction }`이다.

### 3.7 사운드 큐

UI 코드는 `Sfx.play(key)`만 부른다. 에셋 ID는 `Client.Core.Sfx`(T04)의 표 한 곳에 두고 각 작업이 자기 키만 `Sfx.register`한다(미정이면 Roblox 기본 `rbxasset://sounds/` 임시음 허용). 같은 키는 60ms 안에 중복 재생하지 않고, 피치를 ±5% 흔든다.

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

등록한 쪽: T15 `swing`·`hit`·`break`·`break_one`·`bag_add`, T16 `sell_cha`·`bag_full`·`ui_click`·`ui_open`·`ui_close`·`ui_deny`·`ui_tick`·`goal_done`, T17 `ui_buy`.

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
- 한글 이름 '심플 마이너 타이쿤'은 워드마크 아래 Caption(Slate)으로 작게 둔다(`Loading.Canvas.Backdrop.Wordmark.SubLabel`, 속성 `StringKey` = `loading.brand`). `Line1`·`Line2`의 영문 글자는 브랜드 글자라 빌드가 직접 채웠다.

### 3.10 Theme·IconKit 계약 (웨이브 1 끝 동결)

구현은 `ReplicatedStorage.Shared.UI.Theme`·`IconKit`(T06, 미러 `departments/dev/src/ReplicatedStorage/Shared/UI/`)이다. 동결 뒤 새 토큰·아이콘은 PM 승인으로만 더하고 기존 이름과 인자는 바꾸지 않는다.

| 모듈 | 계약 |
|---|---|
| `Theme` | `Theme = { Colors, Rarity, Star, Font, Type, Shape, Motion, BagTierColor }`. 값은 깊게 동결(`table.freeze`)돼 있다. `Colors`·`Rarity`·`Star`는 §3.1, `Shape`는 §3.2, `Font`·`Type`은 §3.4, `Motion`은 §3.6, `BagTierColor`는 가방 1~3단계 몸통 색 3개(Gray, Sky, Brown) |
| `IconKit` | `IconKit.build(name: string, sizeDp: number, color: Color3?) -> Frame`과 이름 목록 `IconKit.Names`(13종: Coin, Bag, Pickaxe, Shop, Gear, Lock, Check, Close, Pin, OreChip, Spark, Alert, Chevron). 돌려주는 Frame은 정사각(`Size` = `sizeDp`×`sizeDp`, 투명)이고 자식 `AspectRatio`, 속성 `IconName`이 있다. 부품은 비율로 놓아 크기가 달라도 같은 모양이다. `color`는 주색(몸통)만 바꾸고 외곽선(Ink)과 부속 색은 그대로다. 모르는 이름은 경고를 내고 빈 정사각 Frame을 돌려준다 |
| 쓰는 법 | 아이콘마다 주색 부분 이름과 기본 색은 `IconKit.luau` 머리 주석에 있다. `Pin`은 뾰족한 쪽이 위(`Rotation` 0)를 보고 `Chevron`은 아래를 본다. 방향은 호출한 쪽이 `Rotation`으로 돌린다. **GuiObject의 `Rotation`은 `AnchorPoint`와 상관없이 늘 요소의 가운데를 중심으로 돈다**(Roblox 문서). 다른 점을 축으로 돌리려면 축 위치에 부모 Frame을 두고 그 Frame을 돌린다. `Rotation`이 0이 아닌 요소의 자손에서는 `ClipsDescendants`가 무시되니 Shop 아이콘(차양 `Awning`이 `ClipsDescendants`)과 그 조상은 돌리지 않는다 |
| 판 만들기 | `departments/design/build/ui/lib/00_ui_common.luau`의 `Plate`가 §3.3 레시피(Base + Face [+ Gloss])를 만든다. 컨트롤러가 런타임에 같은 모양을 만들 때도 이 구조를 따른다. 빌드 때 Canvas 배율은 s = 1이다 |

---

## 4. HUD 배치

모든 좌표는 **캔버스 dp**(§2.3)이고 앵커가 가리키는 모서리 기준이다. 위쪽은 '보는 곳'(코인, 가방), 오른쪽 아래는 '누르는 곳'(채굴, 상점), 왼쪽 아래는 '이동하는 곳'(비움)이다.

### 4.1 폰 가로 (터치)

기준 폰 캔버스 750×333dp(위 여백 36을 가정한 옛 추정이고, 아래 '좌표 참고' 표와 §4.3 표도 이 값으로 계산했다. 위 여백 58로는 실폰 추정 750×311, 기기 시뮬레이터 843×332다. §2.1). 박스 이름은 인스턴스 이름이고 `.`은 Roblox 이동 스틱 구역, `:`은 채팅창 구역(가정)이다. ActionButton은 실제로는 원형이다.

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
| `MockBadge` | Canvas | (0, 0) | (0.5,124, 0,8) | 96×20 | Plate Navy, Caption 12, `Active=false`, 기본 숨김. StatusBlock 바로 오른쪽이라 채팅창·ObjectiveCard·SideMenu·ToastStack(y 122부터)과 겹치지 않는다. 저장 안 됨(Mock) 데이터 모드일 때만 `HudController`가 켠다 |
| `ObjectiveCard` | Canvas | (0, 0) | (0,12, 0.28,0) | 208×(36~136) | 채팅창 아래. 접힘 36, 펼침 최대 136(보조 줄 `SideLine`이 켜졌을 때). 줄이 없으면 카드를 120으로 줄이고 `Footer`를 16dp 위로 올린다(Y 100 → 84, §5.8.1). 높이와 Footer 위치는 카드 속성 `HeightCollapsed`·`HeightExpanded`·`HeightExpandedNoSide`·`FooterY`·`FooterYNoSide`에 있다 |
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
| MockBadge | x 499~595, y 8~28 | x 464~560, y 8~28 |
| ObjectiveCard(펼침 최대 136) | x 12~220, y 93~229 | x 12~220, y 90~226 |
| 점프 버튼(Roblox, 참고) | x 655~725, y 243~313 | x 585~655, y 230~300 |
| ActionButton / 히트 영역 | x 539~643, y 203~307 / x 527~655, y 191~319 | x 469~573, y 190~294 / x 457~585, y 178~306 |
| SideMenu(설정·상점) | x 682~738, y 95~227 | x 612~668, y 82~214 |
| DepthChip | x 275~475, y 299~323 | x 240~440, y 286~310 |
| TouchHint | x 526~656, y 145~175 | x 456~586, y 132~162 |
| ToastStack(최대) | x 255~495, y 122~282 | x 220~460, y 122~282 |

위 여백 58로 다시 잰 값(점검용, dp). 기기 시뮬레이터 843×390(캔버스 843×332, `s` 1.0. T18 IA 실측이고 목표 카드는 펼침 136으로 계산): StatusBlock x 305.5~537.5 y 8~114, ObjectiveCard x 12~220 y 93~229, 점프 버튼 x 748~818 y 242~312, ActionButton 중심 (684, 254)·히트 영역 x 620~748 y 190~318, SideMenu x 775~831 y 94~226, DepthChip x 321.5~521.5 y 298~322, ToastStack(160 가정) y 122~282. 실폰 844×390 추정(캔버스 750×311. 아래 21·좌우 47은 가정이고 점프 버튼은 대체 상수로 계산): ObjectiveCard y 87~223, 점프 버튼 x 655~725 y 221~291, ActionButton 히트 영역 x 527~655 y 169~297, SideMenu y 73~205, DepthChip y 277~301. 실폰 값은 T18M에서 잰다.

### 4.2 PC·게임패드

캔버스 약 1280×681dp(1080p, `s` = 1.5) 또는 1280×662dp(720p, `s` = 1.0)다(위 여백 58, §2.1). 구성은 같고 **ActionButton이 없고**, SideMenu가 세로 중앙으로 내려가며, 하단 중앙에 키 힌트가 뜬다. 박스는 같은 이름이다(`Ge` = SettingsButton, `Sh` = ShopButton).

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

§4.1의 앵커 공식을 6개 캔버스에 대입해 겹침을 다시 계산했다(2026-11-10, T06 `99_validate`가 Studio 트리의 실제 위치·크기로 계산한다. 점프 버튼은 Roblox 기본 크기 가정). 상시 요소는 StatusBlock, MockBadge, ObjectiveCard(펼침 136), SideMenu, ActionButton 히트 영역(128), DepthChip이고 일시 요소는 TouchHint와 ToastStack(최대 160)이다.

| 캔버스 | 상시 요소 겹침 | 일시 요소 겹침 | ObjectiveCard(펼침 136) |
|---|---|---|---|
| 설계 최소 680×320 (터치) | 없음 | TouchHint↔ToastStack 4dp (게임 시작 직후만). ToastStack(최대)↔ActionButton 히트 영역 3dp (시각은 겹치지 않고 토스트는 입력을 받지 않는다) | x 12~220, y 90~226 |
| 최소 폰 693×351 (640×360, s=0.92) | 없음 | TouchHint↔ToastStack 6dp, 히트 영역 5dp (같은 이유로 무해) | x 12~220, y 98~234 |
| 기준 폰 750×333 | 없음 | 없음 | y 93~229 |
| 와이드 폰 870×340 | 없음 | 없음 | y 95~231 |
| 태블릿 683×469 (s=1.5, 큰 점프 버튼) | 없음 | TouchHint↔ToastStack 21dp (시작 직후 토스트가 없을 때만) | y 131~267 |
| PC 1280×684 | 없음 | 없음 | y 192~328 |

- **위 여백 58로 다시 계산(4c, W4-49·W4-52)**: 위 표의 캔버스는 위 여백 36을 가정한 옛 추정이고(680×320은 설계 최소라 그대로) `build/ui/99_validate`의 캔버스 목록도 이 여섯이다. 같은 앵커 공식(점프 버튼은 대체 상수, ToastStack 높이는 §4.1의 '최대 160' 가정)으로 위 여백 58의 캔버스를 계산하면 상시 요소 겹침은 모두 0이다. 일시 요소 겹침은 기기 시뮬레이터 843×332(T18 IA 실측 배치와 같다)·870×318·PC 1280×662·1280×681·Studio 841×658에서 없고, 693×327은 TouchHint↔ToastStack 5dp·ToastStack↔히트 영역 4dp, 683×454는 TouchHint↔ToastStack 21dp·ToastStack↔히트 영역 약 10dp로 위 표와 같은 종류(무해)다. **실폰 추정 750×311**(아래 21·좌우 47 가정)은 ToastStack(160)이 DepthChip을 5dp 덮는다(`99_validate` 기준 FAIL). 다만 160은 배너 + 작은 토스트 2만 센 값이고, 목표 토스트(56)가 섞여 셋이 쌓이면 180~200이 된다(예: 가방이 가득 차며 목표 2가 끝날 때 배너 + 목표에 가득 토스트가 더해지면 180). 180이면 DepthChip을 843×332에서 4dp, 870×318에서 18dp, 750×311에서 칩 전체(24dp), 200이면 모든 폰 캔버스에서 칩 전체를 2초 남짓 덮는다(누르는 요소가 아니라 입력은 막지 않는다). 설계 최소 높이 320보다 낮은 화면이라 T18M 실폰에서 캔버스와 여백, 토스트 셋이 쌓인 화면을 보고, 그대로 둘지와 설계 최소·`99_validate` 캔버스 목록·ToastStack 높이 가정을 바꿀지는 PM이 정한다.
- 목표 카드를 120 → 136dp로 늘려도 아래쪽 16dp만 길어지고 그 아래 왼쪽 열은 비어 있어 상시 요소와 겹치지 않는다. 640×360(캔버스 693×351)에서 카드는 x 12~220, y 98~234이다.
- 카드 판과 글자는 `Active=false`이고 누르는 곳은 `Chevron`·`ActionChip`의 히트 영역(`Active=true`)뿐이다. 이 둘은 왼쪽 열의 이동 스틱 가정 구역과 겹친다(기준 폰 750×333에서 `ActionChip` 히트 영역은 x 116~220, y 185~229). 스틱을 이 위에서 시작하는 터치가 막히는지는 실기에서 본다(§10.5-9).
- 목표 카드(x 12~220)와 토스트 스택(최소 캔버스 680에서 x 220~460)은 서로 닿기만 한다. MockBadge(680 기준 x 464~560, y 8~28)는 StatusBlock(x 224~456)과 8dp 떨어져 있고 y 122부터인 토스트와도 겹치지 않는다.
- 채팅창은 목표 카드 위쪽(y < 28%)이라 겹치지 않는다는 가정이다. 채팅창 실제 크기는 실기에서 확인한다(§10, §12).

### 4.4 상태별 가시성

| 상태 | StatusBlock | ObjectiveCard | SideMenu | ActionButton | DepthChip | 힌트 | 토스트 | 안내(핀·비콘·화살표) |
|---|---|---|---|---|---|---|---|---|
| 로딩 | `Loading`이 덮음 | | | | | | | |
| 평상시 | 보임 | 보임 | 보임 | 채굴 | 보임 | 조건부(§5.3.5) | 보임 | 목표 단계의 대상 |
| 채굴 중 | 가방 바 갱신 | 보임 | 보임 | 눌림 + 스윙 펄스 | 보임 | 숨김 | 보임 | 유지 |
| 가방 가득 | 가방 빨강 | 보임 | 보임 | 빨강 '가득' | 보임 | 숨김 | 배너 | **상인 안내 켜짐** |
| 상인 근처 + 가방 있음 | 보임 | 보임 | 보임 | **판매 모드(초록)** | 보임 | PC: `[E] 판매` 칩 | 보임 | 상인 안내 중이면 핀만 남아 '여기서 팔아요'(비콘·화살표 숨김, W4-54). 다른 대상 안내는 그대로 |
| 모달 열림 | 딤 아래 | 딤 아래 | 딤 아래 | 숨김, 입력 무시 | 딤 아래 | 숨김 | 딤 위(그대로) | 월드에 유지 |

- 표에 없는 `MockBadge`는 저장 안 됨(Mock) 데이터 모드(`ReplicatedStorage` 속성 `DataMode`가 `Mock`)에서만 보이고, 다른 HUD와 같이 로딩 판과 딤 아래에 가려진다.

---

## 5. 컴포넌트 상세

> 이 장의 트리에서 `Plate`로 적은 요소의 내용(아이콘, 글자, 자식 칩)은 `Face` 안에 들어간다(예: `CoinPill.Face.Amount`). 적어 둔 크기·위치는 Face 기준이고, 인스턴스 경로의 원본은 `build/ui/ui_tree_dump.txt`다. 각 ScreenGui의 `Templates` 뿌리는 `Visible = false`로 두었으니 복제한 뒤 컨트롤러가 켠다.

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

적재율 `f = BagKg / BagCapacity`. 임계값은 `Config.Play.Ui`(`bagWarnAt` 0.60, `bagHeavyAt` 0.90, `slowChipMinPct` 5).

| 상태 | 조건 | 채움색 | 라벨 | 추가 연출 |
|---|---|---|---|---|
| 여유 | `f < 0.60` | Green | `7.2 / 10 kg` | |
| 무거움 | `0.60 ≤ f < 0.90` | Gold | 같음 | 이동 감속 칩 표시 시작 |
| 거의 가득 | `0.90 ≤ f`, 가득 아님 | Orange | 같음 | 칩도 Orange |
| 가득 | `BagFull` (또는 `f ≥ 1`) | Red | `가득! 10 / 10 kg` | 흰 번쩍 0.3초 → 정적 Red, `BagIcon` `Shake` 1회, 배너(§5.5), ActionButton 빨강 |

- **이동 감속 칩**: `pct = round(100 × P × f)`, `P = 0.5 × 50 / (50 + StrLv)`(기획안 공식, `StrLv`는 플레이어 속성이고 시작 Lv 1이라 가득 49%). `pct ≥ 5`일 때만 보인다. 색은 바의 상태색을 따른다. 이 칩이 '왜 느려졌는지'를 설명한다.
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
│   ├─ Icon     Frame 44×44 (위 38%) ─ Pickaxe · Coin · Shop (IconKit 3종, 지금 모드의 것만 Visible)
│   └─ Label    TextLabel, Label 16 White + 외곽선 2dp (아래 72%): "채굴" / "판매" / "상점" / "가득"
├─ Ring         원형 Frame, 테두리만 White 4dp 투명 0.6, 기본 숨김 — 누르는 동안 맥동(T15 `MiningFeedback`)
├─ AmountTag    Plate Navy 작은 칩(위쪽) ─ Face ─ Text "+21" Gold — 판매 모드에서만, 기본 숨김
└─ HitArea      TextButton 128×128 투명(Text ""), Active = true, AutoButtonColor = false — 입력은 여기서만, `ActionController`만 받는다(`MiningInput`은 받지 않는다)
```

| 모드·상태 | 면 색 | 아이콘 | 라벨 | 동작 |
|---|---|---|---|---|
| 채굴·대기 | Orange | Pickaxe | 채굴 | |
| 채굴·누름(대상 있음) | Orange + Ring 맥동 | Pickaxe | 채굴 | 스윙마다 `Tap` 펄스(스윙 간격은 `Config.Pickaxes[PickaxeTier].swingInterval`) |
| 채굴·누름(대상 없음) | Orange | Pickaxe | 채굴 | 0.4초 뒤 말풍선 '광석에 가까이 가세요'(누를 때마다 1회) |
| 가득 | Red | Pickaxe | 가득 | 누르면 `Shake` + 토스트(쿨다운 3초) |
| 판매(상인 앞, 가방에 광석 있음) | Green | Coin | 판매 | `AmountTag` 표시, 탭하면 판매(채굴 입력이 되지 않는다) |
| 상점(임시 가판 앞, Q17) | Gold | Shop | 상점 | 탭하면 상점을 연다(`ShopController.open`, 채굴 입력이 되지 않는다) |
| 모달 열림 | 숨김 | | | 입력 무시 |

- **맥락 전환**(`ActionController`가 `UIState.actionMode`로 정한다, 위가 우선): `Hidden`(모달·로딩) > `Sell`(`Merchant` 모델까지 거리 ≤ `Config.Play.Sell.rangeStuds`(12)이고 `BagKg > 0`) > `Shop`(임시 가판 `ShopStall` 10스터드 안, `Config.Play.Ui.shopStallRange`) > `Full`(`BagFull`) > `Mine`. 빈 가방으로 상인 앞에 서면 판매 모드가 아니라 채굴 모드다. 상인 근처에는 노드를 두지 않는다(레벨 디자인: 상인과 가장 가까운 노드는 25스터드 이상).
- **열기 칩**(Z7 승인 시, 2주 차 권고): 채굴 모드에서 `AmountTag`가 연쇄 단계(열기) 칩으로도 쓰인다(`HudController.setActionChip`). 승인 전에는 판매 모드에서만 보인다.
- 위치는 `TouchLayout`이 점프 버튼 기준으로 정한다(§2.4). 크기는 설정 `ButtonScale`로 1.0/1.2배(0 보통, 1 크게, P1).

#### 5.3.3 입력과 상태 머신

| 상태(`MiningController.state()`) | 진입 조건 | UI | 서버로 보내는 것 |
|---|---|---|---|
| `Idle` | 입력 없음 | 버튼 기본 | 홀드를 놓으면 `MineStop`(인자 없음) |
| `HoldNoTarget` | 누름 && 후보 노드 없음 | 눌림 + 0.4초 뒤 말풍선 | 보내지 않는다(`MineStart`에 `nil` 금지, 스트리밍으로 사라진 노드 ID도 보내지 않는다) |
| `Pending` | 대상이 정해져 `MineStart(nodeId)`를 보냈고 `MineState` 응답 전 | 눌림 | 최신 의도 하나만(전송 큐 없음, 재전송 간격 0.15초 이상) |
| `Mining` | 서버가 `MineState("Mining", nodeId)`를 보냄 | 스윙 펄스, HP 바, 캐릭터가 대상을 바라봄 | 홀드 중 2초마다 같은 `MineStart(nodeId)`를 다시 보낸다(킵얼라이브). 대상이 바뀌면 새 `MineStart` |

- 가득과 자리 부족은 클라이언트 상태가 아니라 서버 `MineState`의 사유다. `BagFull`이면 ActionButton이 빨강(`Full` 모드)이 되고 배너가 뜬다. `TooHeavy`(가득은 아닌데 겨눈 노드가 안 들어감)이면 다른 노드로 넘어가고 `NodeUi`가 '자리 부족' 칩을 보인다(F1). 모달이 열리면 즉시 `MineStop`이다.

- **터치**: `HitArea.InputBegan`(Touch)에서 그 `InputObject`를 기억하고, 같은 객체의 `UserInputState`가 End/Cancel이 될 때까지 홀드한다. 손가락이 히트 영역을 벗어나도 유지한다.
- **마우스**: `InputBegan`(MouseButton1)에서 `gameProcessed == false`일 때만 시작한다(UI 위에서 시작한 클릭은 채굴이 아니다). `InputEnded`에서 종료.
- **게임패드**: `ButtonR2` Begin/End.
- **강제 해제**: 모달 열림, `GuiService.MenuOpened`, 창 포커스 잃음(`WindowFocusReleased`), 사망·리스폰, ActionButton 숨김, 가방 가득 → 즉시 `MineStop`.
- 서버는 5초 동안 `MineStart`가 오지 않으면 채굴을 끝낸다(`MineStop`이 유실돼도 계속 캐지 않게, `MineState` 사유 `Timeout`).
- 대상이 깨지면 **홀드를 놓지 않고** 같은 규칙으로 다음 대상을 골라 이어서 캔다.

#### 5.3.4 대상 선택

- 사거리는 `Config.Mining.rangeStuds`(기획안 10스터드), 시야는 캐릭터 정면 ±75°(`Config.Play.Mining.assistHalfAngleDeg`)다. 후보는 `Broken = false`, `Hp > 0`, 거리 ≤ 10, `Weight ≤ BagCapacity − BagKg`(F1)인 노드이고, 그중 **카메라 중앙에 가장 가까운 노드**(거리 + 각도 점수), 동률이면 가까운 것이다. 남이 3초 안에 깎은 노드는 점수 +6이다.
- PC는 마우스 커서 아래의 노드(태그 `OreNode`)가 사거리 안이면 그것이 우선, 아니면 위 규칙.
- 홀드 중 8Hz(`Config.Play.Mining.targetHz`)로 다시 평가한다. 현재 대상이 살아 있고 사거리 + 2(`hysteresisStuds`) 안이면 유지한다(깜빡임 방지).
- 대상이 없어도 홀드는 유지된다. 사거리 안에 들어오면 자동으로 시작한다(걸어가면서 누르고 있어도 된다).
- 표시: 대상에 HP 바(§5.4), 바닥 링(P1).

#### 5.3.5 입력 힌트 (`TouchHint`, `KeyHint`, P0)

- **언제**: `TutorialStep ≤ 1` 이고 아직 스윙 0번이면 표시. 20초 동안 스윙이 없으면 다시 표시(세션당 3번까지). 첫 스윙에 즉시 숨긴다.
- **무엇**: 터치는 ActionButton 위 말풍선 `mine.hint.touch` + 아래를 가리키는 `Pin` 맥동. PC는 키캡 칩 `[좌클릭 꾹]` + `mine.hint.mouse`. 패드는 `[R2]` + `mine.hint.gamepad`.

### 5.4 노드 HP 바와 채굴 연출 (월드 UI, P0)

소유: T15 `NodeUi`(HP 바·이름 칩), `MiningFeedback`(떠오르는 숫자·타격 연출). 빌보드는 하나를 재사용해 현재 대상에 붙인다(노드마다 만들지 않는다).

```
World_NodeHp (BillboardGui, PlayerGui 직속, Size (0,120,0,44), AlwaysOnTop = true, MaxDistance = 40,
              LightInfluence = 0, Active = false,
              Adornee = Workspace.ClientFx의 닻 파트 NodeHpAnchor(노드 경계 상자 윗면 + 1.4에 놓는다))
├─ Scale       UIScale (BillboardGui 직계, UIScaler가 쓴다)
└─ Root        Frame 120×44 (오프셋 크기, 가운데 기준)
    ├─ Pop       UIScale (PopIn 0.85→1·PopOut 1→0.92용. 이름이 Scale이 아니라 UIScaler가 값을 쓰지 않는다)
    ├─ NameChip  Plate Navy, 높이 20, 자동 폭
    │   ├─ GradeDot  원 10dp, 희귀도 색 + Ink 2dp
    │   └─ NameLabel Bold 12 White
    ├─ HpTrack   NavyDeep + Ink 2dp, 96×12, 최대 모서리
    │   ├─ Trail   RedLight, 0.25초 늦게 따라온다
    │   ├─ Fill    Red + Gloss
    │   └─ Flash   White, 투명 1 (타격 때 0.08초)
    └─ HeavyChip 자리 부족 칩(Plate Red, 기본 숨김)
```

| 상황 | 동작 |
|---|---|
| 대상 지정 | `Adornee` = 닻 파트(노드 위 1.4)를 그 노드로 옮겨 붙임, `Hp/MaxHp`로 채움, `PopIn` 0.12초 |
| 타격(`MineHit`: `nodeId`, `damage`, `hpAfter`, `byUserId`. 유실돼도 되는 연출용이고 HP 바의 원본은 노드 속성 `Hp`) | `Fill` 목표값 갱신(`BarFill`), `Flash`, `Trail`이 따라옴, 데미지 숫자 |
| 깨짐(`NodeBroken`) | `Fill` = 0, 전체 흰 번쩍 0.08초, 0.15초 페이드 후 `Adornee` 해제 |
| 대상 해제 | HP가 가득이면 즉시 숨김, 깎여 있으면 1.5초 유지 후 `PopOut` |
| 다른 플레이어가 캐는 노드 | 표시하지 않는다(내 대상만) |

**떠오르는 숫자** (`World_FloatText` 풀 8개)

BillboardGui 180×70(`MaxDistance` 90) 직계 `Scale` + `Root`(Frame 180×70, 가운데 기준) 아래 `Main`·`Sub`, 닻 파트 `FloatAnchor` 8개(`Workspace.ClientFx`).

| 종류 | 글자 | 스타일 | 연출 |
|---|---|---|---|
| 일반 타격 | `-4` | Display 18, White + Ink 2.5dp | `Float`, 좌우 ±8dp 무작위 |
| 한 방 컷(P1) | `-8` + `한 방!` | Display 26 Gold / Bold 16 | `Float` 0.9초 + `Spark` + 화면 플래시(LowFx에서는 끔) |
| 획득(P1) | `+1.0kg` | Bold 14 White | 광석 칩(`OreChip`)이 가방 아이콘으로 날아가고, 도착하면 가방 아이콘 `Bump`. P0는 바 갱신만 |

- **한 방 컷**은 기획안이 강조한 순간이다(존 1의 돌은 곡괭이 2단계에서 한 방). 서버가 `NodeBroken.oneShot`으로 알려 준다(§7.3). **풀 연출은 처음 3번만**(F3): 플레이어 속성 `OneHitCount`(< 3)로 판정하고 이후는 짧은 팝이다. 첫 한 번은 토스트 '한 방!'도 띄운다(횟수 기록은 서버 `Stats.OneHits`가 하고 속성 `OneHitCount`로 보인다).
- **대상 링**(P1): `World_TargetRing` — 노드 바닥의 얇은 원판 Part(Neon, White, 투명 0.45, 지름 = 노드 너비 + 2, 1.0초 `Pulse`, LowFx에서는 정지, `CanCollide/CanQuery/CanTouch = false`). 월드가 툰 외곽선에 `Highlight`를 쓴다면 클라이언트 동시 한도(255개, `Enabled=false`여도 한 칸을 쓴다)를 같이 쓰므로 대상 표시용 `Highlight`는 따로 추가하지 않는다.
- 떠오르는 숫자는 동시에 8개를 넘지 않는다(풀 재사용).
- **자리 부족 칩**(F1): 가득은 아닌데 겨눈 노드(`Weight`가 남은 용량보다 큼)가 안 들어가면 이름 칩에 '자리 부족'(`mine.too_heavy`)을 보이고 다른 노드로 넘어간다(`NodeUi.isTooHeavy`).
- **예측 타격**(F2): 스윙 프레임에 소리·칩·흔들림을 먼저 내고 `MineHit`과 ±250ms 안에서 맞춘다. 마지막 일격의 히트스톱은 최대 100ms이고 설정 `Config.Play.Feel`로 끈다(`MiningFeedback`).

### 5.5 '가방 가득' 알림과 상인 안내 (P0)

#### 5.5.1 배너

`Toasts`의 큰 토스트(`ToastBanner` 템플릿)로 띄운다.

```
ToastBanner (Plate Red, 240×76)
├─ Icon    IconKit.Bag 36×36, 왼쪽 10dp, 세로 중앙
├─ Title   TextLabel Bold 20(Title) White + 외곽선 2.5dp, 두 줄까지·높이 40 고정  "가방 가득!"
└─ Sub     TextLabel Body 14 White + 외곽선 2dp   "상인에게 가서 팔아요"
```

| 시간(초) | 동작 |
|---|---|
| 0.00 | `BagFull`이 false→true. `bag_full` 사운드. 배너 `PopIn`(스케일 0.6→1.08→1, 0.3초 Back Out), 아이콘 `Shake`. 안내(§5.5.2) 켜짐, ActionButton 빨강, 가방 바 빨강 |
| 2.60 | 배너가 `SlideDown` 퇴장(0.2초). 안내와 가방 바 빨강은 **유지** |

- **자루 팝**(Z8 승인 시, 2주 차 권고): 가득이 되는 순간 배너와 같은 프레임에 등에 멘 자루가 팝한다(`BagVisualController`). 승인 전에는 배너만 뜬다.
- 같은 가득 상태에서는 배너를 다시 띄우지 않는다. 판매로 `BagFull`이 false가 됐다가 다시 true가 되면 새로 띄운다.
- 가득 상태에서 채굴 입력을 하면 작은 토스트 `mine.bag_full`(쿨다운 3초)과 ActionButton `Shake`만 한다.
- **제목 글자(웨이브 4c, W4-58·H-03)**: 제목 칸 폭은 178dp(240 − 아이콘 자리 56 − 오른쪽 6)다. 제목은 Bold 20(`Theme.Type.Title`) + 외곽선 2.5이고 `TextWrapped = true`이며, 칸 높이는 40(Title 20 두 줄)으로 고정한다(크기 (1,-62,0,40), 위치 (0,56,0,2), W4-134). 말줄임과 자동 높이(`AutomaticSize`)는 쓰지 않는다. 부제가 없는 배너는 `ToastController`가 제목을 세로 가운데로 옮기는데, 그 자리에서는 자동 높이가 자라지 않아 둘째 줄이 들어가지 않기 때문이다. 부제가 없는 배너(`toast.soon_zone`)는 40 칸이 판 가운데에 오고 한국어는 한 줄, 영어 'The next area opens soon!'은 두 줄이다(잰 값은 `build/ui/README.md` '웨이브 4c'). 부제가 있는 배너(`toast.bag_full`)는 제목 칸이 y 2~42이고, 글자 한 줄은 전과 같은 가운데(y 22)에 와서 부제(y 42~60)와 겹치지 않는다. 문구는 두 줄 안에 쓴다(세 줄이 필요한 문구는 셋째 줄이 칸에 들어가지 않는다). **부제가 있는 배너의 제목은 한 줄에 들어가는 문구만 쓴다**(두 줄이면 글자가 제목 칸을 꽉 채워 부제와 틈이 없다). 판 240×76은 그대로다.

#### 5.5.2 상인 안내 (`GuideController`)

안내는 3겹이다. 월드에서 멀리 보이는 비콘, 목표 위의 핀, 화면 밖일 때의 가장자리 화살표.

| 층 | 인스턴스 | 규격 | 언제 |
|---|---|---|---|
| 핀 | `World_GuidePin` (BillboardGui, `Adornee` = 목표) | 120×72dp: `Pin` 36 + 이름 칩(Bold 12, 폭 96) + 거리(Caption 12). `AlwaysOnTop = true`, `MaxDistance = math.huge`. 위아래 ±6dp, 0.8초 Sine 흔들림 | 안내 대상이 있는 동안. 대상까지 14스터드(`Config.Play.Ui.guideNearHide`) 안이면 숨긴다. 단 대상이 상인이고 가방에 광석이 있으면(`BagKg > 0`) 14 안에서도 남는다(W4-54) |
| 비콘 | `World_GuideBeacon` (클라이언트가 만드는 Part) | 원기둥 지름 4 × 높이 70스터드, Neon, 색 = 안내 종류 색, 투명도 0.55↔0.70 맥동 1.2초(LowFx는 정적 0.65). `CanCollide/CanQuery/CanTouch = false`, `CastShadow = false`. 목표 바닥에 세운다 | 상인·포탈처럼 멀리서 보여야 하는 목표. 거리 ≤ 14스터드면 숨긴다 |
| 가장자리 화살표 | `HudFx.Canvas.EdgeArrow` | `Pin` 모양 44×44 + 거리 라벨(Caption 12). 허용 영역(§4.1)의 경계에 붙고 목표 쪽으로 회전 | 목표가 화면 밖이거나 카메라 뒤일 때만. 대상까지 14스터드 안이면 숨긴다(상인도 같다) |

| 안내 종류(`Names.GuideKind`) | 색 | 비콘 | 대상 |
|---|---|---|---|
| `merchant` | Gold | 있음 | `Merchant` 모델 위치 |
| `node` | White 핀 + Sky 보조 | 없음 | 단계의 `band`·`ore`에 맞는 가장 가까운 살아 있는 노드(입구 돌·중층 석탄·심층 구리). 폴백은 `TutorialNode`·`GuideMid`·`GuideDeep` |
| `point` | Orange | 있음 | 서버가 계산한 `GuideTarget` 한 점. 1주 차 기본 9단계와 Z1 14단계는 쓰지 않는다(계획 4.3·4.4 `Names.GuideKind` 목록에만 있음) |
| `shop` | — | 없음 | 핀 없음. 상점 버튼 배지를 강제로 켜고 카드 `Next`를 강조한다 |
| `portal` | Sky | 있음 | 포탈 2 모델(태그 `Portal`) |
| `none` | — | 없음 | 안내 없음 |

규칙:

- 안내 대상은 한 번에 **하나**다. 우선순위는 `bag_full`(상인) > `tutorial`(단계가 지정한 대상) > `merchant_hint`(P1). 튜토리얼 대상은 서버가 계산해 플레이어 속성 `GuideKind`·`GuideTarget`(§7.1)으로 주고, 클라이언트는 `GuideController.setOverride(source, kind, target, priority)`로 덮어쓸 수 있다.
- `bag_full` 안내는 `BagFull`인 동안 켜지고, 판매 등으로 `BagFull`이 풀리면 끝난다. 상인 가까이에서는 이렇게 보인다(W4-54. 대상이 상인이고 가방에 광석이 있으면 튜토리얼의 상인 안내도 같다): 14스터드(`Config.Play.Ui.guideNearHide`) 안에서 비콘과 가장자리 화살표가 숨고 **핀은 남는다**. 상인 사거리 `Config.Play.Sell.rangeStuds`(12스터드) 안에서는 핀 문구가 `guide.sell_here`('여기서 팔아요')로 바뀐다. 그래서 12~14스터드 사이에서도 안내가 끊기지 않는다(`BagKg > 0`일 때). 가방이 비었으면 상인 핀도 14 안에서 숨긴다.
- **P1 상인 방향 힌트**: 적재율 ≥ 0.60이고 가득이 아닐 때는 가장자리 화살표만 작게(스케일 0.7, 투명 0.4, 이름 칩 없음) 보여 준다. '돌아갈 방향'을 늘 알려 주는 장치다.
- 설정 `Guide`(길 안내 표시)가 0이어도 `bag_full` 안내는 켜 둔다(채굴이 막힌 상황이라서). 튜토리얼 안내만 끈다.
- 거리 표기는 `Format.meters`(스터드 × 0.28, 'm').

```lua
-- GuideController.edgeArrow (의사코드). rect = 허용 영역(캔버스 dp)
local function edgeArrow(targetPos: Vector3, canvas: Frame, s: number, rect)
	local cam = workspace.CurrentCamera
	local v, onScreen = cam:WorldToScreenPoint(targetPos)             -- 위 여백(GuiInset)을 뺀 GUI 좌표. v.Z < 0 이면 카메라 뒤
	local p = (Vector2.new(v.X, v.Y) - canvas.AbsolutePosition) / s   -- 캔버스 dp 좌표. WorldToViewportPoint를 쓰면 위 여백만큼(58/s dp) 아래로 어긋난다(T18 G-02)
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

- 상인은 월드 태그 `Merchant`(모델 위치 `GetPivot()`로 잰다). 사거리는 `Config.Play.Sell.rangeStuds`(공개 12스터드)이고, 서버는 여유를 더해 다시 검증한다(여유 값은 서버 전용).
- 터치: ActionButton 판매 모드(§5.3.2). PC: 하단 키 칩 `[E] 판매 +21`(`KeyHint` 재사용). 패드: `[X] 판매 +21`.
- 미리보기 금액은 서버가 계산해 주는 `BagValue`(보너스 포함)를 쓴다. UI가 직접 곱하지 않는다.
- 빈 가방이면 판매 모드가 되지 않는다(상인 앞에서도 채굴 모드). 빈 가방으로 PC `E`·패드 `X`를 누르면 서버에 보내지 않고 로컬에서 `Shake` + 토스트 `toast.nothing_to_sell`로 처리한다(`ActionController`, 쿨다운 3초).
- 요청한 뒤 0.5초는 버튼을 잠근다(중복 요청 방지). **판매 연출은 이동·채굴을 막지 않는다.**

#### 5.6.2 상인 이름표 `World_MerchantTag`

- 상인 머리 위 BillboardGui: 이름 칩(Plate Navy, '광석 상인'). `MaxDistance` 120스터드. `HudController`가 만든다.
- 가방이 가득이고 안내가 켜져 있으면 핀(§5.5.2)이 같은 위치에 붙는다.

#### 5.6.3 영수증 `World_SellReceipt` (T16 `SellReceipt`)

```
World_SellReceipt (BillboardGui, 상인 머리 위 +4스터드, Size (0,240,0,200), AlwaysOnTop = true, Active = false)
├─ Scale  UIScale
└─ Root   CanvasGroup (1,1, 가운데 기준)
    ├─ Pop   UIScale
    └─ Card (Plate Navy, 폭 200 × 높이는 줄 수로 계산, AnchorPoint (0.5,1), Position (0.5,0,1,−20))
        ├─ Header  TextLabel Bold 16 Gold  "판매 완료!"
        ├─ Rows    Row 템플릿: 왼쪽 "돌 ×7" (Bold 14 White), 오른쪽 "+7" (Display 14 Gold). 최대 4행, 넘치면 "외 N종"
        └─ Total   TextLabel Display 28 Gold + 외곽선 + CoinIcon  "+21"
```

판은 카드 폭 200에 사방 투명 여백 20을 더한 240×200이고 카드 아래 끝이 판 아래에서 20 위다(외곽선 3과 합계 팝 1.3배가 잘리지 않게).

타임라인(서버 응답이 도착한 시각 = 0):

| t(초) | 동작 |
|---|---|
| 0.00 | 가방 바가 0.5초에 걸쳐 비워지고 `BagIcon` `Shake`, `sell_cha`. 영수증 `PopIn`: 헤더 → 행이 0.12초 간격으로 슬라이드 인(가치가 높은 순) |
| 0.25 | **날아가는 코인(P1)** 시작: 상인의 화면 위치 → `CoinPill`. 개수 `N = clamp(ceil(sqrt(합계)), 3, 14)`, 0.04초 간격, 비행 0.55초(가로 ±40dp 무작위 중간점을 지나는 곡선). 도착마다 `ui_tick`(초당 8번 제한) |
| 0.35 | `Total` 팝(스케일 1.3→1, 0.2초) + 코인 `CountUp` 시작 |
| 1.60 | 영수증이 0.3초 페이드 → 종료(전체 약 2.0초) |

- 연출 2초는 시뮬레이션의 '판매 2초'(`T_SELL`)에 맞춘 길이다. 연출 중에도 움직이거나 캘 수 있다(§12).
- LowFx: 코인 비행 없음, 영수증 행을 한 번에 표시, 카운트업은 즉시 + `Bump` 1회.
- 실패(`SellResult.code`): `TooFar` → `toast.merchant_far`, `Empty` → `toast.nothing_to_sell`, `Unreachable`·`Busy`·그 밖 → `error.generic`. 모두 `ui_deny` + 버튼 `Shake`.
- 튜토리얼 3단계가 이때 완료되면 목표 달성 배너(§5.10.2)를 0.6초 늦춰 영수증과 겹치지 않게 한다.

### 5.7 상점 (P0)

#### 5.7.1 열기와 닫기

- **열기**: 상점 버튼, PC `B`, 패드 `Y`, 트래커의 '상점 열기' 버튼, 임시 가판 앞 맥락 버튼(`ShopController.open({ tab = "bag", highlight = 2 })`처럼 탭·카드를 지정할 수 있다).
- 어디서나 열린다(기획안: 엄지가 닿는 곳의 상점 버튼). 서버는 위치를 보지 않는다. 임시 가판(태그 `ShopStall`) 앞에서는 ActionButton이 '상점'이 되어 같은 모달을 연다(Q17, 클라이언트만). 2주 차에 집 상점이 생기면 위치 제한 여부를 다시 정한다(§12).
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
| `TabRail` | (12,52) 88×256. 탭 버튼 84×56, 간격 8. 선택된 탭은 Cream 면 + Gold 테두리, 나머지는 CreamDeep. 1주 차 탭 2개 `Tab_Pickaxe`·`Tab_Bag`는 미리 들어 있고(`LayoutOrder` 1, 2), 탭이 늘면 `Templates.TabButton`(`LayoutOrder` 0)을 복제해 `Tab_<id>`로 넣는다. 복제한 탭의 `LayoutOrder` = 탭 표(`TABS`) 순서(1부터)이고, 목록(`UIListLayout`, `SortOrder = LayoutOrder`)이 그 순서로 세운다 |
| `CardScroller` | (108,48) 520×244. 가로 `ScrollingFrame`, 좌우·위아래 패딩 8, 카드 간격 12. 카드(156×228)는 위아래 8dp 여백에 놓이고, 외곽선·`Halo`·`NextRibbon`이 카드 밖으로 나오는 만큼이 이 여백 안에 들어와 잘리지 않는다(§5.7.4 '잘림 없음 계산'). 아래 끝(y 292)이 `HintLine` 위 끝과 맞닿고, 위 끝(y 48)은 `Header` 아래(44)에서 4dp 떨어진다 |
| `HintLine` | (108,292) 520×22, Caption 12 |
| 스크롤 버튼 | `ScrollLeft` `ScrollRight` 44×56, 스크롤러 가장자리에 겹쳐 표시, 스크롤할 게 있을 때만(PC·패드). 터치는 스와이프 |

#### 5.7.3 카드 구조 (156×228dp)

`Shop.Templates.ItemCard`를 복제해서 쓴다(뿌리는 `Visible = false`, 복제한 뒤 켠다). `Halo`·`NextRibbon`은 카드 바닥(Base)의 자식이고 나머지는 모두 `Face` 안이다. Plate의 면은 White, 립은 CreamDeep이다(Cream 패널 위에서 카드가 떠 보이게). 내부 좌표는 `Face` 안쪽 기준이다(Face 높이 223, 안쪽 여백 8). 한 화면에 카드 3장이 들어간다(3×156 + 2×12 = 492 ≤ 504). 카드 밖으로 나오는 `Halo`·`NextRibbon`은 스크롤러 여백 8dp 안에 들어오게 잡았다(§5.7.4 '잘림 없음 계산').

```
ItemCard (Plate White/CreamDeep, 156×228)
├─ Halo        투명 Frame(사방 4dp 크게) + UIStroke 3dp(바깥으로 4+3 = 7dp까지 그려진다), 색은 상태가 정한다(Gold·Green·Purple)   (Next·NextShort·Equipped·Soon)
├─ NextRibbon  Plate Gold 64×18, AnchorPoint (0.5,0.5)·위치 (32,10)(카드 기준, 왼쪽 위 모서리가 (0,1)), 회전 −8°, "다음!" Caption 12 Ink          (Next·NextShort 상태만)
├─ Preview     (8,8) 140×64, CreamDeep 면 + 둥근 모서리. Viewport(곡괭이 모델) · IconSlot(가방은 `IconKit.build("Bag", 48, Theme.BagTierColor[tier])` 평면 아이콘, Q27) · EffectChip
│   └─ EffectChip  Plate Gold 칩, 18dp, 오른쪽 아래, 회전 3°, "돌 한 방!" Caption 12 Ink     (타수가 줄 때)
├─ NameLabel   (8,76) 140×20, Label 16 Ink, 가운데, TextTruncate
├─ TierLabel   (8,96) 140×14, Caption 12 GrayDeep, "2단계"
├─ StatA       (8,114) 140×16, Body 14 Ink   곡괭이: "데미지 8" + "(+4)"(GreenInk)    가방: "용량 13kg (+3)"
├─ StatB       (8,130) 140×16, Body 14 Ink   곡괭이: "간격 0.48초"                    가방: "돌 13개 운반"
├─ StatC       (8,146) 140×16, Body 14 Ink   곡괭이: "초당 17" + "(+9)"(GreenInk)    가방: 비움
├─ Action      (8,171) 140×44: BuyButton(Plate Green) 또는 StatusPlate
│   BuyButton:   왼쪽 "구매" Label 16 Ink, 오른쪽 CoinIcon 18 + 가격 Display 16 Ink
│   StatusPlate: 아이콘 + 문구 (아래 상태표)
├─ LockOverlay Frame(카드 전체, Ink 투명 0.35) + Lock 아이콘 32(위치 (0.5, 0, 0, 148): StatA 아래·Action 위) + Reason Caption 12 White(1주 차에는 비움)      (잠금 상태만)
├─ Stamp       TextLabel "구매 완료!" (스탬프 연출용, 평소 숨김)
└─ CheckBadge  Green 원 22 + Check(White) 14, 오른쪽 위 (Equipped 상태만)
```

**자물쇠 자리**(웨이브 4c, W4-58): 잠긴 카드(`Soon`·`LockedZone`·`LockedOrder`)의 `Lock`(32×32, AnchorPoint (0.5,0.5))은 `LockOverlay` 안 (0.5, 0, 0, 148), 곧 `Face` 기준 x 62~94·y 132~164에 둔다. 제목(`NameLabel` 76~96)·단계(`TierLabel` 96~110)·주 스탯(`StatA` 114~130)·`Action`(171~)에는 닿지 않고, `StatB`·`StatC` 줄의 가운데(가로 62~94)는 가려질 수 있다(잠긴 카드의 스탯은 맛보기다). 잠금 사유는 `Reason`이 아니라 `StatusPlate`가 보인다(`ShopController`가 `Reason`을 늘 비운다). `Reason` 칸(y 138~170)은 자물쇠와 겹치므로 `Reason`에 글자를 쓰게 되면 다시 배치한다. 경계 계산은 `build/ui/99_validate`의 '상점 카드 자물쇠' 줄이다. 웨이브 3까지의 자리 (0.5, 0, 0.4, 0)(y 73~105)는 제목과 단계를 덮었다(T18 H-02).

**타수 칩**: 곡괭이 카드의 `EffectChip`은 `Preview` 안에 하나만 둔다. 타수가 줄어드는 광석이 여럿이면 가장 낮은 등급(일반 광석)을 칩에 쓰고, 나머지는 카드를 탭했을 때 뜨는 작은 말풍선(P1)에 `돌 2타 → 1타`, `석탄 7타 → 4타` 식으로 나열한다. 타수가 1이 되지 않으면 칩은 `돌 {from}타 → {to}타` 형식(`shop.hits`)이다.

#### 5.7.4 카드 상태

판정 순서대로 첫 번째로 맞는 것을 쓴다. `t` = 현재 단계(`PickaxeTier` 또는 `BagTier`).

| 순서 | 상태 | 판정 | 카드 외형 | 하단 영역 |
|---|---|---|---|---|
| 1 | `Equipped` 사용 중 | `tier == t` | `Halo` Green 3dp, 오른쪽 위 `Check` 배지 | StatusPlate Green: `Check` + '사용 중' |
| 2 | `Owned` 보유 | `tier < t` | 전체 60% 투명 + 회색 톤 | StatusPlate Gray: '보유' |
| 3 | `Soon` / `LockedZone` | 해당 존이 아직 안 열림(존이 `Config.getMaxZone()`보다 크면 `Soon`, 아니면 속성 `MaxZone`보다 클 때 `LockedZone`) | `Halo` Purple 2dp + `LockOverlay` | `shop.state.soon` 또는 `shop.state.locked_zone`(존 이름) |
| 4 | `Next` 다음(살 수 있음) | `tier == t+1` 이고 `Coins ≥ 가격` | **`Halo`(Gold 링) + 리본 '다음!' + 리본 `Pulse`(3번 뒤 정지)**. 카드는 키우지 않는다(아래) | BuyButton Green |
| 5 | `NextShort` 다음(코인 부족) | `tier == t+1` 이고 `Coins < 가격` | `Halo` Gold(맥동 없음) + 리본 | BuyButton Gray(가격 글자 RedDeep) + `HintLine`에 `shop.need_more` |
| 6 | `LockedOrder` 순서 대기 | 그 밖(`tier > t+1`) | 70% 투명 + `Lock` | StatusPlate Gray: '이전 단계를 먼저 사요' |
| — | `Maxed` | 모든 단계 구매 | 마지막 카드가 `Equipped` | `HintLine`에 `shop.state.maxed` |

- **1주 차 처음 상태**: 곡괭이는 1(`Equipped`)·2(`Next`)·3(`Soon`), 가방은 1(`Equipped`)·2(`Next`)·3(`LockedOrder`)·4(`Soon`). **아직 안 열린 존의 카드는 첫 한 장만 `Soon`으로 보이고 나머지는 숨긴다**(스크롤 길이와 스포일러를 줄인다).
- `Next`/`NextShort`는 한 탭에 최대 1장이다. 열릴 때 스크롤러가 그 카드를 가운데로 0.3초(Quad Out) 끌어온다.
- **Next 강조는 카드를 키우지 않는다.** 카드(228)는 스크롤러(244) 안에 위아래 8dp 여백만 두고 들어 있고, `ScrollingFrame`은 자손을 늘 자른다. 그래서 카드를 1.04배로 키우거나 `Pulse`를 카드·`Halo`에 걸면 위아래가 잘린다. `Pulse`(`Theme.Motion.Pulse`, 1→1.06→1, 세 번)는 `NextRibbon` 하나에만 건다. 리본의 AnchorPoint가 (0.5,0.5)라 가운데를 축으로 커진다. LowFx면 맥동 없이 정적이다.

**잘림 없음 계산** (dp, 카드 가장자리에서 바깥으로 나오는 길이. 스크롤러 여백은 위·아래·왼쪽·오른쪽 모두 8. `99_validate`가 트리 값으로 같은 계산을 한다)

| 요소 | 바깥으로 나오는 길이 | 남는 여백 |
|---|---|---|
| 카드 외곽선(Plate Ink 3, Border) | 3 | 5 |
| `Halo` Gold·Green(프레임 +4, UIStroke 3) | 7 | 1 |
| `Halo` Purple(`Soon`, 2dp) | 6 | 2 |
| `NextRibbon`(회전 −8°, 외곽선 2 포함) | 위 5.6, 왼 3.2(오른쪽·아래는 카드 안) | 위 2.4, 왼 4.8 |
| `NextRibbon` 펄스 최대(1.06배) | 위 6.6, 왼 5.3 | 위 1.4, 왼 2.7 |

가장 빡빡한 곳은 `Halo`(여유 1dp)다. `Fit`과 `Canvas.Scale`은 패널 전체에 걸려 여백도 같은 비율로 줄어든다. `Fit`은 680×320에서 0.95배(`Halo` 여유 0.95dp), 750×333에서 0.99배, 693×351·870×340·683×469·1280×684에서 1.0배라 6개 캔버스 모두 잘림이 없다. 위 여백 58로 다시 잡은 화면(§2.1)에서는 `Fit`이 기기 시뮬레이터 843×332에서 0.9875(T18 IA 실측), 실폰 추정 750×311에서 0.92, 693×327에서 0.97, 870×318에서 0.94, 683×454와 PC에서 1.0이다(식 min(1, (폭 − 16) ÷ 640, (높이 − 16) ÷ 320)). 패널 전체가 같은 비율로 줄 뿐이라 잘림은 없다. 고치기 전 값(스크롤러 520×236·패딩 4, 리본 (−6,−6))은 `Halo`의 위·아래 변이 통째로(3dp) 잘리고 리본이 위로 약 8.6dp 잘렸다. 참고: 이웃한 카드의 `Halo`끼리는 카드 간격 12 안에서 2dp 겹친다(7 + 7 − 12). `Equipped`(Green)와 `Next`(Gold)가 나란한 기본 모습에서 두 링이 맞닿아 보일 수 있다. 잘림이 아니라 모양이라 이번에는 그대로 두고 스크린샷에서 본다(§10.5-10).

#### 5.7.5 표시 값 계산

값은 **`Config`에서 읽고**, 서버 값을 따로 계산해 믿지 않는다.

| 표시 | 공식 |
|---|---|
| 곡괭이 `데미지` (`StatA`) | `Config.Pickaxes[t].damage` (기획안 4, 8) — 근력 보정은 1주 차에 없다 |
| `간격` (`StatB`) | `Config.Pickaxes[t].swingInterval` (0.50, 0.48). 변화량은 쓰지 않는다(작아서 의미가 적다) |
| `초당` (`StatC`) | `round(damage / swingInterval)` (기획안 표의 8, 17) |
| 변화량 `(+4)`, `(+9)` | 다음 단계 값 − 현재 단계 값. GreenInk. `Next`/`NextShort` 카드에만 붙는다 |
| 타수 | 현재 존(1주 차 1) 광석마다 `hits(t, o) = ceil(o.hp / damage_t)`. 현재 → 다음에서 **줄어드는 광석**만 비교. 일반 광석이 1타가 되면 `EffectChip` '돌 한 방!' |
| 가방 `용량` | `Config.Bags[t].capacityKg` (10, 13, 16). 펫·패스 보너스는 가방 바에서만 반영 |
| `운반` | `floor(용량 / 현재 존 일반 광석 무게)` → '돌 13개 운반' |
| 가격 | `Config.Pickaxes[t].priceCoins`, `Config.Bags[t].priceCoins` → `Format.coins` |

예: 곡괭이 2단계 카드는 '데미지 8 (+4) / 간격 0.48초 / 초당 17 (+9)'이고, 돌 HP 8이므로 2타 → 1타가 되어 칩 '돌 한 방!'이 붙는다(석탄 28 HP는 7타 → 4타, 구리 80 HP는 20타 → 10타).

#### 5.7.6 구매 흐름

1. 구매 버튼 탭 → 카드 `pending`(버튼 안에 점 3개 애니메이션, 다른 구매 버튼 잠금) → `ShopBuy(kind, tier)` 요청(RemoteFunction, `kind` = `"Pickaxe"`/`"Bag"`, 정직한 UI는 현재 + 1 단계만 보낸다, §7.3).
2. **성공**: 카드 흰 번쩍 0.1초 + '구매 완료!' 스탬프(−4°, 스케일 1.4→1, 0.25초 Back Out), `ui_buy`, 코인 `−N`을 **즉시** 반영(§5.1), 카드 상태를 다시 계산(구매한 카드가 `Equipped`, 다음 카드가 `Next`로 승격, 스크롤러가 새 `Next`로 0.3초 이동), 토스트 `toast.buy_ok`. 곡괭이는 손에 든 모델이 바뀌는 월드 연출(개발·아트). 상점은 **열린 채** 둔다.
3. **실패**: 아래 표. 3초 안에 응답이 없으면 `toast.buy_fail`로 풀고 `pending`을 해제한다.

| 결과 코드(`Names.Code`) | 처리 |
|---|---|
| `NoCoins` | 버튼 `Shake`, `ui_deny`, 토스트 `toast.not_enough_coins`(필요 금액) |
| `Order`, `Owned` | 조용히 카드 상태를 서버 값으로 다시 계산한다(UI가 앞서 있었던 것) |
| `Locked` | 토스트 `shop.state.locked_zone` |
| `Busy` | 토스트 `toast.busy` |
| `BadArgs`, `NotLoaded`, `RateLimited`, `ServerError`, 시간 초과 | 토스트 `toast.buy_fail` |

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
	-- 이후: { id = "pet", kind = "randombox" }, { id = "pass", kind = "robux" } ...
}
```

- 탭 순서는 `LayoutOrder`다. 복제한 탭의 `LayoutOrder`는 `TABS`에서의 순서(1부터)이고, 미리 들어 있는 `Tab_Pickaxe`(1)·`Tab_Bag`(2)가 있는 `id`는 그것을 쓰고 없는 `id`만 `Templates.TabButton`을 복제한다.
- 탭이 4개를 넘으면 `TabRail`이 세로로 스크롤한다.
- `CardScroller`: `ScrollingDirection = X`, `AutomaticCanvasSize = X`, `ScrollBarThickness = 0`.
- 게임패드: 카드·탭은 `Selectable`, 십자키로 이동, A로 구매, B로 닫기. `SelectionImageObject`는 금색 둥근 테두리.

### 5.8 첫 15분 목표 트래커 (P0)

#### 5.8.1 구조

```
ObjectiveCard (Plate Navy, 208×36 접힘 / 최대 136 펼침, Position (0,12, 0.28,0))
└─ Face
    ├─ Header      Frame, 높이 22
    │   ├─ Badge     TextLabel Caption 12 Gold Bold  "목표 3/N" (N = 활성 표의 단계 수. 기본 표 9, Z1 승인 시 14)
    │   └─ Chevron   Frame 28×28(Icon = IconKit.Chevron) + HitArea 44×44 (접기/펼치기)
    ├─ StepText    TextLabel Label 16 White, 최대 2줄, TextWrapped
    ├─ Row3        진행량이 있는 단계는 Progress(Track 12dp ─ Fill Green + Count Caption "3/5"), 없으면 NextPreview(Caption 12 Slate "다음: 천 가방 사기")
    ├─ SideLine    TextLabel Caption 12 Sky. Row3와 Footer 사이 한 줄, 기본 숨김, 접힘일 때 숨김. 보조 문구(숨은 보물 힌트 등)를 `ObjectiveController`가 그린다
    └─ Footer      Frame, 높이 28
        ├─ RewardChip  Plate Gold 작은 칩 ─ Face ─ Icon(Coin 14) · Amount "+20"
        └─ ActionChip  Plate Sky 시각 28 + HitArea 44: 길 안내 단계는 '길 안내' 토글, 구매 단계는 '상점 열기'
```

- **펼침 136dp**(SideLine이 있을 때) = 위 여백 8 + Header 22 + StepText 34 + Row3 14 + SideLine 14 + Footer 28 + 요소 간격 8 + 아래 여백 3 + 립 5. **SideLine이 없으면 120dp**(SideLine 14와 간격 2가 빠진다). **접힘 36dp** = 한 줄: `3/N` + 현재 문구 한 줄(Bold 14, 말줄임) + Chevron.
- **SideLine 켜짐·꺼짐 배치**: `ObjectiveController`가 보조 줄을 다시 그릴 때(`refreshSide()`) 카드 높이와 `Footer`를 함께 바꾼다. 켜지면 카드 높이 `HeightExpanded`(136), `Footer.Position`의 Y 오프셋 `FooterY`(100)이고, 숨으면 카드 높이 `HeightExpandedNoSide`(120), Footer의 Y 오프셋 `FooterYNoSide`(84)다. 두 경우 모두 Footer(28dp)가 `Face`(카드 높이 − 립 5) 안에 아래 여백 3dp로 들어오고, Footer를 올리지 않으면 `Face` 밖으로 13dp(카드 바닥 밖으로 8dp) 삐져나온다. 값은 코드에 쓰지 말고 카드 속성에서 읽는다.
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

기획안 '첫 15분 흐름' 중 1주 차에 있는 단계만 담았다. 이 표는 **기본 표**(`Config.Play.Objectives`)이고 계획 6.1의 표와 같다(다르면 계획이 이긴다). 보상 합계는 기획안의 '튜토리얼 퀘스트 보상 약 100코인'이다(확정).

| # | id | 문구 키 | 진행 표시 | 완료 조건(서버, `경로 ≥ 값`) | 안내(`GuideKind`) | 건너뛰기(`skip`) | 보상 | 기획안 근거 |
|---|---|---|---|---|---|---|---|---|
| 1 | `first_ore` | `obj.first_ore` | 돌 n/3 | `Stats.TotalOres ≥ 3` | `node`: 서버가 플레이어마다 가장 가까운 살아 있는 입구 돌을 계산(F4, 폴백 마커 `TutorialNode`). 핀 + 가장자리 화살표 | | 10 | 0분: 화살표가 입구의 돌을 가리킨다 |
| 2 | `fill_bag` | `obj.fill_bag` | 가방 `BagKg/BagCapacity` | `Stats.BagFulls ≥ 1` | `none` | | 5 | 0~1분 |
| 3 | `first_sell` | `obj.first_sell` | 없음 | `Stats.SalesCount ≥ 1` | `merchant`: 비콘 + 핀 + 화살표 | | 10 | 1분: 첫 판매 |
| 4 | `buy_bag2` | `obj.buy_bag2` (천 가방) | 코인/가격 막대 | `Gear.BagTier ≥ 2` | `shop`: 상점 버튼 배지 + 카드 `Next` | `Zones.TeaserPeak ≥ 60` | 10 | 1분: 천 가방 15코인 |
| 5 | `buy_pick2` | `obj.buy_pick2` (돌 곡괭이) | 코인/가격 막대 | `Gear.PickaxeTier ≥ 2` | `shop` | `Zones.TeaserPeak ≥ 80` | 15 | 2분: 돌 곡괭이 25코인 |
| 6 | `one_hit` | `obj.one_hit` | 없음 | `Stats.OneHits ≥ 1` | `node`(입구 돌) | `Zones.TeaserPeak ≥ 80` | 10 | 2분: 돌이 한 방에 깨지는 첫 쾌감 |
| 7 | `buy_bag3` | `obj.buy_bag3` (가죽 가방) | 코인/가격 막대 | `Gear.BagTier ≥ 3` | `shop` | `Zones.TeaserPeak ≥ 160` | 20 | 8분: 가죽 가방 80코인 |
| 8 | `deep_copper` | `obj.deep_copper` | 구리 n/3 | `Stats.OreCounts.Copper ≥ 3` | `node`(심층 구리, 폴백 마커 `GuideDeep`) | | 20 | 8분: 심층 구리 채광 퀘스트 |
| 9 | `save_portal` | `obj.save_portal` (400) | 코인 n/400 | `Zones.TeaserPeak ≥ 400` | `portal`(포탈 2). 보조 줄: 숨은 보물 힌트(Z5 승인 시) | | 0 | 15분: 포탈 2 해금 400코인(총 Lv 10 조건은 2주 차) |

진행 표시 칸은 `ObjectiveController`의 Row3가 `check.path`로 정한다: `Stats.TotalOres`·`Stats.OreCounts.*`·`Zones.TeaserPeak` = 진행 막대 현재/목표, `Stats.BagFulls` = 가방 kg 막대, `Gear.BagTier`·`Gear.PickaxeTier` = 코인/가격 막대, 그 밖 = `NextPreview`. 가격 칩 요소는 없다(W3-40).

- 1주 차에 **없는** 단계: 5분의 '집·러닝머신·벤치프레스 안내, 기구 Lv2, 기구 속도 ×2 상품 노출', 0분의 '튜토리얼 펫', 15분의 '총 Lv 10 조건'. 모두 2주 차 이후 시스템이다.
- 단계 9가 이 구간의 **저축 목표**다. 8분 이후 살 것이 없어지는 빈 구간을 400코인 모으기로 채운다. 달성하면 토스트 `toast.soon_zone`('다음 지역은 곧 열려요!')과 종료 카드가 뜬다(§12 질문 3).
- **종료 카드**: 트래커가 `obj.done_all` + `obj.save_portal.sub` 칩으로 바뀌고 5초 뒤 접힌다. `TutorialStep = 단계 수 + 1`(완료, 기본 표에서는 10). 이후에는 일일 퀘스트 요약으로 소스를 바꾼다(§9).

**Z1 승인 시 (패키지 `ObjectiveLadder`, 14단계)**: `Config.Package.ObjectiveLadder`가 켜지면 위 9단계 대신 아래 14단계가 쓰인다(보상 합 100은 그대로, 두 표 사이의 전환은 데이터 이전 없이 계획 4.10 규칙으로 처리한다). 배지는 '목표 n/N'이고 N은 활성 표의 단계 수라 고정 숫자를 쓰지 않는다. 문구 키는 `obj.<id>`이고, 쇠사슬(Z2)이 없으면 `save_*` 단계는 대체 문구 `obj.<id>.coins`('코인 n 모으기')로 바뀐다.

| # | id | 보상 | 메모 |
|---|---|---|---|
| 1~6 | `first_ore`, `fill_bag`, `first_sell`, `buy_bag2`, `buy_pick2`, `one_hit` | 5, 5, 5, 5, 10, 5 | 9단계 표와 같은 단계(보상만 다르다) |
| 7 | `coal_3` | 15 | 중층 석탄 3개(안내 폴백 마커 `GuideMid`) |
| 8 | `buy_bag3` | 15 | |
| 9 | `copper_3` | 20 | 심층 구리 3개(폴백 `GuideDeep`) |
| 10~12 | `save_100`, `save_200`, `save_300` | 5, 5, 5 | `Zones.TeaserPeak` 최고치로 판정, 보조 줄에 숨은 보물 힌트(Z5 승인 시) |
| 13~14 | `save_350`, `save_400` | 0, 0 | `save_400` 뒤에 포탈 안내(`portal`)와 종료 카드 |

#### 5.8.4 안내 연동과 서버 계약

- 각 단계의 안내(종류·좌표)는 서버가 계산해 플레이어 속성 `GuideKind`·`GuideTarget`으로 보내고(F4) `GuideController`가 읽는다. `ActionChip`의 '길 안내' 토글은 설정 `Guide`(속성 `Setting_Guide`)와 같은 값이다.
- 단계 정의(문구 키, 목표 수, 안내, 보상)는 `Config.getObjectives()` 한 표(기본 `Config.Play.Objectives` 9단계, Z1 승인 시 `Config.Package.ObjectiveLadder` 14단계)를 서버·클라가 같이 읽는다. 단계 형식(`text`·`skip`·`side`)은 계획 6.1이다. 완료 판정과 보상 지급은 **서버**가 한다.
- 서버 속성 `TutorialStep`(1부터, 완료하면 단계 수 + 1), `TutorialProgress`, `TutorialRewardLeft`와 완료 알림 `Notify("goal", key, params)`(§7). 별도 완료 리모트는 없다.
- 진행은 프로필에 저장한다(`Tutorial.StepIndex`·`Rewarded`·`RewardedCoins`, 4.5). 이미 조건을 만족한 단계는 서버가 지나가며 보상을 주되 지급 누계가 100을 넘지 않는다(`min(보상, 100 − 누계)`). 건너뛰기·표 전환 규칙은 계획 4.10이다.
- 분석의 온보딩 퍼널은 2주 차 이후다(§7.7). 15분 테스트의 이탈 지점은 서버 로그 `[SMT][Beat]`와 `TutorialStep`으로 읽는다.

#### 5.8.5 첫 60초 스토리보드 (검수·QA용)

위 규칙이 합쳐졌을 때 한 판이 이렇게 흘러야 한다. 시뮬레이션 수치(돌 1코인·1kg·HP 8, 낡은 곡괭이 4데미지 0.5초, 작은 주머니 10kg)와 §5.8.3 보상을 썼다.

| 시각 | 플레이어 | 화면에서 일어나는 일 |
|---|---|---|
| 0:00 | 접속 | `Loading`이 1초 이상 보이고 0.4초 페이드로 사라진다 |
| 0:03 | 스폰 | 코인 0, 가방 `0 / 10 kg`(Green). 목표 1 '화살표를 따라 돌을 캐요' 카드가 들어온다. 첫 돌에 핀 + 가장자리 화살표. 터치는 ActionButton 위 말풍선, PC는 하단 키 칩 |
| 0:10 | 돌 앞에서 누르고 있기 | 힌트 사라짐, HP 바, 스윙 펄스, 데미지 숫자 `-4` |
| 0:12 | 첫 돌이 깨짐(2타) | 광석 칩이 가방으로 날아가고 `1 / 10 kg`. 목표 진행 1/3 |
| 0:20 | 돌 3개 | 목표 1 완료(+10): 달성 배너, 코인 `+10`. 목표 2 '가방을 가득 채워요'로 넘어간다 |
| 0:28 | 가방 7 / 10 | 바가 Gold, 이동 감속 칩 `이동 −34%`(7/10 × 49%) |
| 0:35 | 가방 10 / 10 | 바 Red + '가득!', 배너 '가방 가득!', ActionButton 빨강. 목표 2 완료(+5) → 목표 3 '상인에게 광석을 팔아요' + 상인 비콘·핀·화살표 |
| 0:45 | 상인 14 → 12스터드 안 | 14 안에서 비콘·화살표가 꺼지고 핀은 남는다. 12 안에서 핀이 '여기서 팔아요', ActionButton이 초록 '판매'(+10) |
| 0:46 | 탭 | 영수증 `돌 ×10 +10`, 코인 날아감, 코인 15 → 25. 목표 3 완료(+10) → 코인 35 |
| 0:50 | 목표 4 '상점에서 천 가방 사기' | 상점 버튼에 `!` 배지 맥동, 트래커에 '상점 열기' 칩 |
| 0:55 | 상점 열기 | '가방' 탭이 먼저 열리고 천 가방 카드가 `다음!`으로 가운데에 와 있다(용량 13kg (+3), 돌 13개 운반, 가격 15) |
| 1:00 | 구매 | 코인 35 → 20, '구매 완료!' 스탬프, 가방 바 용량이 `13 kg`으로 바뀐다. 목표 4 완료(+10) → 목표 5 '상점에서 돌 곡괭이 사기' |

### 5.9 설정 (P0 일부, 이펙트 줄이기 자리)

`SettingsButton`(SideMenu 위쪽)으로 연다. 패널 폭 420dp, 높이는 캔버스 높이 − 16dp(위아래 8dp씩)이고 415dp에서 멈춘다(Plate Cream). 415 = 머리 44 + 줄 창 338 + 꼬리 28 + 립 5, 줄 창 338 = 내용 336 + 여유 2dp다(웨이브 3, W3-52. 내용 336 = 보이는 6줄 × 48 + 간격 5 × 8 + 위아래 패딩 4 + 4. 캔버스 배율이 소수(0.85·1.05·1.1·1.333)여도 계산 오차로 스크롤 막대 자리가 잡히지 않게 하는 여유다). 그래서 캔버스 높이가 431dp 이상이면 보이는 줄이 스크롤 없이 다 들어간다. PC는 `Row_ButtonScale`이 숨어 5줄이다(아래 '패널 높이는 보이는 6줄 기준이다'. T18 H K8-04 실측: Studio Play 788×675, 캔버스 약 841×658에서 패널 420×415dp, 줄 창 338dp, 스크롤 막대 없음). 그보다 낮은 터치 화면에서는 패널이 줄고 줄 창에 스크롤이 남는다(줄 높이 48은 그대로): 기기 시뮬레이터 843×390(캔버스 843×332)은 패널 316·줄 창 239(T18 IA 실측), 실폰 844×390 추정(캔버스 750×311)은 295·218, 640×360(캔버스 약 693×327)은 약 311·234다(위 여백 58, §2.1). 컨트롤러 없이 트리만으로 되며 `Fit`은 1로 둔다.

```
Panel (Plate Cream, 폭 420 · 높이 = 캔버스 − 16, 최대 415. `SizeLimit`(UISizeConstraint, MaxSize 420×415)와 `Fit`(UIScale 1)이 붙어 있다. 아래는 모두 Face 안)
├─ Header   44dp: Title "설정" + CloseButton
├─ Rows     ScrollingFrame 세로, 높이 = Face − 72(머리 + 꼬리), 행 높이 48, 간격 8, 좌우 패딩 12, 위아래 패딩 4 (415dp 패널에서 줄 창 338이라 내용 336보다 2dp 크고 6줄이 다 보이고 위에서부터 이 순서, `Names.Setting`과 1:1인 7행. 스크롤이 남는 화면에서는 두께 8dp `Sky` 막대가 오른쪽 여백에 보인다)
│   ├─ Row_LowFx       토글   이펙트 줄이기 (+ 설명 한 줄)   Setting_LowFx 0/1
│   ├─ Row_Sfx         토글   효과음                          Setting_Sfx 0/1
│   ├─ Row_Language    분할 3칸  언어 자동/한국어/English       Setting_Language 0/1/2
│   ├─ Row_Guide       토글   길 안내 표시                    Setting_Guide 0/1
│   ├─ Row_UiScale     분할 3칸  UI 크기 작게/보통/크게         Setting_UiScale 0/1/2
│   ├─ Row_ButtonScale 분할 2칸  채굴 버튼 크기 보통/크게 (터치가 아니면 SettingsController가 숨김)   Setting_ButtonScale 0/1
│   └─ Row_Music       토글   배경음악 (음악이 생길 때까지 Visible = false)   Setting_Music 0/1
└─ Footer   28dp, Face 아래에 붙음: "빌드 <PlaceVersion> · 서버 <JobId 앞 6자 또는 studio>"  (Caption 12 GrayDeep, 15분 테스트 기록과 대조용. Studio Play는 PlaceVersion 0)
```

- **토글**: Plate 56×28 알약 + 원형 손잡이. 켬 Green, 끔 Gray. 탭하면 손잡이가 0.12초 이동한다. 행 전체(높이 48)가 히트 영역이다.
- **분할 컨트롤**: 칸이 이어진 알약(칸 높이 36, 히트는 행 높이 48), 선택된 칸이 Gold. 칸 수는 `Config.Play.Settings`의 값 개수(Language 3, UiScale 3, ButtonScale 2)이고 칸 `Opt_<값>`의 번호가 곧 정수 코드다.
- **음악 행**(`Row_Music`)은 음악이 생길 때까지 `Visible = false`다. '준비 중' 줄과 왼손 모드 줄은 만들지 않는다(Q27).
- **패널 높이는 보이는 6줄 기준이다**(웨이브 2d, W2-49): 터치가 아니라서 `SettingsController`가 `Row_ButtonScale`을 숨기면(5줄, 내용 280) 415dp 패널의 줄 창 아래에 58dp 빈칸이 남는다(줄 창 338 − 280, 스크롤은 없다). 음악 행(`Row_Music`)을 켜면(7줄, 내용 392) 415dp 패널에서도 스크롤이 남으므로, 그때 `SizeLimit`의 최대 높이를 471(= 44 + 392 + 28 + 5 + 여유 2)로 올린다(키트 `build/ui/50_settings.luau`의 줄 수 상수와 `99_validate`의 기대값을 같이 고친다).
- 값은 정수 코드이고 범위·기본값의 원본은 `Config.Play.Settings`다: `LowFx` 0, `Sfx` 1, `Music` 1, `Language` 0(0 자동, 1 한국어, 2 English), `Guide` 1, `UiScale` 1(0 작게 0.9, 1 보통 1.0, 2 크게 1.15), `ButtonScale` 0(0 보통 1.0, 1 크게 1.2). 범위 밖 값을 보내면 서버가 `REMOTE_BADARGS`로 거절한다(클램프하지 않는다).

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

**저장**: 값이 바뀌면 즉시 로컬에 반영하고, 같은 키는 1초 디바운스 뒤 클라이언트가 `SettingsSet(key, value)`(key는 열거형, value는 정수)를 보낸다. 서버가 허용 키와 값 범위만 검증해 `Settings`에 저장하고 속성 `Setting_<Key>`로 돌려준다(4.3, §7.5). 프로필 템플릿에 `Settings` 자리를 지금 만들어 두면 이후 설정이 늘어도 마이그레이션이 필요 없다(`Reconcile`이 새 키를 채운다).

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
| `reward` | Gold(글자 Ink) | `Coin` | 코인 지급 `+N` |
| `levelup`, `discover`, `stamp`, `chain`, `cache` | 종류별(카드 또는 작은 토스트) | 종류별 | 패키지 Z3·Z4·Z2·Z5 승인 시. `ToastController.registerRenderer(kind, fn)`로 패키지가 카드를 등록하고, 없으면 기본 토스트 |

- 작은 토스트 240×36(Plate), 아이콘 16 + 텍스트 Bold 14 한 줄(말줄임). `SlideDown`, 2.2초 표시. 배너는 2.6초.
- 칸 구조: `ToastStack`의 직계는 투명 Frame `Toast_<id>`(240 × 종류별 높이)이고 그 안에 CanvasGroup `Group`(Position (−16,−8), Size (1,32,1,16))이 내용을 가운데에 둔다(외곽선·배너 팝이 안 잘리게 사방 여백). 퇴장 페이드의 `GroupTransparency`는 `Group`에 건다.
- **큐**: 동시에 최대 3개(배너 포함). 같은 키는 1.5초 안에 합친다(중복 제거). 우선순위는 `error` > `banner` > `goal` > `success` > `warn` > `info`. 더 높은 것이 오면 가장 오래된 낮은 것을 밀어낸다.
- 서버가 보내는 일반 알림 `Notify(kind, key, params)`도 같은 큐를 쓴다.

#### 5.10.2 목표 달성 배너

Plate Gold 240×56: `Check` 아이콘 + '목표 달성!'(Label 16 Ink) + 보상 칩 `+20`. 2.2초. 영수증·구매 연출과 겹치면 0.6초 뒤로 민다. 서버의 `Notify("goal", key, params)`가 띄우고, 표 전환·건너뛰기로 생긴 연쇄 완료는 축하 없이 조용히 처리한다.

#### 5.10.3 로딩 화면 (`Loading`, P0)

- 구성: 배경 Navy→NavyDeep `UIGradient`, 워드마크(§3.9), 스피너(`Coin` 아이콘이 팽이처럼 도는 연출: 가로 스케일 1→−1 반복 1.2초), 팁 한 줄(4개 순환, 3초 간격, Body 14 Slate), 아래에 `빌드 <PlaceVersion> · 서버 <JobId 앞 6자 또는 studio>`(Caption. Studio Play는 PlaceVersion 0).
- **닫히는 조건**: `DataLoaded == true` + 캐릭터 스폰 + 최소 표시 1.0초. 0.4초 페이드.
- `Config.Play.Ui.loadingSlowSeconds`(10초)가 넘으면 `SlowLabel`에 `loading.slow` 문구를 띄운다. 저장 불러오기에 실패하면 서버가 `Kick`하고 메시지는 일반 문구 `kick.generic`이다(사유 비공개, 서버가 플레이어 언어로 `Strings.get`). `LoadingController`는 `Early = true`로 가장 먼저 시작한다.
- 트리: `Backdrop`(Active) ─ `Wordmark`(`Line1`·`Line2`·`SubLabel`) · `Spinner` · `TipLabel` · `SlowLabel` · `VersionLabel`.
- 로딩 중에는 입력을 받지 않는다(`Active = true`로 덮는다).
- P2: `ReplicatedFirst`에서 더 일찍 띄우는 로딩 화면.

#### 5.10.4 깊이 칩 (`DepthChip`, P1)

- 3칸 알약 `입구 / 중층 / 심층`, 각 칸 66×20. 현재 칸은 Gold 면 + Ink 글자, 나머지는 NavyDeep + Slate 글자. 칸이 바뀔 때 `Bump`.
- 판정: `Merchant` 모델 위치까지의 거리 `d`로 `d < 85` 입구(`Entrance`), `d < 173` 중층(`Mid`), 그 이상 심층(`Deep`). 레벨 디자인의 문 위치이고 값은 `Config.Play.Ui`(`depthMidFrom`, `depthDeepFrom`)에 있다. 칸 이름은 `Seg_Entrance`·`Seg_Mid`·`Seg_Deep`이다.
- 목적: 기획안의 유일한 전략 결정('얼마나 깊이 들어갈까')을 늘 화면에 보이게 한다. 단계 8(심층 구리)에서 특히 쓸모 있다.

#### 5.10.5 존 도착 배너 (P2)

존 입장 시 큰 토스트로 존 이름('초원 채석장')을 보여 준다. 배너 템플릿을 재사용하고 키는 `zone.enter`.

---

## 6. GUI 계층과 소유자

### 6.1 ScreenGui 목록

공통 속성: `ResetOnSpawn = false`, `ZIndexBehavior = Sibling`, `AutoLocalize = false`, `IgnoreGuiInset`은 건드리지 않는다. **StarterGui 아래에는 스크립트를 두지 않는다**(Script·LocalScript·ModuleScript 0). 컨트롤러는 `StarterPlayer.StarterPlayerScripts.Client.Controllers`의 ModuleScript이고 `Client.Main`이 폴더를 훑어 시작한다(계획 3장). 각 ScreenGui는 `Templates`(Folder)와 `Canvas`(Frame)를 직계 자식으로 둔다(`ModalDim`만 `Dimmer` 하나). Roblox 기본 UI(상단바, 채팅)는 항상 PlayerGui 위에 그려진다.

| ScreenGui | DisplayOrder | ScreenInsets | 처음 `Enabled` | 컨트롤러(`Client.Controllers`) | 내용 |
|---|---|---|---|---|---|
| `Hud` | 10 | CoreUISafeInsets | true | `HudController`(+ 일부는 `ActionController`, `ObjectiveController`) | StatusBlock, MockBadge, ObjectiveCard, SideMenu, ActionButton, DepthChip, TouchHint, KeyHint |
| `HudFx` | 20 | CoreUISafeInsets | true | EdgeArrow는 `GuideController`, FlyLayer는 `HudController`, ScreenFlash는 T15 `MiningFeedback` | EdgeArrow, FlyLayer, ScreenFlash |
| `ModalDim` | 39 | None | false | `ModalManager` | Dimmer |
| `Shop` | 40 | CoreUISafeInsets | false | `ShopController` | Panel |
| `Settings` | 50 | CoreUISafeInsets | false | `SettingsController` | Panel |
| `Toasts` | 60 | CoreUISafeInsets | true | `ToastController` | ToastStack (**모달 위**에 떠야 상점 안의 '코인이 부족해요'가 보인다) |
| `Loading` | 100 | None | true | `LoadingController`(`Early = true`) | 로딩 화면 |

확인 창은 1주 차에 없다. 필요해지면 DisplayOrder 70 자리에 더한다.

### 6.2 인스턴스 계층

`Plate`(§3.3)로 표시한 것은 Base·Face·Gloss 구조를 따르고, 이름 붙은 자식(아이콘, 글자, 칩)은 모두 `Face` 안에 있다. 이름은 PascalCase이고 아래 이름 그대로 쓴다. 컨트롤러는 `FindFirstChild`/`WaitForChild`로 이 이름들에 붙는다. 아래 트리는 줄여 적었고(`UICorner`·`UIStroke`·`AspectRatio`·`Gradient`·`List`는 생략) **경로의 원본은 `departments/design/build/ui/ui_tree_dump.txt`** 다. 정적 TextLabel의 글자는 비워 두고 속성 `StringKey`를 달았다(컨트롤러가 `Strings.get`으로 채운다). 숫자 같은 동적 글자는 비워 둔다. 예외로 `Loading`의 `Line1`·`Line2`는 브랜드 글자라 채워 두었다. `ModalDim`을 뺀 모든 ScreenGui(6개)에 `Templates`(Folder)가 있고 그 뿌리 GuiObject는 `Visible = false`다(`ModalDim`은 `Templates`도 `Canvas`도 없이 `Dimmer`뿐이다).

**Hud**

```
Hud (ScreenGui, DisplayOrder 10)
├─ Templates                     Folder (비어 있음)
└─ Canvas                        Frame, Size = fromScale(1/s, 1/s) (빌드 때 s = 1), 투명, Active = false
    ├─ Scale                     UIScale
    ├─ StatusBlock               Frame, 투명, AnchorPoint (0.5,0), 232×106
    │   ├─ CoinPill              Plate Navy 232×40 ─ Face ─ CoinIcon · Amount · DeltaPop
    │   ├─ BagBar                Plate Navy 232×34 ─ Face ─ BagIcon · Track(Fill(Gloss) · Label)
    │   └─ SlowChip              Plate Navy 128×20, 평소 숨김 ─ Face ─ Text
    ├─ MockBadge                 Plate Navy 96×20, 평소 숨김 ─ Face ─ Text   (AnchorPoint (0,0), Position (0.5,124, 0,8))
    ├─ ObjectiveCard             Plate Navy 208×(36~136) ─ Face ─ Header(Badge · Chevron(Icon · HitArea)) · StepText ·
    │                            Row3(Progress(Track(Fill) · Count) · NextPreview) · SideLine · Footer(RewardChip · ActionChip(Face · HitArea))
    │                            카드 속성: HeightCollapsed 36 · HeightExpanded 136 · HeightExpandedNoSide 120 · FooterY 100 · FooterYNoSide 84 (§5.8.1)
    ├─ SideMenu                  Frame 56×132, UIListLayout(세로, 아래 정렬, 간격 8)
    │   ├─ SettingsButton        Plate Navy 56×62 (TextButton) ─ Face ─ Icon(Gear) · Label
    │   └─ ShopButton            Plate Gold 56×62 (TextButton) ─ Face ─ Icon(Shop) · Label   +  Badge(바닥 Base의 자식, Red 원 18, 기본 숨김)
    ├─ ActionButton              (§5.3.2) 터치 전용: Base · Face(Icon(Pickaxe · Coin · Shop) · Label) · Ring · AmountTag · HitArea
    ├─ DepthChip                 200×24 ─ Seg_Entrance · Seg_Mid · Seg_Deep (각각 Label)   (P1)
    ├─ TouchHint                 Plate Navy 130×30 ─ Face ─ Text   +  Pin(바닥 Base의 자식)   (터치)
    └─ KeyHint                   Plate Navy 최대 320×28 ─ Face ─ KeyCap(Plate Cream ─ Face ─ Key) · Label   (PC·패드)
```

**HudFx**

```
HudFx (ScreenGui, DisplayOrder 20)
├─ Templates                     Folder ─ FlyingCoin(Coin 20×20) · OreChip(16×16)
└─ Canvas ─ Scale
    ├─ EdgeArrow                 Frame 44×44, 평소 숨김 ─ Pin(IconKit.Pin 44, 뾰족한 쪽이 위) · DistLabel
    ├─ FlyLayer                  Frame 전체 크기, 투명 (날아가는 코인·칩이 여기에 복제된다)
    └─ ScreenFlash               Frame 전체 크기, White, 투명 1 (한 방 컷 0.08초 번쩍, LowFx는 끔)
```

**Toasts**

```
Toasts (ScreenGui, DisplayOrder 60)
├─ Templates                     Folder ─ ToastSmall(240×36) · ToastBanner(240×76) · ToastGoal(240×56)  (모두 Plate)
│                                ToastSmall: Face ─ Icon(자리) · Text,  ToastBanner: Face ─ Icon(Bag) · Title · Sub,
│                                ToastGoal: Face ─ Icon(Check) · Title · RewardChip(Face ─ Icon · Amount)
└─ Canvas ─ Scale
    └─ ToastStack                Frame, AnchorPoint (0.5,0), Position (0.5,0,0,122), 폭 240, 높이 자동,
                                 UIListLayout(세로, 가운데, 간격 6)
        └─ Toast_<id>            Frame(투명, 240 × 템플릿 높이) ─ Group CanvasGroup(Position (−16,−8), Size (1,32,1,16))
```

**ModalDim**

```
ModalDim (ScreenGui, DisplayOrder 39, ScreenInsets = None, Enabled = false)     Templates·Canvas 없음
└─ Dimmer                        TextButton 전체 크기, Ink, 투명 0.45, Text = "", AutoButtonColor = false, Active = true
```

**Shop**

```
Shop (ScreenGui, DisplayOrder 40, Enabled = false)
├─ Templates                     Folder ─ ItemCard(§5.7.3) · TabButton
└─ Canvas ─ Scale
    └─ Panel                     Plate Cream 640×320, AnchorPoint (0.5,0.5), Position (0.5,0,0.5,0)
        ├─ Fit                   UIScale  (min(1, (캔버스폭−16)/640, (캔버스높이−16)/320), ShopController가 계산)
        └─ Face
            ├─ Header ─ Title · CoinMini(Face ─ CoinIcon · Amount) · CloseButton(Face ─ Icon, HitArea)
            ├─ TabRail               Frame + UIListLayout(LayoutOrder 정렬) ─ Tab_Pickaxe(1) · Tab_Bag(2)  (탭이 늘면 TabButton(0)을 복제, LayoutOrder = TABS 순서)
            ├─ CardScroller          ScrollingFrame(가로, 520×244, 패딩 8) ─ UIListLayout · UIPadding ─ ItemCard × n (런타임에 복제)
            ├─ ScrollLeft · ScrollRight    Plate Navy 44×56, 기본 숨김
            └─ HintLine
```

**Settings**

```
Settings (ScreenGui, DisplayOrder 50, Enabled = false)
├─ Templates                     Folder ─ RowToggle · RowSegmented
└─ Canvas ─ Scale
    └─ Panel                     Plate Cream 폭 420 · 높이 캔버스 − 16(최대 415), AnchorPoint (0.5,0.5), Position (0.5,0,0.5,0)
        ├─ Fit                   UIScale (1. 높이가 이미 캔버스 안이라 줄이지 않는다)
        ├─ SizeLimit             UISizeConstraint (MaxSize 420×415, §2.3 규칙 5의 예외)
        └─ Face
            ├─ Header ─ Title · CloseButton
            ├─ Rows                  ScrollingFrame + UIListLayout ─ Row_LowFx · Row_Sfx · Row_Language · Row_Guide ·
            │                                                        Row_UiScale · Row_ButtonScale · Row_Music
            └─ Footer ─ VersionLabel
```

- 토글 행: `Row_*`(TextButton, 행 전체가 히트 48) ─ Face ─ Title · [Desc] · Toggle(Face ─ Knob). 분할 행: `Row_*`(Frame) ─ Face ─ Title · Seg(Track · Opt_0 ~ Opt_n(TextButton ─ Face ─ Label)).

**Loading**

```
Loading (ScreenGui, DisplayOrder 100, ScreenInsets = None)
├─ Templates                     Folder (비어 있음)
└─ Canvas ─ Scale
    └─ Backdrop                  Frame 전체 크기, Navy + UIGradient(Navy→NavyDeep), Active = true
        ├─ Wordmark              Frame 420×140, 회전 −3° ─ Line1("SIMPLE MINER") · Line2("TYCOON") · SubLabel
        ├─ Spinner               IconKit.Coin 48
        ├─ TipLabel
        ├─ SlowLabel             평소 숨김, 10초가 넘으면 loading.slow
        └─ VersionLabel
```

**이름 규칙**: 인스턴스는 PascalCase, 월드 GUI는 `World_` 접두, 컨트롤러는 `~Controller`(StarterGui 밖), 복제용 원본은 각 ScreenGui의 `Templates` 폴더, 캔버스는 `Canvas`, 스케일은 `Scale`(모달 패널 안의 축소용은 `Fit`). 숨김은 `Visible = false`(ScreenGui는 `Enabled`)로 하고 인스턴스를 지우지 않는다. 설정의 분할 칸은 `Opt_<정수 코드>`다.

**고정 자식**: 정사각·원형 요소(`ActionButton`, 아이콘, 토글 손잡이)에는 `UIAspectRatioConstraint`(1)가 `AspectRatio`라는 이름의 자식으로 들어간다. 판(`Plate`)에는 `UICorner`(이름 `Corner`)와 `UIStroke`(이름 `Stroke`)가, 바 `Track`·`Fill`에는 `UICorner`가 자식으로 들어간다. 글자 외곽선이 필요한 TextLabel에는 `UIStroke`(`Contextual`)가 들어간다. 이 자식들은 위 트리에서 생략했고 덤프 파일에는 부모 줄의 속성(`r=`, `str=`, `ar=`)으로 접혀 있다.

### 6.3 월드 GUI

플레이어 화면에만 보이는 것들이다. 클라이언트가 만든 인스턴스는 서버로 복제되지 않는다. Part는 `Workspace.ClientFx` 폴더에 둔다.

| 이름 | 종류 | 부모 | 소유 | 비고 |
|---|---|---|---|---|
| `World_NodeHp` | BillboardGui | PlayerGui 직속 | `NodeUi`(T15) | 1개를 대상에 옮겨 붙인다 |
| `World_FloatText` | BillboardGui 풀(8) | PlayerGui 직속 | `MiningFeedback`(T15) | 데미지·획득 숫자 |
| `World_TargetRing` | Part | `Workspace.ClientFx` | `NodeUi`(T15) | P1 |
| `World_MerchantTag` | BillboardGui | PlayerGui 직속(`Adornee` = 상인) | `HudController`(T16) | |
| `World_SellReceipt` | BillboardGui | PlayerGui 직속(`Adornee` = 상인) | `SellReceipt`(T16) | 판매 결과를 받아 그린다 |
| `World_GuidePin` | BillboardGui | PlayerGui 직속(`Adornee` = 목표) | `GuideController` | |
| `World_GuideBeacon` | Part | `Workspace.ClientFx` | `GuideController` | |

BillboardGui 안에도 `Scale`(UIScale)을 두고 `UIScaler`에 등록해 HUD와 같은 `s`로 키운다. 클라이언트 로컬 파트(`World_TargetRing`, `World_GuideBeacon`)는 모두 `CanCollide`·`CanTouch`·`CanQuery` = false, `Massless` = true다(PR-12). 세부 분담은 계획 4.4 클라이언트 블록과 부록 A-T15·A-T16이 이긴다.

### 6.4 컨트롤러와 서비스

컨트롤러는 ModuleScript이고 `StarterPlayer.StarterPlayerScripts.Client.Controllers` 폴더에 둔다. `Client.Main`이 폴더를 자동 발견해 `Early = true`(1주 차에는 `LoadingController`뿐)를 먼저 시작하고, 나머지는 `DataLoaded`를 기다린 뒤 `Order` 순으로 시작한 다음 `NetClient.startDispatch()`를 부른다(계획 4.4). 틀은 `Controller.Name`, `Order`, `Early?`, `Init()`, `Start()`다.

| 이름 | 위치 | 소유하는 UI | 읽는 상태(7장) | 보내는 것·부르는 것 |
|---|---|---|---|---|
| `Client.Main`, `Core.NetClient`, `Core.UIState`, `Core.Platform`, `Core.Sfx` | `Client` (T04) | (UI 없음) 컨트롤러 시작, 리모트 입출력, 입력 모드·모달·LowFx·로케일·배율·`actionMode`, 효과음 표 | | |
| `UIScaler`, `TouchLayout` | `Shared.UI` (T16) | 모든 `Canvas`의 `Scale`, 터치 배치(점프 버튼 기준) | 뷰포트, `UIState` | |
| `HudController` | `Controllers` (T16) | StatusBlock(`CoinPill`·`BagBar`·`SlowChip`), `MockBadge`, `DepthChip`, `SideMenu`·배지, `HudFx.FlyLayer`, `World_MerchantTag`, 백팩·체력바 끄기 | `Coins`, `BagKg`, `BagCapacity`, `BagFull`, `StrLv`, `PickaxeTier`, `BagTier`, `DataMode` | `ShopController.open`, `ModalManager.open("Settings")`, `setActionChip` |
| `ActionController` | `Controllers` (T16) | `ActionButton`(`HitArea` 입력의 유일한 소유자), `TouchHint`, `KeyHint`, `UIState.actionMode` | `BagFull`, `BagKg`, `BagValue`, `Merchant`·`ShopStall`까지 거리, `UIState` | `Sell`, `MiningInput.setHeld`, `ShopController.open` |
| `MiningInput`, `TargetSelector`, `MiningController`, `MiningFeedback`, `NodeUi`, `DebrisPool` | `Controllers` (T15) | 채굴 입력·조준·연출, `World_NodeHp`·`World_FloatText`·`World_TargetRing`, `HudFx.ScreenFlash`, `ActionButton.Ring` | 노드 속성, `OneHitCount`, 이벤트 `MineHit`·`NodeBroken`·`MineState`·`OreGained` | `MineStart`, `MineStop` |
| `GuideController` | `Controllers` (T16) | `World_GuidePin`, `World_GuideBeacon`, `HudFx.EdgeArrow` | `GuideKind`, `GuideTarget`, `BagFull`, `UIState.guideOn`(설정 `Guide`의 속성 `Setting_Guide`를 `SettingsController`가 읽어 `UIState.guideOn`에 쓴다) | `setOverride` |
| `ToastController`, `SellReceipt`, `LoadingController`, `FxStepper` | `Controllers` (T16) | `ToastStack`, `World_SellReceipt`, `Loading` 전체, 30Hz 공용 루프 | 이벤트 `Notify`·`SellResult`, `DataLoaded` | |
| `ModalManager`, `ShopController`, `ObjectiveController`, `SettingsController` | `Controllers` (T17) | `Dimmer`('모달은 하나' 규칙), `Shop` 전체, `ObjectiveCard`, `Settings` 전체 | `Coins`, `PickaxeTier`, `BagTier`, `MaxZone`, `TutorialStep`·`TutorialProgress`·`TutorialRewardLeft`, `Setting_*`, `Config` | `ShopBuy`, `SettingsSet`, `GuideController.setOverride` |

세부 분담은 계획 4.4 클라이언트 블록과 부록 A-T15~T17이 이긴다. 분석 이벤트 모듈은 1주 차에 없다(§7.7).

### 6.5 구현 메모 (자주 밟는 함정)

1. 입력을 받는 것만 `Active = true`(버튼류). HUD 판과 장식은 전부 `Active = false`여야 이동 스틱·카메라 드래그가 막히지 않는다.
2. 버튼은 `TextButton`/`ImageButton`, `AutoButtonColor = false`, `Text = ""`. 눌림 연출은 `Tap` 토큰으로 직접 만든다.
3. 어트리뷰트 변경 신호는 **값이 같으면 발생하지 않는다**. 시작할 때 초기값을 한 번 직접 읽고 나서 신호를 연결한다.
4. UI는 폴링하지 않는다(어트리뷰트 신호와 리모트로만 갱신). 예외는 `GuideController`의 30Hz 갱신, `FxStepper` 30Hz 공용 루프(계획 4.4, 패키지 연출), 대상 선택 8Hz(`Config.Play.Mining.targetHz`)뿐이다.
5. Tween은 새로 만들기 전에 이전 것을 `Cancel`하고, 컴포넌트가 사라질 때도 정리한다.
6. `StarterGui:SetCoreGuiEnabled`는 시작 직후 실패할 수 있다. `pcall`로 감싸고 몇 번 재시도한다.
7. 곡괭이를 `Tool`로 쓰면 `ManualActivationOnly = true`.
8. `Highlight`는 클라이언트에서 동시에 255개까지만 그려진다(`Enabled = false`여도 한 칸을 쓴다). 월드의 툰 외곽선과 같이 쓰는 한도다.
9. `ViewportFrame`은 만들 때 한 번만 채우고, 카메라·조명은 공용 함수로 맞춘다. 동시에 4개 이하.
10. 같은 값이 여러 곳에서 바뀌는 상태(입력 모드, 모달, LowFx, 로케일, 스케일)는 `UIState` 한 곳에서만 쓰고 다른 곳은 구독한다.
11. 월드 점을 캔버스 dp로 바꿀 때는 §5.5.2의 `(WorldToScreenPoint − Canvas.AbsolutePosition) / s`를 쓴다. `WorldToViewportPoint`는 화면 맨 위(상단바 포함)부터 잰 픽셀이고 `AbsolutePosition`은 위 여백(Studio PC와 기기 시뮬레이터 모두 58. 실폰은 T18M, §10.5-3)을 뺀 GUI 좌표라, 둘을 섞으면 58/s dp 아래로 어긋난다(T18 G-02. 4c에서 `HudController.worldToLayer`와 `GuideController`의 가장자리 화살표를 고쳤다). 반대 방향(화면 점 → 월드 광선)은 `GetMouseLocation`과 `ViewportPointToRay`처럼 둘 다 뷰포트 기준인 짝을 쓴다.
12. 모든 글자 크기·위치는 캔버스 dp다. 코드에 픽셀 숫자를 직접 쓰지 말고 `Theme`·`Config.Play.Ui`의 값을 쓴다.
13. 템플릿(`Templates`)의 뿌리는 `Visible = false`다. 복제한 뒤 컨트롤러가 켠다. 템플릿 안의 GuiObject도 ScreenGui 아래에 있으면 그려지므로 뿌리를 숨겨 두었다.
14. GuiObject의 `Rotation`은 `AnchorPoint`와 상관없이 늘 요소의 가운데를 중심으로 돈다(Roblox 문서). 다른 점을 축으로 돌리려면 축 위치에 부모 Frame을 두고 그 Frame을 돌린다. `Rotation`이 0이 아닌 요소의 자손에서는 `ClipsDescendants`가 무시되니 Shop 아이콘(차양 `Awning`이 `ClipsDescendants`)과 그 조상은 돌리지 않는다. 돌릴 요소(`Pin`, `Chevron`, 영수증)의 AnchorPoint (0.5,0.5)는 회전축이 아니라 위치를 가운데 기준으로 잡으려는 것이다.

---

## 7. 상태·원격 계약 (UI가 읽는 것)

이름은 구현 계획(`docs/plans/phase1-plan.md` 2장, 4장)이 정했고 이 장은 그 이름을 따른다. 규칙은 하나다. **UI는 값을 계산해서 믿지 않고 서버 값을 보여 준다.** 표시용 계산(타수, 감속 %, 가격 표기)만 `Config` 공식으로 한다.

### 7.1 Player 어트리뷰트 (서버만 쓰고 클라이언트가 읽는다)

이름·타입은 계획 4.3이 정했다. 값이 바뀔 때만 서버가 `SetAttribute`한다. `Rebirths`는 CEO 초안(`RebirthStars`)이 이미 쓰는 이름이다.

| 이름 | 타입 | 뜻 | 읽는 UI |
|---|---|---|---|
| `DataLoaded` | boolean | 프로필 로드 완료 | `Loading` |
| `Coins` | number | 보유 코인 | CoinPill, Shop, SideMenu 배지, 목표 |
| `BagKg` | number | 현재 적재 무게(kg) | BagBar, ActionButton |
| `BagCapacity` | number | **실제** 용량(가방 × (1 + 펫 + 패스)) | BagBar, Shop |
| `BagValue` | number | 지금 팔면 받는 코인(서버 계산, 배율 반영) | ActionButton, KeyHint |
| `BagFull` | boolean | 서버가 더 못 담는 상태 | BagBar, 배너, 안내, ActionButton |
| `PickaxeTier` | number | 상점 곡괭이 단계 | Shop, SideMenu 배지 |
| `BagTier` | number | 가방 단계 | Shop, SideMenu 배지 |
| `MaxZone` | number | 해금한 최고 존(1주 차 1) | Shop(잠긴 카드) |
| `StrLv`, `SpdLv` | number | 근력·스피드 레벨(시작 1) | SlowChip 감속 % |
| `OneHitCount` | number | `Stats.OneHits`의 거울(F3 풀 연출 3회 판정) | MiningFeedback |
| `TutorialStep` | number | 현재 목표 번호(1부터, 완료하면 단계 수 + 1) | ObjectiveCard, 힌트, 상점 기본 탭 |
| `TutorialProgress` | number | 현재 단계 진행량 | ObjectiveCard |
| `TutorialRewardLeft` | number | 남은 튜토리얼 지급액 `100 − Tutorial.RewardedCoins` | ObjectiveCard(보상 칩은 `min(단계 보상, 이 값)`) |
| `GuideKind`, `GuideTarget` | string, Vector3 | 안내 종류(`Names.GuideKind`)와 서버가 계산한 좌표 | GuideController |
| `Setting_<Key>` | number | 설정 값(정수 코드, §5.9) | SettingsController, 각 UI |
| `Rebirths` | number | 환생 횟수(이후) | ★ 배지, 이름표 |
| `PortalStage`, `ExploreMask`, `PetsEquipped` | number, number, string | 패키지 Z2·Z5·Z6 승인 시 | 해당 패키지 컨트롤러 |

전역(`ReplicatedStorage`) 속성: `DataMode`(`Live`/`Mock`/`Dev`, Mock이면 `MockBadge`를 켠다), `DataCritical`.

### 7.2 월드 어트리뷰트와 태그

이름은 계획 2장·4.2가 정했다. 서버 전용 볼륨·마커(`ZoneEntrance`, `TutorialNode`, `GuideMid`, `GuideDeep` 같은 `GuideMarker`)는 클라이언트에 복제되지 않는다. 클라이언트는 서버가 계산한 `GuideTarget`과 `Merchant` 모델 위치로만 안내와 깊이를 잰다.

| 대상 | 이름 | 뜻 | 읽는 UI |
|---|---|---|---|
| 노드(Model) | 태그 `OreNode` | 채굴 가능 노드(서버가 `Workspace.Nodes`에 만든다) | 대상 선택 |
| 노드 | `NodeId`(number), `OreId`(string), `Grade`(1~3), `Zone`, `Band` | 식별·종류·등급·구역 | HP 바 이름·색 |
| 노드 | `Hp`, `MaxHp`(number), `Weight`(number, kg), `Broken`(boolean) | 서버가 타격마다 갱신 | HP 바, 못 담는 노드 거르기 |
| 상인 | 태그 `Merchant` (모델 위치 `GetPivot()`) | 판매 상대 | 판매, 안내, 깊이 칩 |
| 임시 가판 | 태그 `ShopStall` | 가판 앞에서 맥락 버튼이 '상점'이 된다(클라이언트만) | ActionController |
| 포탈 2 | 태그 `Portal` | 안내 대상 | 안내 |

레벨 디자인 요청은 처리됐다: 상인과 가장 가까운 노드는 25스터드 이상 떨어져 있다(판매 모드와 채굴 모드가 겹치지 않게).

### 7.3 리모트 메시지

종류와 이름은 계획 4.1이 정했고 클라이언트·서버가 `Shared.Names.Remote`의 같은 이름을 쓴다. 손으로 만든 리모트는 없다.

| 방향 | 이름 | 종류 | 필드 | 뜻 |
|---|---|---|---|---|
| C→S | `MineStart` | RemoteEvent | `nodeId`(정수) | 이 노드를 캐기 시작. 같은 노드를 다시 보내면 킵얼라이브(홀드 중 2초마다) |
| C→S | `MineStop` | RemoteEvent | — | 홀드 종료 |
| C→S | `Sell` | RemoteEvent | — | 판매 요청. 결과는 `SellResult` |
| C→S | `ShopBuy` | RemoteFunction | `kind`(`"Pickaxe"`/`"Bag"`), `tier`(정수) | 구매. 반환 `{ ok, code, tier?, coins? }` |
| C→S | `SettingsSet` | RemoteEvent | `key`(열거형), `value`(정수) | 설정 저장(서버가 허용 키·범위 검증). 결과는 속성 `Setting_<key>` |
| S→C | `MineState` | RemoteEvent | `state`(`"Mining"`/`"Idle"`), `nodeId`, `reason` | 채굴 상태. 사유 `NodeBroken`, `NodeGone`, `OutOfRange`, `BagFull`, `TooHeavy`, `NotEquipped`, `Dead`, `Timeout`, `Error`, `Shutdown` |
| S→C | `MineHit` | UnreliableRemoteEvent | `nodeId`, `damage`, `hpAfter`, `byUserId` | 타격 결과(유실돼도 되는 연출용, 반경 안 플레이어에게) |
| S→C | `NodeBroken` | RemoteEvent | `nodeId`, `oreId`, `grade`, `oneShot`, `byUserId`, `position` | 노드가 깨짐. `oneShot` = 가득 찬 HP를 한 번에 깸 |
| S→C | `OreGained` | RemoteEvent | `oreId`, `count`, `bagKg`, `bagCapacity` | '+1.0kg' 팝업 |
| S→C | `SellResult` | RemoteEvent | `ok`, `code`, `total`, `lines = {{ ore, count, coins }...}` | 판매 결과. 코드 `OK`, `Empty`, `TooFar`, `Busy`, `Unreachable` |
| S→C | `Notify` | RemoteEvent | `kind`, `key`, `params?` | 일반 토스트. 서버는 문자열 키만 보낸다. `kind`는 `info`, `success`, `warn`, `error`, `reward`, `goal`, `banner`, `levelup`, `discover`, `stamp`, `chain`, `cache` |

- 목표 달성은 별도 리모트 없이 `Notify("goal", key, params)`와 속성 `TutorialStep`·`TutorialProgress`로 알린다.
- 응답이 3초(`Config.Play.Ui.buyTimeoutSeconds`) 안에 안 오면 UI는 실패로 풀고(`toast.buy_fail` 등) 서버 값을 다시 읽는다.
- **정직한 클라이언트는 서버가 거절할 요청을 보내지 않는다**(계획 4.1): 대상이 없으면 `MineStart`를 보내지 않고, `MineStop`은 인자 없이, 상점은 현재 + 1 단계만 보낸다.

### 7.4 Config에서 읽는 것

UI 숫자도 코드가 아니라 `Config`에 둔다(개발팀 규칙: 숫자는 모두 Config). 계획 4.6이 정했다.

```lua
-- ReplicatedStorage.Shared.Config (UI가 읽는 부분)
Config.Pickaxes[tier] = { tier, id, name, damage, swingInterval, priceCoins, unlockZone }   -- 기획안 곡괭이 표
Config.Bags[tier]     = { tier, id, name, capacityKg, priceCoins, unlockZone }               -- 기획안 가방 표
Config.Ores[i]        = { id, name, zone, grade, value, hp, weight }                          -- 기획안 광물 표 (Config.ById.Ores[id])
Config.Mining.rangeStuds = 10                                                                 -- 채굴 사거리
Config.DepthBands     = { Entrance, Mid, Deep }                                               -- 구역 id
Config.getMaxZone()                                                                           -- 열려 있는 최고 존(1주 차 1)
Config.getObjectives(), Config.getObjectivesId()                                              -- 기본 9단계(Base9) 또는 Z1 승인 시 14단계(Ladder14)
Config.Play = {                                                                               -- 클라이언트가 읽는 1주 차 구현 상수(계획 4.6 PlayData)
  Mining = { keepaliveInterval = 2, minResend = 0.15, targetHz = 8, hysteresisStuds = 2, assistHalfAngleDeg = 75, hitBroadcastRadius = 120, ... },
  Sell = { rangeStuds = 12 },
  Ui = { touchMinDp = 44, bagWarnAt = 0.6, bagHeavyAt = 0.9, slowChipMinPct = 5, depthMidFrom = 85, depthDeepFrom = 173,
         toastSeconds = 2.2, bannerSeconds = 2.6, toastMax = 3, toastDedupe = 1.5, countMin = 0.35, countMax = 1.0,
         guideNearHide = 14, metersPerStud = 0.28, edgeFps = 30, buyTimeoutSeconds = 3, loadingMinSeconds = 1, loadingSlowSeconds = 10,
         sellLockSeconds = 0.5, shopStallRange = 10, settingsDebounceSeconds = 1, netBufferMax = 64 },
  Settings = { maxKeys = 24, keys = { LowFx, Sfx, Music, Language, Guide, UiScale, ButtonScale } },  -- 키별 { min, max, default } 정수 코드
  Objectives = { ... },                                                                       -- 기본 9단계 (§5.8.3)
  Feel = { predictedImpact = true, hitStopMaxMs = 100, matchWindowMs = 250 },
  Fx = { oneHitFullCount = 3, debrisPool = 24, floatTextPool = 8, maxLiveFx = 40, lowFxParticleScale = 0.3 },
}
```

### 7.5 프로필에 필요한 자리 (ProfileStore 템플릿)

템플릿은 계획 4.5이고 `Reconcile`이 새 키를 채우므로 이후 시스템이 붙어도 마이그레이션이 필요 없다. UI와 관련된 키만 적는다.

| 키 | 내용 | 1주 차에서 하는 일 |
|---|---|---|
| `Settings` | `{ LowFx, Sfx, Music, Language, Guide, UiScale, ButtonScale }` 정수 코드(§5.9) | 설정 저장 |
| `Tutorial` | `{ StepIndex, Completed, Rewarded, RewardedCoins, Ladder }` | 목표 진행, 지급 누계, 활성 표 id 저장 |
| `Stats` | `{ TotalOres, OreCounts, SalesCount, OneHits, BagFulls, Deaths, Swings, NodesBroken }` | 목표 판정과 한 방 연출 횟수(`OneHits`는 속성 `OneHitCount`로 보인다) |
| `Seen` | `{ FlowTip, StatsTip, PetHatched, PortalRitual }` (한 번만 보여 줄 연출 기록) | 1주 차에는 거의 쓰지 않는다. 한 방 횟수는 `Stats.OneHits` 하나로 판정한다 |

### 7.6 UIState (클라이언트 로컬)

`Client.Core.UIState`(T04) 한 모듈이 가진다. 다른 컨트롤러는 읽고 구독만 한다(`get`, `set`, `changed(field)`).

| 필드 | 값 | 바뀌는 때 |
|---|---|---|
| `inputMode` | `"Touch"`, `"MouseKeyboard"`, `"Gamepad"` | 마지막 입력 장치가 바뀔 때 |
| `modal` | `nil` 또는 `"Shop"`, `"Settings"` | `ModalManager` |
| `lowFx` | boolean | 설정 `LowFx` |
| `locale` | `"ko"`, `"en"` | 설정 `Language` 또는 `LocalizationService.RobloxLocaleId`(자동) |
| `userScale` | 0.9 / 1.0 / 1.15 | 설정 `UiScale` |
| `guideOn` | boolean | 설정 `Guide` |
| `actionMode` | `"Mine"`, `"Sell"`, `"Full"`, `"Shop"`, `"Hidden"` (`Names.ActionMode`) | `ActionController`만 쓴다 |

### 7.7 분석 이벤트 (1주 차에는 만들지 않는다)

클라이언트 분석 모듈과 분석 리모트는 1주 차에 없다(계획 4.1: 클라이언트 문자열을 서버 로그에 쓰는 경로를 만들지 않는다). 서버 쪽 `Core.Analytics`는 아무것도 하지 않는 자리(no-op)이고, 15분 테스트의 이탈 지점은 서버 로그 `[SMT][Beat]`·`[SMT][Trip]`과 `TestLog`로 읽는다. 아래 표는 2주 차 이후 `AnalyticsService`를 붙일 때의 후보다.

| 이벤트(후보) | 시점 | 이후 연결 |
|---|---|---|
| `tutorial_step(id, index)` | 목표 단계 시작·완료 | `LogOnboardingFunnelStepEvent` |
| `shop_open`, `shop_buy_*` | 상점 열림·구매 시도·결과 | `LogFunnelStepEvent`, `LogEconomyEvent` |
| `bag_full_shown`, `sell_press`, `sell_ok(total)` | 가방 가득 배너, 판매 | `LogEconomyEvent` |
| `settings_open`, `lowfx_toggle(on)` | 설정 | |
| `ui_hint_shown(kind)` | 입력 힌트 표시 | |

15분 테스트의 이탈 지점은 `TutorialStep`의 마지막 도달 단계로 바로 읽을 수 있다.

---

## 8. Strings 표

### 8.1 규칙

- 구현은 Luau 모듈 `Shared.Strings`(엔진, `Strings.get(key, args, lang?)`)와 자식 모듈 `Core`·`Items`·`Mining`·`Hud`·`Shop`·`Objective`·`Settings`(`{ ko = {…}, en = {…} }`)이고, 이 표가 그 원본이다(T01, T15~T17이 나눠 맡는다). 로케일은 `Strings.resolveLang(localeId, override)`가 정한다: 설정 `Language`가 0(자동)이면 `LocalizationService.RobloxLocaleId`가 `ko`로 시작할 때 한국어, 그 밖에는 영어이고, 1이면 한국어, 2면 영어다. 없는 키는 `⟨키 이름⟩`으로 보인다(`Strings.has`, `Strings.duplicates`는 부팅 점검이 쓴다).
- 키는 `영역.이름` 소문자 스네이크(`shop.need_more`). 치환자는 `{name}`이다. 번역 텍스트에 숫자 서식을 넣지 않는다(`Format`이 만든 문자열을 치환한다).
- 문체: 한국어는 '~요' 체, 느낌표는 하나 이하. 영어는 짧은 명령형·현재형. 라벨 폭은 영어 기준 +30%.
- 서버가 문장을 만드는 곳은 킥 메시지 `kick.generic` 하나뿐이다(일반 문구, 사유 비공개). 서버는 `player.LocaleId`로 같은 표를 읽는다. 그 밖의 서버 메시지는 키만 보낸다.
- 한국어 조사(은/는, 을/를)가 바뀌는 자리에는 치환자를 넣지 않는다(목표 문구는 단계마다 `obj.<id>` 키를 따로 두어 조사를 피한다. 예: '상점에서 천 가방 사기').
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
| `hud.mock` | 저장 안 됨 | Not saved |
| `hud.depth.entrance` | 입구 | Entrance |
| `hud.depth.mid` | 중층 | Middle |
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
| `mine.too_heavy` | 자리가 부족해요 | No room |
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
| `guide.portal` | 포탈 | Portal |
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
| `obj.buy_bag2` | 상점에서 천 가방 사기 | Buy the Cloth Bag at the shop |
| `obj.buy_pick2` | 상점에서 돌 곡괭이 사기 | Buy the Stone Pickaxe at the shop |
| `obj.buy_bag3` | 상점에서 가죽 가방 사기 | Buy the Leather Bag at the shop |
| `obj.one_hit` | 돌을 한 방에 깨 봐요! | Smash a rock in one hit! |
| `obj.deep_copper` | 심층에서 구리 캐기 | Mine copper in the deep area |
| `obj.save_portal` | 코인 {goal} 모으기 | Save up {goal} coins |
| `obj.save_portal.sub` | 포탈 2 '사막 협곡'은 곧 열려요 | Portal 2 'Desert Canyon' opens soon |
| `obj.progress` | {cur}/{goal} | {cur}/{goal} |
| `obj.done_all` | 첫 목표를 모두 끝냈어요! | All starter goals complete! |
| `obj.open_shop` | 상점 열기 | Open shop |

- 문구 키는 단계 id마다 `obj.<id>`다(기본 9단계: `first_ore`, `fill_bag`, `first_sell`, `buy_bag2`, `buy_pick2`, `one_hit`, `buy_bag3`, `deep_copper`, `save_portal`). Z1 승인 시 14단계의 문구 키와, 쇠사슬(Z2)이 없을 때의 대체 문구 `obj.<id>.coins`('코인 {goal} 모으기')는 패키지 모듈 `Strings.Pkg_ObjectiveLadder`가 갖는다. 보조 줄(Z5 승인 시)의 틀 `obj.side.cache`와 `obj.side.cache.done`은 화면 이름 '숨은 보물'(Q26)로 쓴다.

### 8.7 설정·로딩·서버 메시지

**Core 키**(`Strings/Core.luau`: 로딩·킥·목표 건너뛰기)

| 키 | 한국어 | English |
|---|---|---|
| `loading.title` | 광산을 여는 중… | Opening the mine… |
| `loading.brand` | 심플 마이너 타이쿤 | Simple Miner Tycoon |
| `loading.slow` | 이전 접속을 정리하는 중이에요. 잠시만 기다려 주세요 | Cleaning up your previous session. Please wait a moment |
| `loading.tip.1` | 버튼을 꾹 누르면 곡괭이가 자동으로 휘둘러져요 | Hold to swing your pickaxe automatically |
| `loading.tip.2` | 가방이 가득 차면 상인에게 가서 팔아요 | When your bag is full, sell to the merchant |
| `loading.tip.3` | 곡괭이를 올리면 돌이 한 방에 깨져요 | Upgrade your pickaxe to smash rocks in one hit |
| `loading.tip.4` | 깊이 들어갈수록 비싼 광석이 나와요 | Dig deeper for more valuable ore |
| `kick.generic` | 접속이 종료됐어요. 잠시 뒤 다시 접속해 주세요. | You were disconnected. Please rejoin in a moment. |
| `goal.skip` | 목표를 건너뛰었어요 | Goal skipped |

**설정 키**(`Strings/Settings.luau`: `settings.*` 16개)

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
| `settings.button_size` | 채굴 버튼 크기 | Mine button size |
| `settings.language` | 언어 | Language |
| `settings.language.auto` | 자동 | Auto |
| `settings.language.ko` | 한국어 | 한국어 |
| `settings.language.en` | English | English |
| `settings.guide` | 길 안내 표시 | Show guide arrows |
| `settings.version` | 빌드 {ver} · 서버 {id} | Build {ver} · Server {id} |

- `settings.opt.small`·`settings.opt.normal`·`settings.opt.large`는 UI 크기 행과 채굴 버튼 크기 행이 같이 쓴다(채굴 버튼 크기의 보통·크게도 `settings.opt.*` 재사용).
- 위 표들의 Core 키 `loading.title`·`loading.slow`·`loading.tip.1`~`4`·`kick.generic`·`goal.skip`은 T01 `Strings.Core`에 들어 있는 실제 문구를 그대로 옮긴 것이다(원본은 `Strings.Core`, 웨이브 1 마무리 W1-63. `loading.slow`의 한국어는 계획 4.10 문구). 킥은 사유를 밝히지 않는 `kick.generic` 하나뿐이다. 서버는 `Notify('info', 'goal.skip')`로 키만 보내고 토스트가 이 문구를 읽는다.

### 8.8 콘텐츠 이름 (한국어는 기획안, 영어는 제안)

**존**

| # | 한국어 | English |
|---|---|---|
| 1 | 초원 채석장 | Meadow Quarry |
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

> 계획 우선: 아래 훅의 파일·모듈 이름은 구현 계획(6장 패키지, 13장 후속 정리)이 정하는 대로 따른다.

원칙: **기능이 늘면 데이터와 모달이 늘고, 1주 차 코드는 고치지 않는다.** 아래 자리는 지금 구조에 이미 있다.

| 이후 기능 | UI가 들어갈 자리 | 추가할 것 | 1주 차 코드 수정 |
|---|---|---|---|
| 근력·스피드·훈련 기구, 집 | `BagBar` 감속 칩이 이미 `StrLv`를 읽는다. 훈련 화면은 새 ScreenGui `Training`(DisplayOrder 12): '다음 레벨까지 남은 시간', 서버 내 근력 순위(기획안). `SideMenu`에 집 버튼 한 줄 | 새 ScreenGui, 버튼 행 | 없음 |
| 펫·캠프·수레 | Shop 탭 `pet`, `SideMenu` 펫 버튼, `ActionButton` 맥락 모드 '정산'(수레). 가방 용량은 이미 **실제 용량**을 읽으므로 펫 보너스가 그대로 반영된다 | 모달 `Pets`(`ModalManager` 사용), 프로필 `Pets` | 없음 |
| 포탈 2~8 | `ActionButton` 모드 '이동', 모달 `PortalPanel`(존 카드: 비용·필요 총 Lv·잠금), 안내 종류 `portal`(Sky), Strings `portal.*`. 목표 9단계가 포탈 해금으로 이어진다 | 모달, 데이터 | 없음 |
| 환생(★) | `CoinPill` 왼쪽에 `StarBadge`(★N). 색 구간은 CEO 초안과 같다(1~4 브론즈, 5~9 골드, 10+ 보라). 모달 `Rebirth`(토큰 트리) | 배지, 모달 | 없음 |
| 랜덤 상자·패스·로벅스 상품 | Shop 탭 `pass`·`boost`·`randombox`. 카드 컴포넌트를 재사용하고 '확률 보기', 천장 카운터 상시 표시, PolicyService 분기('확정 구매' 탭)를 얹는다. 로벅스 가격 버튼은 `Theme`에 `RobuxPrice` 토큰 추가(공식 아이콘 가이드 확인 후) | 탭 데이터, 확률 모달 | 없음 |
| 일일·주간 퀘스트, 출석, 플레이타임 보상 | 튜토리얼이 끝난 뒤 `ObjectiveCard`의 데이터 소스를 일일 퀘스트 요약으로 바꾼다. 2주 차에는 기구·알 단계가 같은 목표 표(`Config.getObjectives()`)에 더해진다(데이터만 바뀐다). 모달 `Quests` | 소스 어댑터 | 소스 교체만 |
| 도감, 리더보드 | Roblox 플레이어 목록(leaderstats, '환생' 칸), 모달 `Codex` | | 없음 |
| 분석 | 1주 차에는 만들지 않는다(§7.7). 서버 `Core.Analytics`는 아무것도 하지 않는 자리다 | `AnalyticsService` 연결, 클라이언트 이벤트 모듈 | 없음 |
| 콘솔(텐푸트) | `GuiService:IsTenFootInterface()`이면 `UIScaler`에 ×1.2, 선택 이동 흐름 점검 | | `UIScaler` |
| 새 언어 | `Strings`에 열 추가 | | 없음 |
| 존별 테마색 | `Theme`에 존 포인트색 슬롯(`ZoneAccent`)을 두면 UI 포인트색을 존마다 바꿀 수 있다 | | `Theme` |
| 사이드 메뉴 버튼 4개 이상 | 점프 위 세로 열은 최대 3개. 넘으면 '더보기' 버튼으로 묶는다 | | `HudController` 규칙 |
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

> 계획 우선: 15분 테스트의 판정과 측정은 계획 9장·9.4가 정한다. 이 표는 UI 대응만 적는다.

게이트는 '5명이 15분을 하고 아무도 이탈하지 않는다'이다. 이탈이 날 만한 지점마다 UI 대응과 확인 방법을 정했다.

| 시점 | 이탈 위험 | UI 대응 | 확인 |
|---|---|---|---|
| 0:00 | '뭘 하라는 거지?' | 목표 1 + 첫 돌 핀·화살표 + 입력 힌트 (Z6 승인 시 시작 펫) | 첫 스윙까지 20초 이내 |
| 0:10 | 모바일에서 채굴을 시작하지 못한다 | 큰 버튼, 첫 힌트, 히트 영역 128 | 5명 모두 도움 없이 첫 스윙 |
| 0:40 | 가방이 가득 차 멈춘 뒤 헤맨다 | 배너, 버튼 빨강, 비콘·핀·화살표 | 가득 후 상인 도착까지 40초 이내 |
| 1:00 | 판매 뒤 '그래서 뭐?' | 영수증, 코인 비행, 상점 배지, 다음 목표 | 판매 후 10초 안에 상점을 연다 |
| 1:30 | 상점에서 뭘 살지 모른다 | '다음!' 카드, 변화량, '한 방' 칩 | 구매까지 탭 3번 이내 |
| 2:00 | 샀는데 달라진 게 없다 | 한 방 연출, 목표 6 | 구매 직후 첫 한 방 |
| 8:00 | 심층까지 가다 길을 잃는다 | 깊이 칩, 비콘, 상인 방향 힌트 | 심층 목표 완료율 |
| 8~15분 | 할 게 없다(콘텐츠 소진) | 목표 9 '400코인 모으기' + '곧 열려요' (Z1·Z2·Z3·Z5 승인 시 사다리 14단계, 쇠사슬, Lv업, 숨은 보물이 이 구간을 채운다) | 이 구간 이탈 0 |
| 상시 | 버튼이 가려지거나 겹친다 | 점프 버튼 기준 배치, 채팅창 아래 | 기기 매트릭스 통과 |
| 상시 | 느려서 끊긴다 | LowFx, 성능 예산 | 최저 사양 폰 30fps 이상 |

### 10.3 수용 기준

| ID | 항목 | 끝났다고 보는 조건 |
|---|---|---|
| AC-01 | 캔버스·치수 | 6개 캔버스에서 상시 요소가 겹치지 않고, 터치 타깃 44dp 이상, 글자 12dp 이상 |
| AC-02 | 코인 | 증가는 카운트업, 감소는 즉시, 10,000 이상은 K/M/B/T 표기 |
| AC-03 | 가방 바 | 4단계 색이 임계값(60%, 90%)에서 바뀌고, 가득에서 배너·버튼 빨강·상인 안내가 동시에 켜진다. 감속 칩이 `StrLv = 1`에서 가득 49%를 표시 |
| AC-04 | 채굴 입력 | 마우스·터치·R2 모두 홀드로 시작·종료. 손가락이 히트 영역을 벗어나도 유지. 모달·메뉴·포커스 상실 때 즉시 `MineStop` |
| AC-05 | 대상 선택 | 사거리 안 자동 대상, 깨지면 홀드를 놓지 않고 다음 대상으로 이어짐 |
| AC-06 | HP 바 | 타격마다 감소 + Trail, 깨질 때 페이드, 대상 해제 때 규칙대로 숨김 |
| AC-07 | 안내 | 상인·첫 돌·심층 안내가 화면 안·밖·카메라 뒤에서 올바른 방향을 가리키고, 14스터드 안에서 비콘·화살표가 숨는다. 가방에 광석이 있으면 상인 핀은 14 안에서도 남아 상인 앞까지 끊기지 않는다(W4-54) |
| AC-08 | 판매 | 사거리 안에서 판매 모드로 전환, 영수증 약 2초, 실패 사유별 토스트, 연타해도 중복 판매 없음 |
| AC-09 | 상점 | 카드 6상태가 조건대로 나오고, '다음' 카드로 자동 스크롤, 구매 성공·실패 흐름, 열려 있는 동안 채굴 입력 무시 |
| AC-10 | 트래커 | 활성 표(기본 9단계, Z1 승인 시 14단계)가 순서대로 진행·저장되고 재접속 때 이어진다. 안내와 연동 |
| AC-11 | 설정 | 이펙트 줄이기가 §5.9 표대로 연출을 줄이고, 언어가 즉시 바뀌며, 재접속 뒤에도 유지 |
| AC-12 | 로딩 | `DataLoaded` 전에는 입력을 막고, 실패하면 메시지가 뜬다 |
| AC-13 | 한글 | 모든 한글 문자열이 깨지지 않고 외곽선 포함 가독(실기 확인) |
| AC-14 | 접근성 | 색만으로 상태를 구분하는 곳이 없다(문구·아이콘 동반), 대비 기준(§3.1) 충족 |
| AC-15 | 성능 | 아래 예산 이내 |

### 10.4 성능 예산

- 상시 GuiObject 300개 이하(Hud + HudFx + Toasts), `UIStroke` 60개 이하, 동시에 보이는 `ViewportFrame` 4개 이하. T06 빌드 실측(템플릿 제외): GuiObject 144, UIStroke 44, 상시 ViewportFrame 0.
- 상시 반복 Tween 3개 이하, 프레임 단위 갱신은 `GuideController`(30Hz)와 `FxStepper`(30Hz 공용 루프, 계획 4.4, 패키지 연출) 둘뿐이다.
- 풀 크기: 떠오르는 숫자 8, 날아가는 코인 16, 토스트 4.
- 목표: 최저 사양 폰 30fps 이상, PC 60fps. QA에 저사양 폰 1대를 포함한다.

### 10.5 실기로 확인할 가정

이 문서가 값을 가정해서 쓴 곳이다. 확인되면 해당 절을 고친다.

1. Roblox 기본 점프 버튼의 크기·위치(작은 화면 70px / 오른쪽 95·아래 90, 큰 화면 120px / 170·210)와 `FindFirstChild("JumpButton", true)`로 찾을 수 있는지(§2.4)
2. 채팅창 기본 크기(왼쪽 위 30%×25% 가정)와 모바일에서의 표시 방식(§2.2)
3. 상단바·노치·홈 표시줄 인셋과 캔버스 dp 크기(§2.1). 상단바(위 여백) 58은 Studio PC와 기기 시뮬레이터에서 확인했다(T18). 노치 좌우·홈 표시줄 아래 여백과 실폰 캔버스(추정 750×311)는 T18M에서 `CurrentCamera.ViewportSize`, `Hud` ScreenGui의 `AbsolutePosition`·`AbsoluteSize`, `GuiService:GetGuiInset()`으로 읽는다(W4-49)
4. 한글 폴백 폰트의 굵기와 모양, 외곽선과 함께 읽히는지(§3.4)
5. (확인됨, T18 G) `WorldToViewportPoint` 좌표와 `AbsolutePosition`의 기준은 위 여백(58)만큼 다르다. 그래서 §5.5.2·§6.5-11은 `WorldToScreenPoint`를 쓴다(4c, G-02). 남은 확인: 노치가 있는 실폰에서 좌우 여백까지 `WorldToScreenPoint`와 `AbsolutePosition`의 기준이 같은지(T18M)
6. 안드로이드가 보고하는 뷰포트 크기 방식(§2.1)과 `UIScale`이 UIStroke·UICorner를 키우는지
7. ★ 같은 글리프가 기기에서 보이는지
8. `ViewportFrame` 4개와 `UIStroke` 60개의 저사양 폰 부하
9. 동적 이동 스틱이 터치를 받는 영역(왼쪽 40% × 아래 2/3 가정)과 그 위에 놓인 `Active = false` UI가 입력을 막지 않는지, 그리고 그 영역과 겹치는 `ObjectiveCard`의 `Chevron`·`ActionChip` 히트 영역(`Active = true`, §4.3)이 스틱 시작 터치를 가로채도 괜찮은지(§2.2)
10. 상점 `Next` 카드의 `Halo`와 `NextRibbon`(펄스 최대 크기 포함)이 `CardScroller` 경계에서 잘리지 않는지, 카드가 스크롤러 맨 왼쪽·맨 오른쪽에 붙은 때도 같은지, 이웃 카드의 `Halo`가 맞닿아 보이는 모양이 괜찮은지(§5.7.4, T17 구현 뒤 스크린샷)

---

## 11. 구현 순서

**수직 슬라이스 우선**: 먼저 '캐고 팔고 코인이 오른다'가 폰에서 돌게 하고, 그 위에 상점과 목표를 얹는다.

| 단계 | 내용 | 담당(제안) | 끝났다는 기준 |
|---|---|---|---|
| 0 | 기반 모듈: `Theme`, `IconKit`(T06, 완료), `Format`·`UIState`·`Sfx`(T04), `Strings`(T01, 문구는 T15~T17), `UIScaler`·`TouchLayout`(T16) | 디자인(`Theme`, `IconKit`), 개발(나머지) | 빈 `Canvas`가 6개 캔버스에서 올바른 dp로 보인다 |
| 1 | UI 빌드 스크립트: §6.2 트리를 만드는 **다시 돌려도 같은 결과**인 Luau(`departments/design/build/ui/`, T06 완료, 트리 덤프 `ui_tree_dump.txt`) | 디자인 | 두 번 돌려도 같은 트리, 이름이 스펙과 일치 |
| 2 | 루프 슬라이스: `CoinPill` + `BagBar` + `ActionButton`·입력 + HP 바 + 판매 모드 + `Loading` | 개발 | 캐고 팔고 코인이 오르는 루프가 폰·PC에서 돈다 |
| 3 | 가방 가득 배너 + 안내(비콘·핀·화살표) | 개발 | 가득 → 상인 도착 → 판매 |
| 4 | 상점(곡괭이·가방, 6상태, 구매 흐름) + `SideMenu` 배지 | 개발 | 구매하면 용량·데미지가 바로 바뀐다 |
| 5 | 목표 트래커 + 입력 힌트 + 목표 달성 배너 | 개발 | 9단계 진행·저장 |
| 6 | 설정(LowFx 등) + 토스트 큐 + 깊이 칩 | 개발 | LowFx 표 충족 |
| 7 | QA 패스(§10) → PM 검수 | PM, 디자인 | AC-01~15 통과 |

- 각 단계가 끝나면 스크린샷을 §4 배치도와 대조한다.
- Studio는 하나다. **StarterGui에는 스크립트가 없고** 디자인팀이 인스턴스 트리만 고친다. 컨트롤러는 `Client.Controllers`에 있고(개발팀) 미러는 `departments/dev/src/StarterPlayer/StarterPlayerScripts/Client/Controllers/…`다. 빌드 스크립트를 다시 돌리면 해당 ScreenGui를 통째로 새로 만들어 바꾼다(스크립트가 없으니 지울 것도 없다).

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
| 8 | 깊이 칩 경계(85/173스터드, 레벨 디자인 문 위치), 상인-노드 최소 거리 25스터드, 월드 태그 목록(§7.2)(레벨 디자인) | 85/173 확정, 태그는 계획 4.2 |
| 9 | 3D 아이콘 모델(곡괭이 2종 게임용, 가방 3종, 코인)을 누가 언제 만드나(PM) | 디자인팀이 만든다고 가정. 없으면 폴백 아이콘 |
| 10 | 화면 방향을 가로로 고정해도 되나(CEO) | 가로 고정(`LandscapeSensor`) |
| 11 | 눌러볼 수 있는 HTML 시안이 필요한가(CEO) | ASCII 배치도로 진행. 요청하면 만든다 |
| 12 | 설정을 서버 프로필에 저장하는 것까지 1주 차에 하나(개발) | 저장까지 한다(프로필 `Settings` 자리 + `SettingsSet`) |

결정(2026-11-10): 질문 2 보상 배분은 §5.8.3 표(10/5/10/10/15/10/20/20/0, 합 100)로 확정, 3 '400코인 모으기'는 확정(Z1 승인 시 14단계), 4 상점은 어디서나(Q17 승인, 가판 앞 맥락 버튼 포함), 5 큰 버튼은 Q16 승인(히트 128dp), 10 가로 고정은 `LandscapeSensor`로 확정, 12 설정 저장은 `SettingsSet`으로 확정.

---

## 13. 변경 기록과 근거

| 날짜 | 버전 | 내용 |
|---|---|---|
| 2026-11-09 | v0.1 | 초안 작성(디자인팀 UI/UX). 1주 차 HUD·상점·목표·설정 규격, Strings 표, 확장 훅 |
| 2026-11-10 | v0.2 | 웨이브 1 T06: 구현 계획 기준으로 갱신. StarterGui 스크립트 0·컨트롤러는 `Client.Controllers`, 이름 정리(`ShopBuy`, `OreNode`, `Notify`(goal) + 속성, `StrLv`·`SpdLv`, `MaxZone`, `Names.Code`, `Names.GuideKind`), 킵얼라이브 2초/5초, 깊이 칩 85/173, 설정 7행(정수 코드, `ButtonScale`, 칸 `Opt_<값>`), 목표 기본 9단계·Z1 승인 시 14단계, `ObjectiveCard.SideLine`(펼침 136)·`MockBadge`·`Loading.SlowLabel` 추가, `Theme`(`Shape`·`Motion`·`BagTierColor`)와 `IconKit` 13종 계약(§3.10), §4.3 겹침 재계산, 분석 스텁 삭제, 가챠 → 랜덤 상자, 존 1 영어 이름 `Meadow Quarry` |
| 2026-11-10 | v0.2 | 웨이브 1 T06 수정 1회차(PM 검수): 점검표 잔존 3곳(상인 사거리 이름, 프레임 단위 갱신·대상 선택 빈도, 감속 칩의 근력 표기)을 계획 기준으로 고침, `ObjectiveCard`의 SideLine 없는 배치(Footer Y 100 → 84, 카드 속성 `FooterY`·`FooterYNoSide`), 상점 탭 `LayoutOrder`(`Tab_Pickaxe` 1, `Tab_Bag` 2, 템플릿 0), 이동 스틱 구역과 `Chevron`·`ActionChip` 히트 영역이 겹치는 예외, `ModalDim`에는 `Templates`가 없다는 문장 |
| 2026-11-10 | v0.2 | 웨이브 1 T06 마무리(PM 결정 W1-60~64): §5.5.2 안내 종류 표의 `node`·`point` 대상과 비콘 '언제' 칸을 계획에 맞춤, 회전 설명을 Roblox 동작(늘 가운데 기준, `Rotation`이 0이 아니면 `ClipsDescendants` 무시)으로 바로잡음(§3.10, §6.5-14), §8.7을 T01 `Strings.Core`의 실제 문구로 맞춤(`kick.generic`, `goal.skip`, `loading.slow` 영어), 상점 카드 강조 잘림 해소(스크롤러 520×244·패딩 8, `NextRibbon` AnchorPoint (0.5,0.5)·위치 (32,10), Next 카드 스케일 1.04 삭제·`Pulse`는 리본에만, 잘림 없음 계산 표 §5.7.4, 실기 확인 §10.5-10) |
| 2026-11-21 | v0.2.1 | 웨이브 4a DOC: 문서를 지금 코드에 맞춤(코드는 그대로). §5.4 `World_NodeHp`·`World_FloatText` 구조(Scale + Root, Pop, HeavyChip, 닻 파트 Adornee), §5.5.2 핀 120×72, §5.6.3 영수증 판 240×200과 Card·Root·Pop, §5.10.1·§6.2 토스트 칸 구조(`Toast_<id>` + `Group`). 낡은 문장 정리: §2.3 UIScaler.bind, §3.7 효과음 등록처, §5.6.1 빈 가방 판매, §5.8.3 Row3 진행 표시, §5.9 설정 꼬리·§5.10.3 로딩 닫힘 조건과 빌드 글자, §6.4 컨트롤러 행, §8.7 표 분리 |
| 2026-12-05 | v0.2.2 | 웨이브 4c(PM 결정 W4-58·W4-54·W4-52·W4-49·W4-59, T18 H-02·H-03·G-02·H-06). §5.7.3: 잠긴 카드의 자물쇠를 제목 아래로 내림(`Lock` 위치 (0.5,0,0.4,0) → (0.5,0,0,148), `Face` y 132~164)과 '자물쇠 자리' 문단(`StatB`·`StatC` 가운데 가림을 받아들임, `Reason`은 비움). §3.4·§5.5.1: 배너 제목을 Bold 20(Title) + 외곽선 2.5·두 줄까지·높이 40 고정(자동 높이 없음, 위치 y 2, W4-134)·말줄임 없음으로(Hero는 예비), 부제 있는 배너 제목은 한 줄 문구. §4.4·§5.5.2·§5.8.5·AC-07: 대상이 상인이고 가방에 광석이 있으면 14스터드 안에서도 핀이 남는다(12~14 빈 구간을 없앰. 비콘·화살표는 14 안에서 숨김, 12 안에서 '여기서 팔아요'). §2.1·§4.1·§4.2·§4.3·§5.7.4·§5.9·§10.5-3: 위 여백 58(T18 실측)로 캔버스 기대를 다시 잡았다(기기 시뮬레이터 843×332 실측, 실폰 추정 750×311, PC 1280×662~681). §5.5.2 의사코드·§6.5-11·§10.5-5: 월드 → 캔버스 변환은 `WorldToScreenPoint`. §5.9: PC 설정은 5줄 |

**근거**

- 기획안 v0.1(코어 루프, 첫 15분 흐름, 곡괭이·가방 표, 무게 공식, 기술 구조, 접근성), `docs/GAME_DESIGN.md`(아트 결정), 시뮬레이터(`sim/balance.py`)의 존 1 수치
- Studio `ServerStorage.ArtReference`(읽기 전용 확인): 잔디 `#5FCD55`, 크리스탈 `#28D7FF`, 월드 툰 외곽선(검정 `Highlight`), 월드 라벨 폰트(GothamSSm Bold/Regular)
- Roblox Creator Hub: [On-screen containers (ScreenInsets 기본값 CoreUISafeInsets)](https://create.roblox.com/docs/en-us/ui/on-screen-containers), [Cross-platform design (기본 모바일 조작 구역, 점프 버튼 기준 배치, 맥락 버튼)](https://create.roblox.com/docs/building-and-visuals/ui/cross-platform-design), [Size modifiers (UIScale이 UIStroke·UICorner까지 키운다, 최소 글자 크기)](https://create.roblox.com/docs/en-us/ui/size-modifiers), [Highlight (동시 255개 한도)](https://create.roblox.com/docs/en-us/reference/engine/classes/Highlight), [Enum.Font](https://create.roblox.com/docs/reference/engine/enums/Font), [Enum.ScreenInsets](https://create.roblox.com/docs/reference/engine/enums/ScreenInsets)
- Roblox DevForum: [Humanoid names do not render with correct CJK glyphs](https://devforum.roblox.com/t/humanoid-names-do-not-render-with-correct-cjk-glyphs/674438) (CJK 폴백이 로케일을 따른다는 사례)
- §4.3의 겹침 검증은 §4.1의 앵커 공식을 6개 캔버스에 대입해 계산한 값이다.

