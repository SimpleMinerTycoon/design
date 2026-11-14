# build/ : 존 1 맵 빌드 스크립트 (디자인팀)

Studio `execute_luau`(Edit 모드)에서 실행하는 Luau 키트다. 맵은 Roblox 기본 파트(블록, 원기둥, 쐐기)를 스크립트로 조립하고, 무료 모델·메시·Union·Texture·Sound·스크립트는 쓰지 않는다. 설계 원본은 `../docs/zone1-level-design.md`(v0.2.3, 이름·계약은 `docs/plans/phase1-plan.md`가 이긴다)다.

## 파일

| 파일 | 내용 | 담당 |
|---|---|---|
| `lib/00_common.luau` | CEO 답 스위치 3개(맨 위), 팔레트 `Palettes.Meadow`, 헬퍼 `P`·`D`·`M`·`F`·`at`·`rel`·`parts`·`marker`·`signGui`, 부품 예산 카운터, 공용 점검 함수 5개 | T05 |
| `data/zone1_layout.luau` | 폴리곤, 길, 패치 26개, 예비 목록, 구조 지점 46개. **손으로 고치지 않는다**: `python -I tools/zone1_layout_check.py --lua > data/zone1_layout.luau` | T05 |
| `05_zonedata.luau` | `ServerStorage.ZoneData.Zone1` 전체(PlayArea·Bands·Places·Markers·Sockets·Rescue)를 지우고 다시 만든다 | T05 |
| `10_ground.luau` | 구역 바닥 3, 문턱 2, 길 17, 패치 흙 원판, Baseplate 색·Texture 삭제 | T05 |
| `20_cliffs.luau` | 절벽 콜라이더·면 장식·모자, 공사 울타리 뒤 투명 벽 | T05 |
| `30_plaza.luau` | 광장·장터, 아치+타워, 키오스크+상인, 깊이 안내판, 화단, 귀환 제단, 임시 가판, 포탈 2, 공사 울타리, SpawnLocation 색·태그·속성·Decal 삭제 | T05 |
| `60_ore_spawns.luau` | OreSpawn 192 + TempReserve 16 | T05 |
| `99_validate.luau` | 개수·예산(목표 1,300 경고·한도 1,800 실패)·계약·태그·구조 지점·지면 광선 격자(Baseplate 제외)·스트리밍 검사와, T08 뒤에 쓰는 광석 템플릿 9·곡괭이 Tool 2 검사(폴더가 없거나 비어 있으면 SKIP). 출력만 한다. 격자 반복은 시작 때 정한 마감 하나(시작 + 20초)를 같이 쓴다(W1-89) | T05 |
| `tools/zone1_layout_check.py` | 패치·노드·구조 지점 계산과 검증(파이썬 표준 라이브러리만) | T05 |
| `reference/*.luau` | 아트 레퍼런스(ArtReference) 빌드 | 기존 |
| `40_landmarks.luau` | 랜드마크 66부품(바위 문·수정 문·수정 첨탑과 앞 원형 광장·큰 참나무, 모델 5개, 문 간판 2). `Workspace.Zone1.Landmarks`만 지우고 다시 만든다 | T09 |
| `50_props.luau` | 소품 182개·572부품(`Workspace.Zone1.Props`의 종류별 하위 폴더 10개). 종류마다 한 번씩 부르고(`ARGS.kind`), 그 하위 폴더만 지우고 다시 만든다 | T09 |
| `90_lighting.luau` | `Lighting` 속성과 자식(레벨 디자인 §5.2 표 26개 값)과 `ColorCorrection` 하나. `Lighting.Technology`는 읽지도 쓰지도 않는다 | T09 |
| `70_ore_templates.luau` | `ServerStorage.Assets.Ores`(이 폴더만 지우고 다시 만든다)에 `Ore_Stone_V1~3`·`Ore_Coal_V1~3`·`Ore_Copper_V1~3` Model 9개를 만든다. `PrimaryPart = Base`, `Base.PivotOffset = (0, -0.1, 0)`(피벗 = 바닥 중심), `Atomic`, 속성은 `OreId`·`Width`·`HalfHeight`·`Variant` 네 개뿐이다. 부품은 돌 5·석탄 6·구리 8(투명 `Base` 포함), 전부 `Anchored`이고 `Base`는 투명·충돌·질의·접촉 끔, `Body`만 충돌, `Base`를 뺀 부품은 `CanQuery = true`다. V2는 V1의 거울상, V3는 V1을 +120° 돌리고 `Facet1`·`Facet2`(구리는 `VeinB`·`VeinC`) 크기를 맞바꾼 것이다. 석탄 `Shine1`만 표 숫자 대신 `Facet1` 윗면 위로 놓았다(레벨 디자인 §3.4). 구리 맥·끝 색은 팔레트 `OreCopperVein` (240, 85, 20)·`OreCopperTip` (255, 140, 60)이다(W2-30) | T08 |
| `80_tools_pickaxe.luau` | `ReplicatedStorage.Assets.Pickaxes`에 `Pickaxe_01`·`Pickaxe_02` Tool 두 개를 만든다(이 두 개만 지우고 다시 만들고 폴더는 그대로 둔다). 부품 13개는 모두 Block이다: `Handle`은 0.30x2.50x0.30이고 손잡이 감김 부품(`Grip`, `GripRing`·`GripBand`, `Lash1`~`Lash3`)도 Block에 회전 0이다(W2-29, 사각 자루의 모서리가 원통 밖으로 보여서 바꿨다). `WeldConstraint` 12개(`Part0 = Handle`, `Handle`의 자식), `Grip = CFrame.new(0, -0.55, 0)`, 속성 `Tier`·`DisplayName`·`Kind`. 부품은 `Anchored = false`·`Massless`·충돌·접촉·질의 끔이다. `buildPickaxe(tier)`는 `TIERS` 표의 행으로 만들고 3~16단계는 2주 차에 행을 더한다 | T08 |

## 실행 순서와 방법

1. 숫자 확인: `python -I tools/zone1_layout_check.py` (`모두 통과`). 배치를 바꿨으면 `--lua`로 데이터 파일을 다시 만든다.
2. Studio(Edit, 플레이 중 금지)에서 **키트마다 한 번씩**: `05_zonedata` → `10_ground` → `20_cliffs` → `30_plaza` → `60_ore_spawns`. 키트끼리 의존은 없다(자기 폴더만 지우고 다시 만든다).
3. 스트리밍 값(Q18, 아래 코드)을 한 번 쓴다.
4. `99_validate`로 확인한다(기본 실행은 `RESULT PASS 47 / FAIL 0 / WARN 0 / SKIP 0`. 광석 템플릿·곡괭이 Tool 폴더가 비어 있으면 그 두 줄이 SKIP으로 나온다).
5. 웨이브 2 T09: `90_lighting`을 맨 먼저 쓰고, `40_landmarks` → `50_props`(종류마다 한 번씩, 아래 'T09 키트')를 돌린 뒤 `99_validate`로 다시 확인한다. T09와 T08이 다 있을 때의 기본 실행은 `RESULT PASS 47 / FAIL 0 / WARN 0 / SKIP 0`(정적 렌더 합계 1,176)이다.
6. 웨이브 2c(2026-11-14, PM 4차 결정 W2-27~W2-39 가운데 디자인 몫): 팔레트 구리 두 값이 바뀌어(W2-30) `70_ore_templates`·`30_plaza`를, 곡괭이 감김 부품이 Block이 되어(W2-29) `80_tools_pickaxe`를, 소품 자리 규칙 네 가지가 더해져(W2-35) `50_props` 10종류를 다시 돌렸다(아래 'T08 키트'·'T09 키트'). 바뀐 키트는 다시 돌려 해시가 같은 것을 확인했다(소품 10종류는 두 번 더).

**실행 문자열 = `lib/00_common.luau` + `data/zone1_layout.luau` + 키트 파일을 이 순서로 이어 붙인 것**이다(`execute_luau`는 `require`가 안 된다). `99_validate`도 같다. 이어 붙인 전체가 하나의 함수 몸통이라 파일 맨 끝에 `return`을 두지 않고(`99_validate`·키트의 마지막 `return`만), 지역 변수는 200개를 넘기지 않는다. 키트 인자는 전역 `ARGS`(표)로 받는다(`ARGS.csv`, `ARGS.snap`).

웨이브 1 T05는 파일을 이렇게 올려 실행했다(참고, `loadstring`을 쓰지 않는다):

1. 각 파일을 `ServerStorage.__Stage_T05`의 ModuleScript `Source`에 올린다. 탭·따옴표·줄 끝 공백이 빠지지 않게 줄마다 `"..."` 문자열(이스케이프 줄 표)로 보내 `table.concat(L, "\n") .. "\n"`로 잇고, 조각마다 누적 길이·줄바꿈 수·crc32(zlib과 같은 값)를 로컬 파일과 맞췄다. 조각 이름은 파일 이름(`lib_00_common`, `data_zone1_layout`, `kit_10_ground` …)이다.
2. 실행기가 조각들의 `Source`를 이어 붙이고 `return function(ARGS) … end`로 감싸 새 ModuleScript로 `require`한 뒤 호출한다(새 인스턴스라 모듈 캐시 문제가 없고, 문법 오류는 `require`가 줄 번호와 함께 알려 준다). 예:

```lua
-- 실행기(요약). names = { "lib_00_common", "data_zone1_layout", "kit_10_ground" }, args = { csv = true } 등
local buf = { "return function(ARGS)\n" }
for _, n in ipairs(names) do buf[#buf + 1] = stage[n].Source end
buf[#buf + 1] = "\nend\n"
local tmp = Instance.new("ModuleScript")
tmp.Source = table.concat(buf)
tmp.Parent = stage
local ok, res = pcall(require(tmp), args)
tmp:Destroy()
```

3. 끝나면 `ServerStorage.__Stage_T05`를 지운다. Studio 저장은 PM이 `save_place`로 한다(W1-94).

조각 코드와 서명 검사는 hq `ops/tools/luau_chunks.py`가 만들어 준다(W2-36): `python -I ops/tools/luau_chunks.py <파일> <단계 폴더> <모듈 이름> 8000 <출력 폴더>`. 붙이기 전에 누적 서명을 계산해 기대와 다르면 아무것도 쓰지 않는다.

스트리밍 값(Q18, 한 번만. `pcall`로 쓰고 다시 읽어 확인한다. 쓰기가 막히면 CEO에게 '탐색기에서 Workspace를 클릭하고 속성 창의 Streaming 항목을 StreamingEnabled 체크, StreamingIntegrityMode = MinimumRadiusPause, StreamingMinRadius = 64, StreamingTargetRadius = 1024로 바꾼 뒤 Ctrl+S'를 부탁한다):

```lua
workspace.StreamingEnabled = true
workspace.StreamingIntegrityMode = Enum.StreamingIntegrityMode.MinimumRadiusPause
workspace.StreamingMinRadius = 64
workspace.StreamingTargetRadius = 1024
```

## CEO 답 스위치 (`lib/00_common` 맨 위)

| 스위치 | 기본 | 뜻 | 바꾸면 다시 실행할 키트 |
|---|---|---|---|
| `RESERVE_E07_E10` | `true` (Q6) | true면 OreSpawn 활성 192 + 예비 16(E07·E10, `OreSpawns.TempReserve`, 태그 없음, 흙 원판 없음). false면 208개로 복원 | `10_ground`, `05_zonedata`, `60_ore_spawns` |
| `BUILD_CONSTRUCTION_FENCE` | `true` (Q11) | false면 공사 울타리·표지·투명 벽 없이 소켓만 | `20_cliffs`, `30_plaza` |
| `BUILD_SHOP_STALL` | `true` (Q17) | false면 임시 가판(`ShopStall`) 생략 | `30_plaza` |

`99_validate`는 기대 개수를 스위치에서 계산한다. 복원(false) 경로는 T05가 한 번 시험했다(10_ground 74, 05_zonedata 59, OreSpawn 208, 그때의 `99_validate` 43/0 통과, 되돌린 뒤 snapshot이 처음과 같음). 웨이브 1 마무리에서 보강한 검사(지면 격자·예산 판정·템플릿 검사)로는 복원 경로를 다시 돌리지 않았다(Studio 맵을 바꾸지 않는 결정).

## T08 키트: 광석 템플릿·곡괭이 Tool (웨이브 2)

두 키트(`70_ore_templates`, `80_tools_pickaxe`)의 내용은 위 파일 표에 있다. 실행은 두 키트 모두 `lib/00_common.luau` + 키트 파일 하나를 이어 붙여 Edit 모드에서 한 번 돌린다(`data/zone1_layout`은 필요 없다). `ARGS = { snap = true }`면 만들지 않고 snapshot 해시만 돌려준다. 키트는 끝에 자체 점검 줄(이름·속성·피벗·물리 플래그·용접 그래프·최저점·거울/회전 식 대조·`assertContract`·`assertNoExternalAssets`)을 출력하고, `점검 불일치 0건 -> OK`여야 한다. 공용 점검 함수는 광석에 `assertContract(oresRoot, { decorQueryOk = function() return true end })`와 `assertNoExternalAssets(oresRoot, { deny = { "Highlight" } })`를, 곡괭이에는 `assertNoExternalAssets(pickRoot, { allow = { "Tool", "WeldConstraint" } })`만 쓴다(Tool 부품은 `Anchored = false`가 정답이라 `assertContract`를 쓰지 않는다). 곡괭이 자체 점검에는 W2-29 검사가 있다: 부품이 모두 Block이고, 감김 부품 7개(1단계 2 + 2단계 5)는 따로 적은 크기와 같고 `Handle` 기준 회전이 0이다.

결과(2026-11-14, 웨이브 2c 끝): `KIT 70_ore_templates: parts=48 hidden=9`, 최저점 -0.138(기준 -0.20 이상), 실제 윗점 돌 2.276/2.276/2.155·석탄 2.973/2.973/2.802·구리 3.634x3. 재실행 snapshot은 `Ores 689b2e23 (인스턴스 67)`, `Pickaxes 53b632ba (인스턴스 53)`로 한 번 더 돌려도 같다. 웨이브 2a 값(`Ores 6a3d7052`, `Pickaxes f67db04d`)에서 달라진 것은 구리 맥·끝 12부품의 `Color`(W2-30)와 곡괭이 감김 7부품의 `Shape`·`Size`·회전(W2-29)뿐이다(나머지 값은 부품별로 대조해 같았다). `99_validate` 기본 실행은 `RESULT PASS 47 / FAIL 0 / WARN 0 / SKIP 0`이다.

Studio에 올리는 요령은 위와 같다(`ServerStorage.__Stage_<작업 ID>` 조각 5~9KB, 조각마다 누적 길이·줄바꿈 수·crc32 대조. 조각 코드는 `luau_chunks.py`가 만든다). `execute_luau`는 `return`에 값을 여러 개 적어도 첫 값만 돌려주므로, 서명은 `string.format("%d %d %08x", ...)` 한 문자열로 돌려준다.

## T09 키트: 랜드마크·소품·조명 (웨이브 2)

위와 같은 방식(lib + data + 키트를 이어 붙여 `ServerStorage.__Stage_T09` 조각으로 올려 실행기로 돌린다)으로 돌린다. 모두 자기 폴더(`Landmarks`, `Props`의 종류별 하위 폴더, `Lighting`의 자기 자식)만 지우고 다시 만들고, 다시 돌려도 같은 결과다(해시는 아래). 표·규칙·그림자를 켜는 부품 표는 `../docs/zone1-level-design-t09.md`에 있다.

| 키트 | 실행 | 만드는 것 | 재실행 해시 |
|---|---|---|---|
| `90_lighting` | lib + 이 파일(data 필요 없음). 이 작업에서 가장 먼저 돌린다 | §5.2 표 26개 값을 쓰고 `pcall`로 다시 읽어 대조한다. `ColorCorrection`은 이름을 고정해 하나만 둔다. `LightingStyle`·`PrioritizeLightingQuality`는 읽어서 출력만 한다(`Soft`·`true`, W2-11) | 읽은 값 해시 `9fabc206` |
| `40_landmarks` | lib + data + 이 파일 | `Landmarks` 모델 5개 66부품(바위 문 16, 수정 문 21, 수정 첨탑 15 + 앞 광장 2, 큰 참나무 12), 문 기둥 몸통 12개만 충돌(`Structure`), 그림자 22, Neon 9 | snapshot `7175eb90` / 78 |
| `50_props` | lib + data + 이 파일 + `ARGS = { kind = "Trees" }` 같은 종류 이름, 종류마다 한 번 | 소품 182개 572부품: `Trees` 30·`Pines` 20·`Bushes` 24·`Grass` 30·`Flowers` 30·`Rocks` 20·`Carts` 2·`Crates` 6·`Crystals` 10·`CliffPines` 10. `ARGS = { kind = "verify" }`는 Props 전체를 점검만 하고(웨이브 2c 규칙 네 가지의 점검 포함), `dry = true`는 자리만 계산한다 | Props 전체 snapshot `e5205f0a` / 765 (웨이브 2c 이후. 종류별은 아래) |

- 소품은 종류마다 `Random.new(1501 + 순번)`(순번 0부터)이고, 자리를 정하는 우선순위(수레·상자 → 수정 → 절벽 소나무 → 나무 → 소나무 → 바위 → 덤불 → 풀 → 꽃)에서 앞선 종류의 자리를 같은 호출 안에서 다시 계산해 피한다. 그래서 Studio에 있는 다른 종류 폴더와 무관하게, 어떤 순서로 돌려도 같은 결과다.
- 웨이브 2c 자리 규칙 네 가지(W2-35, 자세한 값은 `../docs/zone1-level-design-t09.md` 2.2절): (1) 절벽 위 소나무는 그 자리를 덮는 `Cliffs` 부품(모자 포함) 가운데 가장 높은 윗면에 선다(x·z는 그대로, 줄기를 0.05 묻는 소품 공통 규칙은 그대로). (2) 나무·소나무의 잎은 모든 OreSpawn(예비 포함 208)에서 수평 2.5 이상 뗀다(자리는 중심 거리 규칙으로 뽑고 점검은 실제 잎 부품으로 한다). (3) 문 중심 (0, -123)·(0, -211) 반경 18 안에는 나무·소나무를 두지 않는다. (4) 풀·꽃의 길 중심선 여유는 9.5다. 잎 규칙 때문에 `Trees`는 `edge` 7 → 5, `gap` 1.5 → 1.0으로 여유만 줄였다(그래야 중층 16그루가 모두 들어간다). `ARGS = { kind = "verify" }`는 이 네 규칙을 실제 부품으로 점검해 `PASS 규칙(W2-35) ...` 줄로 돌려준다.
- 종류별 snapshot(웨이브 2c 이후, 두 번 더 돌려도 같다): `Trees` `84adbc9e`/181, `Pines` `54181ea3`/101, `Bushes` `c737167d`/73, `Grass` `2b4aa423`/121, `Flowers` `8819a76a`/91, `Rocks` `40e803f1`/61, `Carts` `f50ed88c`/25, `Crates` `9cf8a928`/19, `Crystals` `22ee658b`/41, `CliffPines` `4f849f09`/51. 우선순위가 앞선 `Carts`·`Crates`·`Crystals`는 웨이브 2a 값과 같고, `CliffPines`는 3그루(03·04·06)의 y만 바뀌었다.
- 이 키트들은 Studio 런타임 스크립트가 아니다(`Random.new`는 소품 자리용). 내 Studio 경로(`Landmarks`, `Props`, `Lighting`)에 스크립트는 0개다.

## 공용 점검 함수 (T08·T09·Z5b가 재사용)

키트 앞에 `lib/00_common.luau`를 이어 붙이면 쓸 수 있다. **점검할 루트(폴더)가 `nil`이면 그 검사는 SKIP한다**: `snapshot` → `nil, 0`, `assertNoExternalAssets`·`assertContract` → `{}, 0, "SKIP"`(세 번째 값이 `"SKIP"`이면 건너뛴 것이고, 정상이면 `nil`), `rayGrid` → `nil`. 호출한 쪽이 SKIP으로 적는다.

| 함수 | 하는 일 |
|---|---|
| `snapshot(root)` | 이름·클래스·CFrame·Size·색·재질·속성·태그를 정렬해 합친 crc32와 인스턴스 수. 재실행이 같은 결과인지, 남의 폴더가 안 바뀌었는지 본다. root가 nil이면 `nil, 0`(SKIP) |
| `assertNoExternalAssets(root, opts)` | 반환 `위반 목록, 검사한 인스턴스 수, 상태`. 허용 클래스(Part·WedgePart·CornerWedgePart·Model·Folder·SurfaceGui·TextLabel·UIStroke, NPC 2명의 Highlight, NPC Head 얼굴 Decal)만 허용. `opts.allow`·`opts.deny`로 루트별로 더하고 뺀다. **허용한 클래스를 포함한 모든 대상**(root 자신과 자손)에서 `TextureId`·`TextureID`·`Texture`·`Image`·`MeshId`·`SoundId`를 `pcall`로 읽어 `rbxassetid`가 있으면 위반이다(내장 `rbxasset://`는 괜찮다). 속성 문자열과 폰트 Family도 본다. root가 nil이면 `{}, 0, "SKIP"` |
| `assertContract(root, opts)` | 반환 `위반 목록, 검사한 BasePart 수, 상태`. Anchored, 충돌 파트는 `CanQuery` true + 태그 `Ground`/`Cliff`/`Structure`, `BarrierOnly`는 그 태그 하나만(`CanQuery` false), 장식은 충돌·질의·태그 없음. 태그 요구만 면제하는 것: 키오스크(Kiosk 폴더 아래), NPC(**`Merchant` 태그 Model, 이름이 `Keeper`인 Model**), 광석 Body, SpawnLocation, Baseplate. `Head` 부품이 있다는 이유로는 면제하지 않는다. `opts.decorQueryOk`·`opts.exempt(part)`로 루트별 예외를 둔다(광석 템플릿·소품 등). root가 nil이면 `{}, 0, "SKIP"` |
| `rayGrid(deadline)` | `PlayArea` 2스터드 격자의 각 점에서 상자 윗면부터 상자 높이만큼 `mapRoots`(태그 `MapRoot` 폴더 + SpawnLocation + Baseplate)만 대상으로 쏴 맞은 것이 없는 지점을 센다(4.4 BootCheck와 같은 규칙). Baseplate가 늘 맞아서 **지면 구멍은 못 잡는다** → 지면 구멍은 `99_validate`의 '지면 광선 격자(Baseplate 제외)'가 잡는다. **시간 상한(W1-89)**: `deadline`은 선택 인자이고 `os.clock()` 기준 마감 시각(절대 값)이다. 한 번의 `execute_luau`에서 격자 반복을 여러 개 돌리면 시작 때 마감 하나를 정해 모두에 같이 넘긴다(`99_validate`는 시작 + 20초). 안 넘기면 부른 시각 + 10초가 자체 마감이다. 행마다 검사해 마감을 넘기면 `error("watchdog: rayGrid")`로 끝낸다 |
| `assertNothingSecretInWorkspace()` | `Workspace`에 볼륨·마커·소켓 태그, `Phase2Action`·`Replaces`·`Phase`·`Place` 속성, 금지 이름이 있으면 목록으로 돌려준다 |

## 간판 문구와 StringKey (Q28)

월드 간판은 SurfaceGui + TextLabel(`FontFace` GothamSSm Bold, `TextScaled` 없음, `AutoLocalize` false, Ink 외곽선)이고 TextLabel 속성 `StringKey`에 키를 단다. 한국어를 쓰고, 영어는 Strings 담당이 채운다(아래는 제안).

| 간판 | 줄(TextLabel) | 한국어 | `StringKey` | 영어 제안 |
|---|---|---|---|---|
| 존 문 보 앞·뒤(`Plaza.Gate.Beam`, `BoardFront`/`BoardBack`) | `Title` | 초원 채석장 | `world.zone1.title` | Meadow Quarry |
| | `Sub` | ZONE 1 | `world.zone1.sub` | ZONE 1 |
| 깊이 안내판(`Plaza.DepthBoard.Board`) | `Title` | 채석장 안내 | `world.depth.title` | Quarry Guide |
| | `Entrance` | 입구 · 돌 | `world.depth.entrance` | Entrance · Stone |
| | `Mid` | 중층 · 돌, 석탄 | `world.depth.mid` | Middle · Stone, Coal |
| | `Deep` | 심층 · 돌, 석탄, 구리 | `world.depth.deep` | Deep · Stone, Coal, Copper |
| | `Tip` | 깊이 들어갈수록 값비싼 광석이 나와요 | `world.depth.tip` | Dig deeper for pricier ore |
| 포탈 2(`TempPhase1.Portal2.Sign.Board`) | `Title` | 사막 협곡 | `world.portal2.title` | Desert Canyon |
| | `Progress` (두 줄) | 400 코인 · 총 Lv 10 / 잠겨 있어요 | `world.portal2.progress` | 400 coins · Total Lv 10 / Locked |
| 공사 표지 3(`TempPhase1.Fence.Sign1~3.Board`) | `Text` | 펫 캠프 · 곧 열려요 | `world.camp.sign` | Pet Camp · Opening soon |
| 귀환 제단 표지(`Plaza.ReturnAltar.Sign.Board`) | `Text` | 광장으로 가는 길 · 곧 열려요 | `world.return.sign` | Road to the Plaza · Opening soon |
| 바위 문 간판(`Landmarks.RockGate.Sign.Board`, 스폰 쪽 +z 면) | `Text` | 중층 · 석탄이 나와요 | `world.door.mid` | Middle · Coal ahead |
| 수정 문 간판(`Landmarks.CrystalGate.Sign.Board`, 스폰 쪽 +z 면) | `Text` | 심층 · 구리가 나와요 | `world.door.deep` | Deep · Copper ahead |

## 검증과 대조

- `99_validate` 출력은 한 줄에 하나씩 `PASS` / `FAIL` / `WARN`(목표 초과 같은 경고, FAIL로 세지 않는다) / `SKIP`(점검할 폴더가 아직 없다) / `INFO`이고 마지막 줄이 `RESULT PASS n / FAIL m / WARN w / SKIP s`다. 웨이브 2c 끝(2026-11-14)의 기본 실행은 `RESULT PASS 47 / FAIL 0 / WARN 0 / SKIP 0`(정적 렌더 합계 1,176)이다.
- 태그 개수는 Workspace 쪽(`Merchant`·`Portal`·`ZoneArrival`·`ShopStall`·`MapRoot`)을 **Workspace 안에서만**, ZoneData 쪽(`PlayArea` 1·`BandZone` 3·`PlaceZone` 1·`GuideMarker` 4·`Socket` 4)을 **ZoneData.Zone1 안에서만** 센다. 볼륨·마커·소켓 태그는 Workspace 안에 0이다. 다른 작업의 임시 인스턴스가 게임 어딘가에 같은 태그를 달고 있어도 흔들리지 않는다.
- 예산은 'Zone1 정적 렌더 합계'(Zone1 아래 투명하지 않은 BasePart, 광석 제외) 하나를 목표 1,300(넘으면 `WARN`)과 한도 1,800(넘으면 `FAIL`)로 따로 판정하고, 이 키트(T05) 몫(538)은 `INFO`로 따로 적는다. Highlight 기대 개수는 스위치에서 계산한다(`1 + (BUILD_SHOP_STALL ? 1 : 0)`).
- 지면 광선 격자 두 가지: `rayGrid`(BootCheck 규칙, Baseplate 포함 → 구멍 0이어야 하지만 지면 구멍은 못 잡는다)와 **'지면 광선 격자(Baseplate 제외)'**(걷는 폴리곤 안 2스터드 격자 점마다 PlayArea 윗면에서 쏴, 대상 = Zone1 아래 태그 `Ground` 파트 + SpawnLocation. 맞은 것이 없으면 지면 구멍). 지금 맵: 점 14,239, 구멍 0, 맞은 곳 Slabs 12,575·Floors 1,399·Sills 216·SpawnLocation 49. `ARGS = { control = true }`면 슬랩 `G2_Lime`을 대상에서 빼는 가상 구멍으로 이 검사를 시험한다(맵은 안 바뀐다. 지금 Baseplate 제외 격자는 2,288점을 잡고, Baseplate를 넣으면 0점으로 가려진다). `rayGrid`와 이 격자(대조 시험의 둘 포함)는 `99_validate` 시작 때 정한 마감 하나(시작 + 20초)를 같이 쓰고, 넘으면 `error("watchdog: rayGrid")`·`error("watchdog: groundGrid")`로 실행이 끝난다.
- 광석 템플릿·곡괭이 Tool 검사(레벨 디자인 §6.4): `ServerStorage.Assets.Ores`에 `Ore_<Stone|Coal|Copper>_V1~3` 9개(Model, `PrimaryPart = Base`, 속성 `Width`·`HalfHeight`(숫자), Atomic, 스크립트·Sound·Highlight 0), `ReplicatedStorage.Assets.Pickaxes`에 `Pickaxe_01`·`Pickaxe_02`(Tool, `Handle`, BasePart 13, 모두 `Massless`). **폴더가 없거나 비어 있으면 `SKIP`**(T08 전). `ARGS = { oresRoot = <폴더>, pickaxesRoot = <폴더> }`로 다른 폴더를 검사할 수 있다(검사 코드 자체 시험용).
- `ARGS = { csv = true }`면 OreSpawn 좌표 CSV(`CSV_ORE`)와 구조 지점 CSV(`CSV_RESCUE`)도 돌려준다. 이것을 파일로 저장해 `python -I tools/zone1_layout_check.py --csv`(활성 192), `--rescue`(활성 구조 지점 44)와 0.1 이내로 대조한다(T05 결과: 최대 차이 0.05, 구조 지점은 값이 같다).
- `ARGS = { snap = true }`면 키트 폴더 6곳의 snapshot 해시만 돌려준다. 키트를 두 번 실행해도 같고 다른 키트의 해시는 안 변해야 한다. 지금 값(웨이브 2c 끝): Ground c22f239e/75, Cliffs 4e487b88/303, Plaza c2e7e118/123, OreSpawns 4a19fafd/239, TempPhase1 5930bf4c/116, ZoneData.Zone1 31868844/63. Plaza만 웨이브 1 때(16927221/123)와 다르다: 구리 맥 색이 바뀌어(W2-30) 깊이 안내판의 `IconCopper` 색 하나만 달라졌다(부품별로 대조했다). 이 밖의 폴더 값: Landmarks 7175eb90/78, Props e5205f0a/765, Ores 689b2e23/67, Pickaxes 53b632ba/53.
- 미러 파일은 Studio 단계 파일(`Source`)과 글자 하나까지 같다. 로컬 서명: `python -I -c "import sys,zlib;b=open(sys.argv[1],'rb').read();print(len(b),b.count(10),format(zlib.crc32(b)&0xffffffff,'08x'))" <파일>`.

## 규칙 요약

- 월드 부품은 전부 `Anchored`, `CanTouch = false`. 충돌이 있으면 `CanQuery = true` + 태그 `Ground`/`Cliff`/`Structure`. 길·흙 원판·장식은 충돌·질의·태그 없음.
- 볼륨·마커·소켓·구조 지점은 `Workspace`가 아니라 `ServerStorage.ZoneData.Zone1`(투명, 충돌·질의·접촉 끔, `Locked`).
- 스크립트·Sound·MeshPart·Union·Texture 0. NPC 2명의 얼굴 Decal(`rbxasset://textures/face.png`)과 Highlight만 예외.
- 키트는 자기 폴더만 지우고 다시 만든다. `Workspace.Zone1`은 공유 폴더라 속성 `Zone = 1`과 태그 `MapRoot`만 붙인다.
- SpawnLocation은 위치·크기 그대로, 색·태그·속성 `Zone`·기본 Decal 삭제만 바꾼다(면 종류 `TopSurface`·`BottomSurface` 같은 다른 속성은 쓰지 않는다. 계획 3장).
- `execute_luau`에서 도는 모든 반복에는 상한이 있다(계획 8장 (9)): 부모를 따라 오르거나 자식을 지우는 반복은 `for` 횟수 상한(16·256), 격자 광선 반복은 `os.clock()` 기준 실제 시간 마감 하나를 같이 쓴다(`99_validate`는 시작 때 정한 시작 + 20초 하나를 `rayGrid`·지면 격자·대조 시험 격자가 모두 쓰고, `rayGrid`만 따로 부르면 부른 시각 + 10초. 넘으면 `error("watchdog: …")`로 그 자리에서 끝난다, W1-89). 그래서 격자 반복 시간의 합이 마감을 넘지 않고 한 번 실행은 30초 안이다. 돌려주는 문자열은 유효한 UTF-8이다.
- Studio 저장은 PM이 `save_place`로 한다(W1-94). 작업 에이전트는 저장하지 않는다. 큰 빌드는 검수를 통과한 뒤 PM이 저장해야 남는다.
