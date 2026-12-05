# build/ui — StarterGui 빌드 스크립트 (T06)

`StarterGui`의 ScreenGui 7개(Hud, HudFx, ModalDim, Shop, Settings, Toasts, Loading)를 만드는 Luau와 트리 덤프. 스펙은 `docs/ui-ux-spec.md`(§3, §5, §6), 계약은 구현 계획 `docs/plans/phase1-plan.md` 2장·4장·부록 A-T06이다. `Theme`와 `IconKit`은 `departments/dev/src/ReplicatedStorage/Shared/UI/`가 원본이다(Studio `ReplicatedStorage.Shared.UI`).

## 파일

| 파일 | 하는 일 |
|---|---|
| `lib/00_ui_common.luau` | 공용 함수: `Plate`(바닥 + 면 + 광택), `T`(글자), `B`(투명 버튼), `Icon`(IconKit 아이콘), `gui`·`publish`(ScreenGui 만들기·바꿔치기) 등 |
| `05_gui_settings.luau` | `StarterGui.ScreenOrientation = LandscapeSensor`, `ShowDevelopmentGui = false`(pcall로 쓰고 다시 읽어 결과를 돌려준다) |
| `10_hud.luau` `20_hudfx.luau` `35_modaldim.luau` `40_shop.luau` `50_settings.luau` `30_toasts.luau` `60_loading.luau` | ScreenGui 하나씩 |
| `90_dump.luau` | 트리 덤프. 아래 형식(`UISizeConstraint`는 자기 줄에 `min=`·`max=`, 두께가 있는 스크롤 막대는 `bar=두께/색`, 웨이브 2d) |
| `99_validate.luau` | 자체 점검: 7개와 속성, 스크립트 0, 이름 누락 0, 설정 7행, 설정 패널 치수(6줄 스크롤 없음·작은 화면 안·스크롤바, 웨이브 2d), 예산, 터치 44dp·글자 12dp, 외부 에셋 0, 목표 카드 3상태 높이와 Footer 위치, 상점 탭 순서, 상점 카드 강조(외곽선·Halo·NextRibbon) 잘림 경계 계산(스크롤러 여백 8 안), 상점 카드 자물쇠 자리(제목·단계·StatA·Action과 안 겹침, 웨이브 4c), 6개 캔버스 겹침, Theme·IconKit RT-57 |
| `ui_tree_dump.txt` | 90_dump의 결과. T15~T17이 이 이름과 경로에 맞춘다(웨이브 2d에 Settings 구역만, 웨이브 4c에 Shop의 `Lock` 한 줄과 Toasts의 배너 `Title` 한 줄을 바꿨다) |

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

## 웨이브 2d: 설정 패널 치수 (2026-11-14, W2-49)

※ 웨이브 3(W3-52)에서 패널 최대 높이가 413 → 415, 줄 창이 336 → 338로 바뀌었다. 아래 표와 숫자는 바뀐 값으로 고쳤고, 2d 때의 서명·해시는 '결과' 문단에 그때 값으로 남겼다. 바뀐 까닭과 잰 값은 아래 '웨이브 3'에 있다.

T10 Play 화면(788×675)에서 설정 패널(420×288)의 줄 창이 211이라 6줄(336) 가운데 4번째가 잘리고 5·6번째는 스크롤해야 보였다(스크롤바 4px). 키트 `50_settings`로 `StarterGui.Settings`만 다시 만들었다(다른 ScreenGui 6개의 전후 덤프는 글자 하나까지 같다).

**무엇이 달라졌나**

| 자리 | 전 | 후 |
|---|---|---|
| `Panel` 크기 | 420 × 288 | 폭 420 · 높이 `캔버스 − 16`(`UDim2.new(0, 420, 1, -16)`) |
| `Panel.SizeLimit`(UISizeConstraint, 새로 더함) | 없음 | 최대 420 × 415 (415 = 머리 44 + 줄 창 338 + 꼬리 28 + 립 5. 줄 창 338 = 내용 336 + 여유 2, 웨이브 3) |
| `Rows` 크기 | 420 × 211 (위치 y 44) | `(1,0,1,-72)`(Face 높이 − 머리 − 꼬리, 위치 y 44) |
| `Footer` | 420 × 28, 위치 y 255 | `(1,0,0,28)`, 위치 `(0,0,1,-28)`(Face 아래에 붙음) |
| 스크롤바 | 두께 4, `GrayDeep` | 두께 8, `Sky`(막대 그림이 반투명이라 화면에서는 연한 하늘색) |
| 줄 종류·순서·이름, 머리, 닫기 버튼, 줄 높이 48 | | 그대로 |

**왜 이 방법인가**: 컨트롤러(T17)에 기대지 않고 트리만으로 되게 했다. `L.scale(panel, "Fit")`(`lib/00_ui_common`의 `L.scale`)은 이름이 `Fit`이고 `Scale = 1`인 `UIScale`을 만들 뿐이라 컨트롤러가 값을 바꾸기 전에는 아무것도 줄이지 않는다. 그래서 `Fit`은 1로 두고(높이가 이미 캔버스 안이라 줄일 일이 없다) 패널 높이를 화면 비율로 잡았다. 큰 화면에서는 415에서 멈춰 6줄이 다 보이고, 작은 화면에서는 패널이 줄어 화면 안에 들어가며 줄 창에 스크롤이 남는다(줄 높이 48 = 터치 영역은 줄이지 않는다). 폰 화면 판정은 T18M이다.

**UISizeConstraint를 써도 되는 까닭(스펙 §2.3 규칙 5의 예외)**: 'UIScale과 함께일 때 최소·최대가 dp인지 px인지' 몰랐는데 Studio에서 재 봤다. `SurfaceGui`(FixedSize 788×675) 안에 `UIScale 2`인 `Canvas`와 그 자식 `Frame`(`Size = (0, 200, 1, -16)`, `MaxSize = (inf, 150)`)을 만들었더니 `AbsoluteSize`가 400 × 300이었다: 최대는 dp(배율 전) 단위다. 그래서 `UIScaler`가 `s`를 바꿔도 415dp에서 멈춘다(웨이브 2d 때는 413dp).

**잰 값**(Edit, `SurfaceGui`(FixedSize)에 `StarterGui.Settings.Canvas` 복사본을 넣고 엔진이 계산한 `AbsoluteSize`·`AbsoluteWindowSize`·`AbsoluteCanvasSize`를 읽었다. 화면 설정을 바꾸지 않았다. `ScreenInsets = CoreUISafeInsets`는 SurfaceGui에 없어 위 값은 안전 여백 0 기준이다)

| 화면(캔버스) | 패널 | 줄 창 높이 | 내용 높이 | 스크롤 | 보이는 줄 |
|---|---|---|---|---|---|
| 788 × 675 (Studio Play) | 420 × 415 | 338 | 336 | 필요 없음 | 6줄 모두 온전히 |
| 844 × 390 (폰 가로) | 420 × 374 | 297 | 336 | 필요함(막대 보임) | 5줄 온전히 + 6번째 일부 |
| 640 × 360 (폰 작은 가로) | 420 × 344 | 267 | 336 | 필요함(막대 보임) | 4줄 온전히 + 5번째 일부 |

스크롤이 남는 화면에서는 줄 창의 보이는 폭이 막대 두께만큼 줄어(`AbsoluteWindowSize` 412) 줄이 오른쪽 여백(12dp) 안에 있는 막대와 겹치지 않는다. 6줄이 다 보이는 최소 캔버스 높이는 431(= 415 + 16)다. 막대는 캡처에서 화면 색 (152,221,217), 바탕(Cream) (232,223,206)으로 읽혔다(막대 그림이 반투명이라 `Sky` 그대로의 색보다 연하다). `UIScaler`가 `s`를 정하면 폰 가로는 캔버스 높이가 약 390dp(s = 높이/390)라 844×390의 값과 같아진다. 스펙의 UIScaler 식: PC `s = clamp(높이/720, 0.75, 1.75)`, 폰 `s = clamp(높이/390, 0.85, 1.5)`.

※ 4c(W4-49·W4-52·W4-59): 위 표는 안전 여백 0인 `SurfaceGui`에서 컨트롤러 없이 잰 값이고, 바로 위 문단의 '폰 가로는 캔버스 높이가 약 390dp' 계산도 위 여백을 빼지 않았다. 실제 Play에서는 위 여백 58이 빠져 기기 시뮬레이터 843×390의 캔버스는 843×332이고 패널 316·줄 창 239다(T18 IA). PC에서는 `SettingsController`가 `Row_ButtonScale`을 숨겨 5줄이다(T18 H K8-04). 기준은 UI 스펙 §2.1·§5.9다.

**T17(SettingsController)이 알아 둘 것**: `Fit`은 건드리지 않아도 된다(1). 터치가 아니라서 `Row_ButtonScale`을 숨기면(5줄, 내용 280) 줄 창 아래에 58dp 빈칸이 남는다(줄 창 338 − 280, 스크롤 없음). 음악 행(`Row_Music`)을 켜면(7줄, 내용 392) 415dp 패널에서도 스크롤이 남으므로 `SizeLimit` 최대를 471(= 44 + 392 + 28 + 5 + 여유 2)로 올리고(키트의 `6 * 48`) `99_validate`의 기대값도 같이 고친다.

결과: `99_validate` 기본 실행은 `UI 점검 PASS 24 / FAIL 0`(설정 패널 치수 한 줄이 늘었다). 키트를 두 번 돌려도 Settings 깊은 덤프가 글자 하나까지 같다(crc32 `68d15d7c`, 107줄). `ui_tree_dump.txt`는 Settings 구역만 바꿨다(구역 103줄 7806바이트 crc32 `049a659b`, 파일 23452 \| 323 \| `fbc82907`). 서명(`길이 | 줄바꿈 | crc32`): `50_settings.luau` 5955 \| 79 \| `a8bb1266`, `90_dump.luau` 8161 \| 206 \| `3e427240`, `99_validate.luau` 29195 \| 516 \| `5d4735d5`(Studio 조각 모듈과 같다). 그대로인 파일: `lib/00_ui_common.luau` 9439 \| 283 \| `59e235d0`.

## 웨이브 3: 줄 창 여유 2dp (2026-11-15, W3-52, V2d-4)

웨이브 2d의 줄 창은 내용 높이와 딱 같았다(336 = 336, 여유 0). 캔버스 배율이 소수(0.85, 1.05, 1.1, 1.333)이면 엔진의 계산 오차로 줄 창 안쪽이 내용보다 아주 조금 작아져 스크롤 막대 자리가 잡히고 줄 창 폭이 420 → 412로 줄었다(`UIScaler`(T16)가 소수 배율을 쓰기 전에 고친다). `50_settings`에 `SLACK = 2`를 더해 `PANEL_MAX_H = HEAD_H + ROWS_H + FOOT_H + Sh.Lip + SLACK`(= 415)로 했다. 꼬리 칸 위치 `(0, 0, 1, -28)`는 그대로이고 줄 창만 2dp 길어진다(Rows 창 338 = 내용 336 + 2). `Rows`·`Footer`의 값은 바뀌지 않았다.

**엔진으로 잰 값**(Edit, 임시 `SurfaceGui`(FixedSize)에 `StarterGui.Settings.Canvas` 복사본을 넣고 `Scale`과 `Canvas.Size = fromScale(1/s, 1/s)`를 바꿔 가며 `Rows.AbsoluteWindowSize`를 읽었다. 임시 인스턴스는 지웠다). '막대 있음'은 줄 창의 보이는 폭이 줄 창 폭보다 작아지는 경우다.

| 캔버스 | 배율 | 최대 415(지금) | 최대 413(옛 값) |
|---|---|---|---|
| 788 × 675 | 1.0 | 줄 창 338 = 내용 338, 막대 없음 | 336, 막대 없음 |
| 788 × 675 | 0.84 | 막대 없음 | 막대 없음 |
| 788 × 675 | 0.85 · 0.94 · 1.05 | 막대 없음 | **막대 있음**(창 폭 357 → 350.2 등) |
| 788 × 675 | 1.08 | 막대 없음 | 막대 없음 |
| 788 × 675 | 1.1 · 1.333 | 막대 없음 | **막대 있음** |
| 844 × 390 · 640 × 360 | 1.0 | 막대 있음(패널 374·344, 줄 창 297·267, 예상대로) | 같음 |

그러니까 8개 배율 모두 막대가 사라졌고(옛 값은 5개에서 잡혔다) 작은 화면은 예전처럼 스크롤이 남는다. 실폰 모습은 T18M이 본다.

**결과**: `99_validate`는 `UI 점검 PASS 24 / FAIL 0`이다(설정 패널 치수 행의 기대값이 415로 바뀌고 'H675에서 줄 창 ≥ 내용 + 2' 확인이 더해졌다. 행 수는 그대로다). 키트를 두 번 돌려도 같은 트리다(Settings 깊은 덤프 107줄 8212바이트 crc32 `3e8bfafa`, 구역 103줄 7806바이트 `52c0c21d`). `ui_tree_dump.txt`는 287줄 `max=420x413` → `max=420x415` 한 줄만 바뀌었다(`90_dump`로 다시 뽑은 전체 덤프가 이 파일과 글자 하나까지 같다: 23452 \| 323 \| `65ba4993`). 다른 ScreenGui 6개와 Settings의 나머지 줄은 그대로다. 서명(`길이 | 줄바꿈 | crc32`): `50_settings.luau` 6459 \| 82 \| `2101531b`, `99_validate.luau` 29771 \| 521 \| `cee40042`. 그대로인 파일: `lib/00_ui_common.luau` 9439 \| 283 \| `59e235d0`, `90_dump.luau` 8161 \| 206 \| `3e427240`.

## 웨이브 4c: 잠긴 카드의 자물쇠 자리와 배너 제목 (2026-12-05, W4-58, T18 H-02·H-03)

T18이 찾은 상점·토스트 글자 결함 둘을 W4-58대로 고쳤고, 배너 제목의 높이와 위치는 W4-134로 다시 고쳤다. 두 ScreenGui 모두 **다시 만들지 않고** Studio에서 적은 속성만 바꿨고, 키트 파일은 같은 값으로 맞췄다(키트를 `L.publish`만 바꾼 사본으로 빌드해 Studio 템플릿과 지문을 견줬다). 조각은 `ServerStorage.__Stage_D2`에 `Ui` 접두 이름(`UiCommon`·`UiShop`·`UiToasts`·`UiDump`·`UiValidate`. W4-134로 다시 고칠 때는 `UiShop`을 뺀 넷)으로 올렸다(맵 조각은 따로 `__Stage_D1`).

| 결함 | 자리 | 전 | 후 |
|---|---|---|---|
| H-02 잠긴 카드의 자물쇠가 제목을 가림 | `Shop.Templates.ItemCard.Face.LockOverlay.Lock`의 `Position` | (0.5,0,0.4,0): `Face` y 73.2~105.2, 제목(76~96)을 32×20·단계(96~110)를 32×9.2 덮음 | (0.5,0,0,148): `Face` y 132~164. 제목·단계·`StatA`·`Action`과 안 겹침. 크기 32·앵커·`Reason`·`LockOverlay`는 그대로 |
| H-03 배너 제목 '다음 지역은 곧…' 잘림 | `Toasts.Templates.ToastBanner.Face.Title`의 `TextSize`·`TextWrapped`·`TextTruncate`·`Size`·`Position` | Bold 32(Hero) 한 줄, 말줄임, 크기 (1,-62,0,36)·위치 (0,56,0,4)(높이 36 고정) | Bold 20(Title) + 외곽선 2.5 그대로, 두 줄까지 감쌈, 말줄임 없음, 크기 (1,-62,0,40)·위치 (0,56,0,2)(높이 40 고정, 자동 높이 없음, W4-134). `StringKey`·`Icon`·`Sub`·판 240×76은 그대로 |

**왜 이 방법인가**: 자물쇠는 W4-58의 '제목 아래'를 지키면서 `StatA` 아래·`Action` 위의 빈 띠에 두었다(`StatB`·`StatC` 가운데는 가려질 수 있고 받아들였다. 잠긴 카드의 스탯은 맛보기다). 배너 판 폭은 `ToastController`의 쌓기 폭 240과 CanvasGroup 여백에 묶여 템플릿만으로 넓힐 수 없고, 부제가 없는 배너는 컨트롤러가 제목을 세로 가운데로 옮길 뿐 크기는 건드리지 않는다. 그래서 글자를 `Theme`에 있는 Title 20으로 줄이고 두 줄을 허락했다. 처음(W4-58)에는 자동 높이로 두 줄을 받으려 했지만, 컨트롤러가 옮긴 세로 가운데 자리에서는 자동 높이가 자라지 않아 영어 둘째 줄이 들어가지 않았다. 그래서 W4-134로 칸을 Title 20 두 줄 높이인 40에 고정하고(위치 y 4 → 2, 한 줄 글자의 가운데 y 22는 그대로) 자동 높이를 껐다. `TextScaled`는 쓰지 않는다(스펙 §2.3 규칙 8). 칸이 두 줄 높이라 말줄임이 필요 없고, 소수 배율에서 마지막 줄에 '…'가 생기는 일을 막으려고 말줄임을 껐다.

**잰 값**(Edit): E2(`TextService`, 제목 칸 폭 178): 고치기 전 Bold 32 자연 폭은 한국어 '다음 지역은 곧 열려요!' 215·영어 371(둘 다 178보다 길어 말줄임), '가방 가득!' 98·'Bag full!' 117이고, 한글 한 자는 Bold 32에서 약 20.6dp(0.64em)다. 고친 뒤 Bold 20 자연 폭은 한국어 137(1줄)·영어 236(178 폭에서 2줄, 높이 40)·'가방 가득!' 62(1줄)·'Bag full!' 75(1줄)다. E5(`SurfaceGui`, 배율 1·0.85·0.9375·1.333, 제목 높이 dp)는 처음 값(높이 36·자동 높이)에서 네 배너 모두 네 배율에서 36이었고, 영어 'The next area opens soon!'만 `TextFits` 거짓(글자 높이 한 줄)이었다. 부제가 없어 `ToastController`가 제목을 세로 가운데(위치 (0,56,0.5,0), AnchorPoint (0,0.5))로 옮기면 자동 높이가 자라지 않았다(배율 1에서 잼: 템플릿 자리 (0,56,0,4)·AnchorPoint 0에서만 40으로 자랐고, 가운데 자리에서 AnchorPoint Y를 0이나 1로 바꿔도, 템플릿 자리에서 AnchorPoint Y만 0.5로 바꿔도 36이었다. 가운데 자리에서 자동 높이를 켠 채 칸을 40·44로 키워도 글자는 한 줄만 잡혔고, 자동 높이를 끄고 40으로 두면 두 줄이 들어갔다). W4-134 값(높이 40 고정·위치 y 2·자동 높이 없음)의 E5는 16칸 모두 제목 높이 40이고 `TextFits` 참이다. 글자 높이(배율 1·0.85·0.9375·1.333 순)는 영어 'The next area opens soon!'이 40·40·38.4·39(두 줄), 한 줄 배너 셋이 20·20·19.2·19.5다. E2에서 '가방 가득!' 배너의 제목 아래 끝과 부제 위 끝은 둘 다 42라 겹치지 않는다. 영어 배너의 둘째 줄이 화면에 보이는지는 확인 Play에서 본다.

**결과(2026-12-05)**: `99_validate`(UI)에 9b '상점 카드 자물쇠' 줄이 늘어 모두 25줄이다. 4c 끝 Studio의 마지막 줄은 `UI PASS 24 / FAIL 1 | StarterGui 속성`이다(`StarterGui.ShowDevelopmentGui`가 true면 'StarterGui 속성' 행이 FAIL이라 PASS 24 / FAIL 1, false면 PASS 25 / FAIL 0). `ui_tree_dump.txt`는 141줄(Shop `Lock`)과 297줄(Toasts 배너 `Title`) 두 줄만 바뀌었다(Shop 구역 108~184 5555 \| 77 \| `a4ad5f77`, Toasts 구역 288~310 1512 \| 23 \| `bf896d1c`, 파일 23451 \| 323 \| `a327d770`. W4-134 뒤 `90_dump`로 다시 뽑은 전체 덤프가 이 파일과 글자 하나까지 같다). 서명(`길이 | 줄바꿈 | crc32`, Studio 조각 모듈과 같다): `40_shop.luau` 6847 \| 81 \| `21464080`, `30_toasts.luau` 2411 \| 32 \| `ee93938d`, `99_validate.luau` 31897 \| 556 \| `8886c4a5`, `ui_tree_dump.txt` 23451 \| 323 \| `a327d770`. 그대로인 파일: `lib/00_ui_common.luau` 9439 \| 283 \| `59e235d0`, `90_dump.luau` 8161 \| 206 \| `3e427240`.

## 규칙

- 같은 입력이면 같은 트리다. 두 번 돌려 `dump(L, nil, true)`(아이콘 안쪽까지)와 `dump(L)`이 글자 하나까지 같아야 한다.
- 새 ScreenGui는 끝에서 한 번에 `StarterGui`에 붙인다(`L.publish`). 도중에 오류가 나면 옛 ScreenGui는 그대로 남는다.
- 판(Plate)의 내용은 `Face` 안에 넣는다. 정적 글자는 비워 두고 속성 `StringKey`를 단다(브랜드 글자 `Line1`·`Line2`만 채움). 템플릿 뿌리는 `Visible = false`.
- 스크립트·외부 에셋(이미지, 소리, 메시) 0. 글꼴은 Roblox 내장 패밀리뿐이다. 색·크기·모서리는 `Theme` 값만 쓴다.
- Canvas 배율은 s = 1이다(`Canvas.Size = fromScale(1/s, 1/s)`). 실제 s는 `UIScaler`(T16)가 런타임에 정한다.
- 저장하고 다시 연 Studio에서는 `GetChildren()` 안의 UI 보조 객체 자리가 바뀔 수 있다(`UIScale`·`UIListLayout`·`UIPadding`이 다른 자식 사이를 옮기고, 접힌 `r=`·`str=`·`ar=`의 나열 순서가 바뀐다). 같은 트리인데도 덤프의 길이·줄 수는 같고 crc32만 다르다(2026-11-10 복구 실측: GuiObject 형제 순서, 곧 그리기 순서는 306줄 모두 같았다). 글자 하나까지의 비교는 위 방법으로 **다시 빌드한 직후**에 하고, 다시 연 Studio에서 빌드 없이 비교할 때는 경로 기준 순서 무시 지문(각 줄을 '조상 경로 | 클래스 | 정렬한 속성'으로 바꿔 줄 전체를 정렬한 crc32)으로 같은 트리인지 본다.

## 덤프 형식

한 줄에 `<2칸 들여쓰기><이름> | <클래스> | <속성>`. `UICorner`·`UIStroke`·`UIAspectRatioConstraint`·`UIGradient`는 부모 줄의 속성(`r=`, `str=`, `ar=`, `grad=`)으로 접고, `IconKit` 아이콘은 한 줄(`icon=이름`)이다. 속성: `S` 크기(dp. 스케일이 있으면 `(xScale,xOffset,yScale,yOffset)`), `P` 위치(0이면 생략), `A` 앵커(0,0이면 생략), `bg` 바탕색 이름(/투명도), `tx` 글꼴/크기/색, `key` StringKey, `hide` 숨김, `act` Active, `btn` 글자 없는 TextButton. 머리 두 줄(`#`)에 같은 설명이 있다. 머리 두 줄에 없는 것: `lo=` LayoutOrder(0이면 생략. 상점 탭 `Tab_Pickaxe` 1·`Tab_Bag` 2, 설정 행 1~7 등 목록 순서), `attr{이름=값,...}` 숫자·글자 속성(이름순. 예: `ObjectiveCard`의 `HeightCollapsed`·`HeightExpanded`·`HeightExpandedNoSide`·`FooterY`·`FooterYNoSide`), `z=` ZIndex(1이면 생략), `rot=` 회전, `clip`, `scroll=`·`auto=` 스크롤·자동 크기.
