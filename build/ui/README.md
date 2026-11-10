# build/ui — StarterGui 빌드 스크립트 (T06)

`StarterGui`의 ScreenGui 7개(Hud, HudFx, ModalDim, Shop, Settings, Toasts, Loading)를 만드는 Luau와 트리 덤프. 스펙은 `docs/ui-ux-spec.md`(§3, §5, §6), 계약은 구현 계획 `docs/plans/phase1-plan.md` 2장·4장·부록 A-T06이다. `Theme`와 `IconKit`은 `departments/dev/src/ReplicatedStorage/Shared/UI/`가 원본이다(Studio `ReplicatedStorage.Shared.UI`).

## 파일

| 파일 | 하는 일 |
|---|---|
| `lib/00_ui_common.luau` | 공용 함수: `Plate`(바닥 + 면 + 광택), `T`(글자), `B`(투명 버튼), `Icon`(IconKit 아이콘), `gui`·`publish`(ScreenGui 만들기·바꿔치기) 등 |
| `05_gui_settings.luau` | `StarterGui.ScreenOrientation = LandscapeSensor`, `ShowDevelopmentGui = false`(pcall로 쓰고 다시 읽어 결과를 돌려준다) |
| `10_hud.luau` `20_hudfx.luau` `35_modaldim.luau` `40_shop.luau` `50_settings.luau` `30_toasts.luau` `60_loading.luau` | ScreenGui 하나씩 |
| `90_dump.luau` | 트리 덤프. 아래 형식 |
| `99_validate.luau` | 자체 점검: 7개와 속성, 스크립트 0, 이름 누락 0, 설정 7행, 예산, 터치 44dp·글자 12dp, 외부 에셋 0, 목표 카드 3상태 높이와 Footer 위치, 상점 탭 순서, 상점 카드 강조(외곽선·Halo·NextRibbon) 잘림 경계 계산(스크롤러 여백 8 안), 6개 캔버스 겹침, Theme·IconKit RT-57 |
| `ui_tree_dump.txt` | 90_dump의 결과. T15~T17이 이 이름과 경로에 맞춘다 |

## 실행 방법 (Studio Edit)

모든 `.luau`는 ModuleScript 소스다. `ServerStorage.__Stage_T06` 아래에 파일 이름의 숫자·밑줄을 뗀 이름(`UiCommon`, `GuiSettings`, `Hud`, `HudFx`, `ModalDim`, `Shop`, `Settings`, `Toasts`, `Loading`, `Dump`, `Validate`)으로 넣는다. `execute_luau`에 `m.Source = [==[ 파일 내용 ]==]`로 넣고 `#Source`·줄바꿈 수·crc32가 로컬 파일과 같은지 본다(12KB를 넘으면 줄 경계에서 둘로 나눠 `..=`로 잇는다). 다 돌린 뒤에는 `__Stage_T06`를 지운다.

```lua
local RS = game:GetService("ReplicatedStorage")
local ST = game:GetService("ServerStorage").__Stage_T06
local L = require(ST.UiCommon:Clone())(RS.Shared.UI)          -- Source를 고쳤다면 항상 Clone()으로 다시 require
require(ST.GuiSettings:Clone())(L)
for _, n in { "Hud", "HudFx", "ModalDim", "Shop", "Settings", "Toasts", "Loading" } do
  require(ST[n]:Clone())(L)                                   -- 해당 ScreenGui를 통째로 새로 만들어 바꾼다(재실행 안전)
end
local dump = require(ST.Dump:Clone())(L)                      -- dump(L) = ui_tree_dump.txt 내용, dump(L, nil, true) = 아이콘 안쪽까지
local rows, keys = require(ST.Validate:Clone())(L)
```

## 규칙

- 같은 입력이면 같은 트리다. 두 번 돌려 `dump(L, nil, true)`(아이콘 안쪽까지)와 `dump(L)`이 글자 하나까지 같아야 한다.
- 새 ScreenGui는 끝에서 한 번에 `StarterGui`에 붙인다(`L.publish`). 도중에 오류가 나면 옛 ScreenGui는 그대로 남는다.
- 판(Plate)의 내용은 `Face` 안에 넣는다. 정적 글자는 비워 두고 속성 `StringKey`를 단다(브랜드 글자 `Line1`·`Line2`만 채움). 템플릿 뿌리는 `Visible = false`.
- 스크립트·외부 에셋(이미지, 소리, 메시) 0. 글꼴은 Roblox 내장 패밀리뿐이다. 색·크기·모서리는 `Theme` 값만 쓴다.
- Canvas 배율은 s = 1이다(`Canvas.Size = fromScale(1/s, 1/s)`). 실제 s는 `UIScaler`(T16)가 런타임에 정한다.
- 저장하고 다시 연 Studio에서는 `GetChildren()` 안의 UI 보조 객체 자리가 바뀔 수 있다(`UIScale`·`UIListLayout`·`UIPadding`이 다른 자식 사이를 옮기고, 접힌 `r=`·`str=`·`ar=`의 나열 순서가 바뀐다). 같은 트리인데도 덤프의 길이·줄 수는 같고 crc32만 다르다(2026-11-10 복구 실측: GuiObject 형제 순서, 곧 그리기 순서는 306줄 모두 같았다). 글자 하나까지의 비교는 위 방법으로 **다시 빌드한 직후**에 하고, 다시 연 Studio에서 빌드 없이 비교할 때는 경로 기준 순서 무시 지문(각 줄을 '조상 경로 | 클래스 | 정렬한 속성'으로 바꿔 줄 전체를 정렬한 crc32)으로 같은 트리인지 본다.

## 덤프 형식

한 줄에 `<2칸 들여쓰기><이름> | <클래스> | <속성>`. `UICorner`·`UIStroke`·`UIAspectRatioConstraint`·`UIGradient`는 부모 줄의 속성(`r=`, `str=`, `ar=`, `grad=`)으로 접고, `IconKit` 아이콘은 한 줄(`icon=이름`)이다. 속성: `S` 크기(dp), `P` 위치(0이면 생략), `A` 앵커(0,0이면 생략), `bg` 바탕색 이름(/투명도), `tx` 글꼴/크기/색, `key` StringKey, `hide` 숨김, `act` Active, `btn` 글자 없는 TextButton. 머리 두 줄(`#`)에 같은 설명이 있다. 머리 두 줄에 없는 것: `lo=` LayoutOrder(0이면 생략. 상점 탭 `Tab_Pickaxe` 1·`Tab_Bag` 2, 설정 행 1~7 등 목록 순서), `attr{이름=값,...}` 숫자·글자 속성(이름순. 예: `ObjectiveCard`의 `HeightCollapsed`·`HeightExpanded`·`HeightExpandedNoSide`·`FooterY`·`FooterYNoSide`), `z=` ZIndex(1이면 생략), `rot=` 회전, `clip`, `scroll=`·`auto=` 스크롤·자동 크기.
