# build/ : 존 1 맵 빌드 스크립트 (디자인팀)

Studio `execute_luau`(Edit 모드)에서 실행하는 Luau 키트다. 맵은 Roblox 기본 파트(블록, 원기둥, 쐐기)를 스크립트로 조립하고, 무료 모델·메시·Union·Texture·Sound·스크립트는 쓰지 않는다. 설계 원본은 `../docs/zone1-level-design.md`(v0.2, 이름·계약은 `docs/plans/phase1-plan.md`가 이긴다)다.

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
| `99_validate.luau` | 개수·예산·계약·태그·구조 지점·스트리밍 검사(출력만) | T05 |
| `tools/zone1_layout_check.py` | 패치·노드·구조 지점 계산과 검증(파이썬 표준 라이브러리만) | T05 |
| `reference/*.luau` | 아트 레퍼런스(ArtReference) 빌드 | 기존 |
| `40_landmarks`, `50_props`, `90_lighting` | 랜드마크·소품·조명 | T09 |
| `70_ore_templates`, `80_tools_pickaxe` | 광석 템플릿·곡괭이 Tool | T08 |

## 실행 순서와 방법

1. 숫자 확인: `python -I tools/zone1_layout_check.py` (`모두 통과`). 배치를 바꿨으면 `--lua`로 데이터 파일을 다시 만든다.
2. Studio(Edit, 플레이 중 금지)에서 **키트마다 한 번씩**: `05_zonedata` → `10_ground` → `20_cliffs` → `30_plaza` → `60_ore_spawns`. 키트끼리 의존은 없다(자기 폴더만 지우고 다시 만든다).
3. 스트리밍 값(Q18, 아래 코드)을 한 번 쓴다.
4. `99_validate`로 확인한다(`RESULT PASS 43 / FAIL 0`).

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

3. 끝나면 `ServerStorage.__Stage_T05`를 지운다. 저장(Ctrl+S)은 CEO가 한다.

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

`99_validate`는 기대 개수를 스위치에서 계산한다. 복원(false) 경로는 T05가 한 번 시험했다(10_ground 74, 05_zonedata 59, OreSpawn 208, `99_validate` 43/0 통과, 되돌린 뒤 snapshot이 처음과 같음).

## 공용 점검 함수 (T08·T09·Z5b가 재사용)

키트 앞에 `lib/00_common.luau`를 이어 붙이면 쓸 수 있다. 점검할 폴더가 없으면 그 검사는 SKIP한다.

| 함수 | 하는 일 |
|---|---|
| `snapshot(root)` | 이름·클래스·CFrame·Size·색·재질·속성·태그를 정렬해 합친 crc32와 인스턴스 수. 재실행이 같은 결과인지, 남의 폴더가 안 바뀌었는지 본다 |
| `assertNoExternalAssets(root, opts)` | 허용 클래스(Part·WedgePart·CornerWedgePart·Model·Folder·SurfaceGui·TextLabel·UIStroke, NPC 2명의 Highlight, NPC Head 얼굴 Decal)만 허용. `opts.allow`·`opts.deny`로 루트별로 더하고 뺀다. 외부 에셋(`rbxassetid://`) 0 |
| `assertContract(root, opts)` | Anchored, 충돌 파트는 `CanQuery` true + 태그 `Ground`/`Cliff`/`Structure`(면제: 키오스크 Base·Counter, NPC, 광석 Body, SpawnLocation, Baseplate는 태그만), `BarrierOnly`는 그 태그 하나만(`CanQuery` false), 장식은 충돌·질의·태그 없음. `opts.decorQueryOk`·`opts.exempt`로 루트별 예외를 둔다(광석 템플릿 등) |
| `rayGrid()` | `PlayArea` 2스터드 격자의 각 점에서 상자 윗면부터 상자 높이만큼 `mapRoots`(태그 `MapRoot` 폴더 + SpawnLocation + Baseplate)만 대상으로 쏴 맞은 것이 없는 지점을 센다(4.4 BootCheck와 같은 규칙) |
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

## 검증과 대조

- `99_validate` 출력은 `PASS`/`FAIL` 한 줄씩과 마지막 `RESULT PASS n / FAIL m`이다. `ARGS = { csv = true }`면 OreSpawn 좌표 CSV(`CSV_ORE`)와 구조 지점 CSV(`CSV_RESCUE`)도 돌려준다. 이것을 파일로 저장해 `python -I tools/zone1_layout_check.py --csv`(활성 192), `--rescue`(활성 구조 지점 44)와 0.1 이내로 대조한다(T05 결과: 최대 차이 0.05, 구조 지점은 값이 같다).
- `ARGS = { snap = true }`면 키트 폴더 6곳의 snapshot 해시만 돌려준다. 키트를 두 번 실행해도 같고 다른 키트의 해시는 안 변해야 한다.
- 미러 파일은 Studio 단계 파일(`Source`)과 글자 하나까지 같다. 로컬 서명: `python -I -c "import sys,zlib;b=open(sys.argv[1],'rb').read();print(len(b),b.count(10),format(zlib.crc32(b)&0xffffffff,'08x'))" <파일>`.

## 규칙 요약

- 월드 부품은 전부 `Anchored`, `CanTouch = false`. 충돌이 있으면 `CanQuery = true` + 태그 `Ground`/`Cliff`/`Structure`. 길·흙 원판·장식은 충돌·질의·태그 없음.
- 볼륨·마커·소켓·구조 지점은 `Workspace`가 아니라 `ServerStorage.ZoneData.Zone1`(투명, 충돌·질의·접촉 끔, `Locked`).
- 스크립트·Sound·MeshPart·Union·Texture 0. NPC 2명의 얼굴 Decal(`rbxasset://textures/face.png`)과 Highlight만 예외.
- 키트는 자기 폴더만 지우고 다시 만든다. `Workspace.Zone1`은 공유 폴더라 속성 `Zone = 1`과 태그 `MapRoot`만 붙인다.
- 큰 빌드 뒤에는 CEO가 Studio에서 저장(Ctrl+S)해야 남는다.
