--!nocheck
-- 99_validate.luau : 존 1 맵 기본 키트 검증 (디자인팀, 웨이브 1 T05). 읽기만 한다(아무것도 고치지 않는다). Edit 모드에서 실행.
-- 기대 개수는 스위치에서 계산한다: RESERVE_E07_E10 = true 이면 OreSpawn 활성 192(80/48/64) + 예비 16(E07·E10 TempReserve), false 이면 208(96/48/64).
-- 검사: 개수·예산·Anchored·CanQuery·충돌 태그·BarrierOnly 위치·키오스크 투명 벽(W2-51)·볼륨 위치(Workspace 에 볼륨·마커·소켓 0)·스크립트/외부 에셋 0·MapRoot·ShopStall·스트리밍 값·구조 지점(PF-52)·
--   지면 광선 격자(BootCheck 규칙 + Baseplate 제외)·공용 점검 함수, 그리고 T08 뒤에 쓰이는 광석 템플릿 9개·곡괭이 Tool 2개(폴더가 없거나 비어 있으면 SKIP).
-- 출력: 줄마다 PASS / FAIL / WARN(목표 초과 같은 경고. FAIL 로 세지 않는다) / SKIP(점검할 폴더가 아직 없다) / INFO, 마지막 줄 RESULT PASS n / FAIL m / WARN w / SKIP s.
-- ARGS.csv = true: OreSpawn 좌표 CSV 와 구조 지점 CSV 도 돌려준다(도구 zone1_layout_check.py --csv / --rescue 와 0.1 이내 대조).
-- ARGS.snap = true: 폴더별 snapshot 해시만 돌려준다(재실행 같은 결과, 남의 폴더 변경 0 확인용). Ground·Cliffs·Plaza·OreSpawns·TempPhase1·ZoneData.Zone1·Secrets·Landmarks·Props·Ores·Pickaxes·SpawnLocation(웨이브 3에 뒤 여섯을 더했다).
-- 웨이브 3(W3-51, Z5b): 키오스크 벽 윗면 13.2(식은 키오스크 행), 숨은 상자 검사 네 행(13절. Secrets 폴더가 없으면 SKIP), 외부 에셋 검사에 Attachment 허용(PromptAttachment).
-- 웨이브 4c(W4-56·W4-78·W4-108): BarrierOnly 위치 규칙 행에 게이트 탑 막이(Plaza.Gate.Barrier_Tower 1)의 자리·크기·규칙 값 검사를 합치고, 키오스크 투명 벽 행의 S를 두 단까지 보게 했다(막이가 덮은 면은 뺀다. 행 수 그대로).
-- ARGS.control = true: 지면 광선 격자의 대조 시험(가상 구멍, 맵은 바꾸지 않는다)도 같이 돌린다.
-- ARGS.oresRoot / ARGS.pickaxesRoot = Instance: 템플릿·Tool 검사의 폴더를 바꾼다(검사 코드 자체 시험용. 기본 ServerStorage.Assets.Ores / ReplicatedStorage.Assets.Pickaxes).
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 실행. 반복에는 실제 시간 상한(watchdog)을 둔다(계획 8장 (9)).
-- 시간 상한(W1-89): 이 실행의 격자 반복 전부(10 rayGrid, 10b 지면 격자, ARGS.control 대조 시험의 격자 둘)가 시작 때 정한 마감 하나를 같이 쓴다.
--   마감 DEADLINE = 시작 + 20초(os.clock() 기준). 격자는 행마다 검사해서 넘기면 error("watchdog: …") 로 실행 전체가 끝난다.
--   그래서 격자 시간의 합이 20초를 넘지 않고, 격자 밖 검사는 개수가 정해진 반복뿐이라 execute_luau 한 번이 30초 안에 끝난다.
local DEADLINE = os.clock() + 20

local rows, fails, warns, skips = {}, 0, 0, 0
local function check(name, pass, detail)
	if not pass then fails += 1 end
	rows[#rows + 1] = string.format("%s %s %s", pass and "PASS" or "FAIL", name, detail or "")
end
-- 목표 초과 같은 경고: 통과면 PASS, 아니면 WARN (FAIL 로 세지 않는다)
local function warnCheck(name, pass, detail)
	if not pass then warns += 1 end
	rows[#rows + 1] = string.format("%s %s %s", pass and "PASS" or "WARN", name, detail or "")
end
-- 점검할 폴더가 아직 없어 건너뛴 검사 (PASS 도 FAIL 도 아니다)
local function skipCheck(name, why)
	skips += 1
	rows[#rows + 1] = string.format("SKIP %s %s", name, why or "")
end
local function info(name, detail)
	rows[#rows + 1] = string.format("INFO %s %s", name, detail or "")
end
local function xz(p) return Vector2.new(p.X, p.Z) end
local function countTag(tag, root)
	local n = 0
	for _, inst in ipairs(CollectionService:GetTagged(tag)) do
		if root == nil or inst:IsDescendantOf(root) then n += 1 end
	end
	return n
end

local zone1 = workspace:FindFirstChild("Zone1")
local zdRoot = ServerStorage:FindFirstChild("ZoneData")
local zdz = zdRoot and zdRoot:FindFirstChild("Zone1")
if not zone1 or not zdz then
	return "FAIL Workspace.Zone1 또는 ServerStorage.ZoneData.Zone1 이 없다. 키트를 먼저 실행한다."
end
local ground, cliffs, plaza = zone1:FindFirstChild("Ground"), zone1:FindFirstChild("Cliffs"), zone1:FindFirstChild("Plaza")
local spawnsF, temp = zone1:FindFirstChild("OreSpawns"), zone1:FindFirstChild("TempPhase1")
local sp = workspace:FindFirstChild("SpawnLocation")
local bp = workspace:FindFirstChild("Baseplate")

if ARGS.snap then
	local out = {}
	local assetsS, repA = ServerStorage:FindFirstChild("Assets"), game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	for _, e in ipairs({ { "Ground", ground }, { "Cliffs", cliffs }, { "Plaza", plaza }, { "OreSpawns", spawnsF }, { "TempPhase1", temp }, { "ZoneData.Zone1", zdz },
		{ "Secrets", zone1:FindFirstChild("Secrets") }, { "Landmarks", zone1:FindFirstChild("Landmarks") }, { "Props", zone1:FindFirstChild("Props") },
		{ "Ores", assetsS and assetsS:FindFirstChild("Ores") }, { "Pickaxes", repA and repA:FindFirstChild("Pickaxes") }, { "SpawnLocation", sp } }) do
		local h, n = snapshot(e[2])
		out[#out + 1] = string.format("%s=%s/%d", e[1], tostring(h), n)
	end
	return table.concat(out, " ")
end

-- 스위치에서 계산한 기대 개수
local expActive = { Entrance = 0, Mid = 0, Deep = 0 }
local expReserve, expDirtPatches = 0, 0
for _, pt in ipairs(LAYOUT.Patches) do
	if RESERVE_E07_E10 and LAYOUT.Reserve[pt[1]] == true then
		expReserve += 8
	else
		expActive[pt[2]] += 8
		expDirtPatches += 1
	end
end
local expTotal = expActive.Entrance + expActive.Mid + expActive.Deep
info("스위치", string.format("RESERVE_E07_E10=%s BUILD_CONSTRUCTION_FENCE=%s BUILD_SHOP_STALL=%s -> OreSpawn 활성 %d (%d/%d/%d) + 예비 %d", tostring(RESERVE_E07_E10), tostring(BUILD_CONSTRUCTION_FENCE), tostring(BUILD_SHOP_STALL), expTotal, expActive.Entrance, expActive.Mid, expActive.Deep, expReserve))

-- 1) 루트와 키트 폴더
check("Zone1 폴더·속성 Zone=1·태그 MapRoot", zone1:IsA("Folder") and zone1:GetAttribute("Zone") == 1 and CollectionService:HasTag(zone1, "MapRoot"), "")
check("MapRoot 태그 Workspace 폴더 1개", countTag("MapRoot", workspace) == 1, tostring(countTag("MapRoot", workspace)))
check("키트 폴더 5개(Ground·Cliffs·Plaza·OreSpawns·TempPhase1)", ground ~= nil and cliffs ~= nil and plaza ~= nil and spawnsF ~= nil and temp ~= nil, "")
if not (ground and cliffs and plaza and spawnsF and temp) then
	return table.concat(rows, "\n") .. "\nFAIL 키트 폴더가 없어 나머지 검사를 건너뛴다"
end

-- 2) OreSpawn
local tagged = { Entrance = 0, Mid = 0, Deep = 0 }
local activeSpawns, attrBad, flagBad = {}, 0, 0
for _, inst in ipairs(CollectionService:GetTagged("OreSpawn")) do
	if inst:IsDescendantOf(zone1) then
		activeSpawns[#activeSpawns + 1] = inst
		local b, v = inst:GetAttribute("Band"), inst:GetAttribute("Variant")
		if tagged[b] ~= nil then tagged[b] += 1 end
		if not (tagged[b] ~= nil and inst:GetAttribute("Zone") == 1 and type(inst:GetAttribute("Patch")) == "string" and type(v) == "number" and v >= 1 and v <= 3 and inst:GetAttribute("Grade") == nil) then attrBad += 1 end
		if not (inst.Size == V(1, 1, 1) and inst.Transparency == 1 and inst.Anchored and not inst.CanCollide and not inst.CanQuery and not inst.CanTouch and not inst.CastShadow) then flagBad += 1 end
	end
end
check("OreSpawn 태그 활성 합계", #activeSpawns == expTotal, string.format("%d (기대 %d)", #activeSpawns, expTotal))
check("OreSpawn 구역별(입구/중층/심층)", tagged.Entrance == expActive.Entrance and tagged.Mid == expActive.Mid and tagged.Deep == expActive.Deep, string.format("%d/%d/%d (기대 %d/%d/%d)", tagged.Entrance, tagged.Mid, tagged.Deep, expActive.Entrance, expActive.Mid, expActive.Deep))
check("OreSpawn 속성(Band·Zone·Patch·Variant 1~3, Grade 없음)", attrBad == 0, "위반 " .. attrBad)
check("OreSpawn 파트 모양(1x1x1, 투명, Anchored, 충돌·질의·접촉 끔)", flagBad == 0, "위반 " .. flagBad)
local reserveF = spawnsF:FindFirstChild("TempReserve")
local reserveParts, reserveTagged, reservePatches = 0, 0, 0
if reserveF then
	for _, d in ipairs(reserveF:GetDescendants()) do
		if d:IsA("BasePart") then
			reserveParts += 1
			if CollectionService:HasTag(d, "OreSpawn") then reserveTagged += 1 end
			if d:GetAttribute("Band") == nil or d:GetAttribute("Patch") == nil then reserveTagged += 1000 end
		elseif d:IsA("Folder") then
			reservePatches += 1
		end
	end
end
check("TempReserve: 패치 폴더·OS 파트·태그 없음", reserveF ~= nil and reservePatches * 8 == expReserve and reserveParts == expReserve and reserveTagged == 0, string.format("패치 %d, 파트 %d (기대 %d), 태그/속성 이상 %d", reservePatches, reserveParts, expReserve, reserveTagged))
local dirtCount = 0
for _, d in ipairs(ground:GetDescendants()) do
	if d:IsA("BasePart") and string.sub(d.Name, 1, 5) == "Dirt_" then dirtCount += 1 end
end
check("흙 원판 = 활성 패치 x 2 (예비는 만들지 않음)", dirtCount == expDirtPatches * 2, string.format("%d (기대 %d)", dirtCount, expDirtPatches * 2))

-- 3) 태그 개수 (4.2절). Workspace 쪽 태그는 Workspace 안만, ZoneData 쪽은 ZoneData.Zone1 안만 센다
--    (다른 작업의 임시 인스턴스가 게임 어딘가에 같은 태그를 달고 있어도 흔들리지 않는다)
local merchantModel = plaza:FindFirstChild("Kiosk") and plaza.Kiosk:FindFirstChild("Merchant")
local portalModel = temp:FindFirstChild("Portal2")
local stallModel = temp:FindFirstChild("Stall")
check("태그 Merchant 1 (Workspace 안, Plaza.Kiosk.Merchant)", countTag("Merchant", workspace) == 1 and merchantModel ~= nil and CollectionService:HasTag(merchantModel, "Merchant"), tostring(countTag("Merchant", workspace)))
check("태그 Portal 1 (Workspace 안, TempPhase1.Portal2)", countTag("Portal", workspace) == 1 and portalModel ~= nil and CollectionService:HasTag(portalModel, "Portal"), tostring(countTag("Portal", workspace)))
check("태그 ZoneArrival 1 (Workspace 안, SpawnLocation)", countTag("ZoneArrival", workspace) == 1 and sp ~= nil and CollectionService:HasTag(sp, "ZoneArrival"), tostring(countTag("ZoneArrival", workspace)))
check("태그 ShopStall (Workspace 안, BUILD_SHOP_STALL)", countTag("ShopStall", workspace) == (BUILD_SHOP_STALL and 1 or 0), tostring(countTag("ShopStall", workspace)))
local zdTags, zdWant = { "PlayArea", "BandZone", "PlaceZone", "GuideMarker", "Socket" }, { 1, 3, 1, 4, 4 }
local zdGot, wsGot, zdOk, wsOk = {}, {}, true, true
for i, tag in ipairs(zdTags) do
	zdGot[i], wsGot[i] = countTag(tag, zdz), countTag(tag, workspace)
	if zdGot[i] ~= zdWant[i] then zdOk = false end
	if wsGot[i] ~= 0 then wsOk = false end
end
check("ZoneData.Zone1 안 태그 PlayArea 1·BandZone 3·PlaceZone 1·GuideMarker 4·Socket 4", zdOk, table.concat(zdGot, "/"))
check("볼륨·마커·소켓 태그는 Workspace 안에 0 (SB-SV-09)", wsOk, table.concat(wsGot, "/"))
local secret = assertNothingSecretInWorkspace()
check("Workspace 에 볼륨·마커·소켓·Phase2Action·금지 이름 0 (SB-SV-09)", #secret == 0, #secret == 0 and "" or secret[1])

-- 4) 모델 이름·피벗·스트리밍 (4.7절)
local function near(a, b, eps) return (a - b).Magnitude <= (eps or 0.05) end
if merchantModel then
	local torso = merchantModel:FindFirstChild("Torso")
	check("Merchant: PrimaryPart Torso·피벗=Torso 중심·Persistent·속성 Zone=1 Role=Sell·Head", merchantModel:IsA("Model") and merchantModel.PrimaryPart == torso and torso ~= nil and near(merchantModel:GetPivot().Position, torso.Position, 0.01)
		and merchantModel.ModelStreamingMode == Enum.ModelStreamingMode.Persistent and merchantModel:GetAttribute("Zone") == 1 and merchantModel:GetAttribute("Role") == "Sell" and merchantModel:FindFirstChild("Head") ~= nil,
		"피벗 " .. tostring(merchantModel:GetPivot().Position))
	check("Kiosk 는 Folder, Booth(Atomic)·Merchant(Persistent)는 형제", merchantModel.Parent:IsA("Folder") and merchantModel.Parent.Name == "Kiosk" and merchantModel.Parent:FindFirstChild("Booth") ~= nil
		and merchantModel.Parent.Booth.ModelStreamingMode == Enum.ModelStreamingMode.Atomic, "")
end
if portalModel then
	local want = { Frame = "Model", Face = "Part", Lock = "Model", Chains = "Folder", Diorama = "Model", Fog = "Part", Sign = "Part" }
	local missing = {}
	for n, c in pairs(want) do
		local ch = portalModel:FindFirstChild(n)
		if not (ch and ch.ClassName == c) then missing[#missing + 1] = n end
	end
	local chainsOk = portalModel:FindFirstChild("Chains") ~= nil
	if chainsOk then
		for i = 1, 3 do
			local c = portalModel.Chains:FindFirstChild("Chain" .. i)
			if not (c and c:IsA("Model") and c:FindFirstChild("HalfA") and c:FindFirstChild("HalfB")) then chainsOk = false end
		end
	end
	local sign = portalModel:FindFirstChild("Sign")
	local board = sign and sign:FindFirstChild("Board")
	local signOk = board ~= nil and board:FindFirstChild("Title") ~= nil and board:FindFirstChild("Progress") ~= nil
	check("Portal2 자식 이름·클래스(Frame Model, Face Part, Lock Model, Chains Folder>Chain1~3>HalfA/B, Diorama Model, Fog Part, Sign>Board>Title/Progress)", #missing == 0 and chainsOk and signOk, "누락 " .. table.concat(missing, ","))
	check("Portal2: Persistent·피벗 (-52, 0.9, -4)·속성 Zone=2 Locked=true", portalModel.ModelStreamingMode == Enum.ModelStreamingMode.Persistent and near(portalModel:GetPivot().Position, V(-52, 0.9, -4)) and portalModel:GetAttribute("Zone") == 2 and portalModel:GetAttribute("Locked") == true, tostring(portalModel:GetPivot().Position))
	local fog = portalModel:FindFirstChild("Fog")
	check("Portal2 Fog 기본 불투명, Face 투명 0.35", fog ~= nil and fog.Transparency == 0 and portalModel:FindFirstChild("Face") ~= nil and math.abs(portalModel.Face.Transparency - 0.35) < 0.001, "")
	local titleLabel = board and board:FindFirstChild("Title")
	local progLabel = board and board:FindFirstChild("Progress")
	check("Portal2 간판 문구 (사막 협곡 / 400 코인 · 총 Lv 10 / 잠겨 있어요)", titleLabel ~= nil and titleLabel.Text == "사막 협곡" and progLabel ~= nil and progLabel.Text == "400 코인 · 총 Lv 10\n잠겨 있어요", "")
end
if BUILD_SHOP_STALL then
	check("Stall: Persistent·피벗 (15.5, 0.7, -38)·Keeper(태그 없음)·Phase2Action 없음", stallModel ~= nil and stallModel.ModelStreamingMode == Enum.ModelStreamingMode.Persistent and near(stallModel:GetPivot().Position, V(15.5, 0.7, -38))
		and stallModel:FindFirstChild("Keeper") ~= nil and #CollectionService:GetTags(stallModel.Keeper) == 0 and stallModel:GetAttribute("Phase2Action") == nil, stallModel and tostring(stallModel:GetPivot().Position) or "없음")
else
	check("Stall 생략(BUILD_SHOP_STALL = false)", stallModel == nil, "")
end
local fenceModel = temp:FindFirstChild("Fence")
local barriers = cliffs:FindFirstChild("Barriers")
check("공사 울타리·표지·투명 벽 (BUILD_CONSTRUCTION_FENCE)", (fenceModel ~= nil) == BUILD_CONSTRUCTION_FENCE and (barriers ~= nil) == BUILD_CONSTRUCTION_FENCE, string.format("Fence %s, Barriers %s", tostring(fenceModel ~= nil), tostring(barriers ~= nil)))
-- 키오스크 투명 벽(W2-51, 높이 W2-56·W3-51)과 BarrierOnly 위치 규칙. 벽은 Booth(Atomic) 안의 Barrier_Wall1~8(카운터 위에 같은 자리·방향·폭 0.9·길이 2.7) + Barrier_Lid(지름 7.0 원판).
--   벽 윗면(W3-51): 13.2. 식: 벽 윗면 >= S + 8.8(점프 실측, 발이 오르는 높이) + 2. S = 키오스크 중심에서 수평 16 안(부품 경계 상자까지 거리)에 있고 지면(장터 바닥 윗면 0.7)에서 점프로 바로 올라설 수 있는(윗면 <= 0.7 + 8.8)
--   충돌 윗면과, 그 면에서 한 번 더 뛰어 닿는 면(두 단, 웨이브 4c W4-78·W4-108. BarrierOnly 상자가 덮은 면은 뺀다)의 최고 높이다(Booth 안 Base·카운터·Barrier 는 뺀다. 지금은 PillarW_Base 윗면 2.3(1단). Gate/Tower_Base·탑 몸통은 게이트 탑 막이가 덮는다). 뚜껑 윗면은 8.15(= Roof1 윗면)이고 벽 윗면 - 4 이하다.
--   규칙 값은 절벽 투명 벽과 같다: BarrierOnly 하나만, Anchored, CanCollide, CanQuery·CanTouch·CastShadow 끔, 투명 1. 투명 1이라 렌더 합계(아래 6)에는 안 들어가고 '투명 마커·벽' 수에 센다.
do
	local kioskF = plaza:FindFirstChild("Kiosk")
	local boothM = kioskF and kioskF:FindFirstChild("Booth")
	local kbad, nBar, nWall = {}, 0, 0
	local minOv, maxOv, tops, lidTxt, standTxt = math.huge, -math.huge, {}, "뚜껑 없음", "설 수 있는 면 계산 없음"
	local JUMP_RISE, WALL_MARGIN, NEAR_R, FLOOR_TOP = 8.8, 2, 16, 0.7 -- 점프 실측, 여유, 가까운 반경, 장터 바닥 윗면
	local function ruleOk(d)
		local tags = CollectionService:GetTags(d)
		return d.Anchored and d.CanCollide and not d.CanQuery and not d.CanTouch and not d.CastShadow and d.Transparency == 1 and #tags == 1 and tags[1] == "BarrierOnly"
	end
	if boothM then
		for _, d in ipairs(boothM:GetChildren()) do
			if string.sub(d.Name, 1, 8) == "Barrier_" then
				nBar += 1
				if not (d:IsA("Part") and ruleOk(d)) then kbad[#kbad + 1] = d.Name .. " 규칙 값" end
			end
		end
		for k = 1, 8 do
			local w, c = boothM:FindFirstChild("Barrier_Wall" .. k), boothM:FindFirstChild("Counter" .. k)
			if not (w and c and w:IsA("Part") and w.Shape == Enum.PartType.Block) then
				kbad[#kbad + 1] = "Barrier_Wall" .. k .. " 없음"
			else
				nWall += 1
				local ov = (c.Position.Y + c.Size.Y / 2) - (w.Position.Y - w.Size.Y / 2) -- 벽 아래가 카운터 윗면보다 얼마나 아래인가
				minOv, maxOv = math.min(minOv, ov), math.max(maxOv, ov)
				tops[#tops + 1] = w.Position.Y + w.Size.Y / 2
				local same = math.abs(w.Position.X - c.Position.X) < 1e-3 and math.abs(w.Position.Z - c.Position.Z) < 1e-3 and math.abs(w.Size.X - c.Size.X) < 1e-3 and math.abs(w.Size.Z - c.Size.Z) < 1e-3
					and w.CFrame.RightVector:Dot(c.CFrame.RightVector) > 0.99999 and w.CFrame.LookVector:Dot(c.CFrame.LookVector) > 0.99999 and w.CFrame.UpVector:Dot(c.CFrame.UpVector) > 0.99999
				if not same then kbad[#kbad + 1] = "Barrier_Wall" .. k .. " 가 Counter" .. k .. " 와 같은 자리·방향이 아님" end
			end
		end
		local lid, base = boothM:FindFirstChild("Barrier_Lid"), boothM:FindFirstChild("Base")
		local merchant = kioskF and kioskF:FindFirstChild("Merchant")
		if not (lid and base and merchant and lid:IsA("Part") and lid.Shape == Enum.PartType.Cylinder) then
			kbad[#kbad + 1] = "Barrier_Lid(원판)·Base·Merchant 중 없는 것"
		else
			local lidTop, rLid = lid.Position.Y + lid.Size.X / 2, lid.Size.Y / 2
			local axisUp = math.abs(lid.CFrame.RightVector:Dot(Vector3.yAxis)) > 0.99999
			local mcf, msz = merchant:GetBoundingBox()
			local headTop = mcf.Position.Y + msz.Y / 2
			local wallTop = tops[1] or 0
			for _, t in ipairs(tops) do
				if math.abs(t - wallTop) > 1e-3 then kbad[#kbad + 1] = "벽 윗면이 같지 않음" break end
			end
			local roof1 = boothM:FindFirstChild("Roof1")
			local roofTop = roof1 and (roof1.Position.Y + roof1.Size.Y / 2) or math.huge
			if not axisUp or math.abs(lidTop - roofTop) > 1e-3 or math.abs(lidTop - 8.15) > 1e-3 or lidTop > wallTop - 4 + 1e-3 or math.abs(lid.Position.X - base.Position.X) > 1e-3 or math.abs(lid.Position.Z - base.Position.Z) > 1e-3 then
				kbad[#kbad + 1] = string.format("뚜껑이 세워지지 않았거나 윗면 %.2f 가 Roof1 윗면 %.2f(= 8.15)와 다르거나 벽 윗면 - 4 보다 높거나 가운데가 Base 와 다름", lidTop, roofTop)
			end
			-- 벽 높이 식(W3-51, W4-78): 벽 윗면 >= S + JUMP_RISE + WALL_MARGIN. S = 키오스크 중심에서 수평 NEAR_R 안의 '설 수 있는' 충돌 윗면 가운데 가장 높은 것.
			--   설 수 있는 면은 두 단까지 본다: (1단) 지면(FLOOR_TOP)에서 한 번 뛰어 닿는 면(윗면 <= FLOOR_TOP + JUMP_RISE),
			--   (2단) 1단 면 위에서 한 번 더 뛰어 닿고(윗면 <= 그 면 윗면 + JUMP_RISE) 그 면과 수평 틈이 STEP_GAP 이하인 면(T18 H-05: 받침 2.3 -> Shaft1 10.3).
			--   BarrierOnly 상자가 윗면을 덮은 면(상자 가로세로가 그 면을 덮고, 상자 아랫면 <= 윗면 + 0.05, 상자 윗면 >= 윗면 + 5)은 설 수 없는 면이다.
			do
				local cx, cz = base.Position.X, base.Position.Z
				local STEP_GAP = 4 -- 2단: 1단 면과 수평으로 이만큼 안의 면만 본다(점프 중 붙을 수 있는 틈의 보수 값)
				local function box(d)
					local c = d.CFrame
					local ex, ey, ez = d.Size.X / 2, d.Size.Y / 2, d.Size.Z / 2
					local hx = math.abs(c.RightVector.X) * ex + math.abs(c.UpVector.X) * ey + math.abs(c.LookVector.X) * ez
					local hy = math.abs(c.RightVector.Y) * ex + math.abs(c.UpVector.Y) * ey + math.abs(c.LookVector.Y) * ez
					local hz = math.abs(c.RightVector.Z) * ex + math.abs(c.UpVector.Z) * ey + math.abs(c.LookVector.Z) * ez
					return { x0 = c.X - hx, x1 = c.X + hx, z0 = c.Z - hz, z1 = c.Z + hz, top = c.Y + hy, bot = c.Y - hy, name = (d.Parent and d.Parent.Name or "?") .. "/" .. d.Name }
				end
				local covers, cand = {}, {}
				for _, d in ipairs(zone1:GetDescendants()) do
					if d:IsA("BasePart") and d.CanCollide then
						if CollectionService:HasTag(d, "BarrierOnly") then
							covers[#covers + 1] = box(d)
						elseif not d:IsDescendantOf(boothM) then
							cand[#cand + 1] = box(d)
						end
					end
				end
				local function covered(a)
					for _, b in ipairs(covers) do
						if b.x0 <= a.x0 + 1e-3 and b.x1 >= a.x1 - 1e-3 and b.z0 <= a.z0 + 1e-3 and b.z1 >= a.z1 - 1e-3 and b.bot <= a.top + 0.05 and b.top >= a.top + 5 then
							return true
						end
					end
					return false
				end
				local function gap(a, b) -- 두 상자 사이 수평 거리(겹치면 0)
					local dx = math.max(a.x0 - b.x1, b.x0 - a.x1, 0)
					local dz = math.max(a.z0 - b.z1, b.z0 - a.z1, 0)
					return math.sqrt(dx * dx + dz * dz)
				end
				local function nearKiosk(a)
					local dx = math.max(a.x0 - cx, cx - a.x1, 0)
					local dz = math.max(a.z0 - cz, cz - a.z1, 0)
					return math.sqrt(dx * dx + dz * dz) <= NEAR_R
				end
				local sTop, sName, step1 = -math.huge, "없음", {}
				for _, a in ipairs(cand) do
					if a.top <= FLOOR_TOP + JUMP_RISE and not covered(a) then
						step1[#step1 + 1] = a
						if nearKiosk(a) and a.top > sTop then
							sTop, sName = a.top, a.name .. "(1단)"
						end
					end
				end
				for _, b in ipairs(cand) do
					if nearKiosk(b) and b.top > sTop and not covered(b) then
						for _, a in ipairs(step1) do
							if b.top <= a.top + JUMP_RISE and gap(a, b) <= STEP_GAP then
								sTop, sName = b.top, b.name .. "(2단: " .. a.name .. " 위에서)"
								break
							end
						end
					end
				end
				local need = sTop + JUMP_RISE + WALL_MARGIN
				if wallTop + 1e-6 < need then kbad[#kbad + 1] = string.format("벽 윗면 %.2f < 설 수 있는 가까운 최고 면 %.2f + %.1f + %d = %.2f", wallTop, sTop, JUMP_RISE, WALL_MARGIN, need) end
				standTxt = string.format("벽 윗면 %.2f >= 설 수 있는 가까운 최고 면 %.2f(%s) + %.1f + %d = %.2f", wallTop, sTop, sName, JUMP_RISE, WALL_MARGIN, need)
			end
			if rLid > 3.14 + 0.45 or rLid < 2.69 / math.cos(math.rad(22.5)) then kbad[#kbad + 1] = string.format("뚜껑 반지름 %.2f (벽 바깥 면 3.59 이하, 속 빈 팔각 바깥 꼭짓점 2.91 이상이어야 한다)", rLid) end
			if headTop >= lid.Position.Y - lid.Size.X / 2 then kbad[#kbad + 1] = string.format("상인 머리 %.2f 가 뚜껑 아래 %.2f 이상", headTop, lid.Position.Y - lid.Size.X / 2) end
			lidTxt = string.format("윗면 %.2f, 뚜껑 반지름 %.2f, 상인 머리 %.2f < 뚜껑 아래 %.2f", lidTop, rLid, headTop, lid.Position.Y - lid.Size.X / 2)
		end
		if minOv < 0.04 or maxOv > 0.1 then kbad[#kbad + 1] = string.format("벽과 카운터 겹침 %.2f~%.2f (0.04~0.1이어야 틈이 없다)", minOv, maxOv) end
	end
	check("키오스크 투명 벽: Booth 안 Barrier_ 9개(벽 8 + 뚜껑 1), 규칙 값(BarrierOnly 하나만·Anchored·CanCollide·CanQuery/CanTouch/CastShadow 끔·투명 1), 카운터 위 같은 자리·방향, 뚜껑이 벽 안쪽을 덮음, 뚜껑 윗면 = Roof1 윗면 8.15 <= 벽 윗면 - 4, 벽 윗면 >= 가까운 설 수 있는 최고 면(두 단, 막이가 덮은 면은 뺀다) + 8.8 + 2(W3-51·W4-78)",
		boothM ~= nil and nBar == 9 and nWall == 8 and #kbad == 0, string.format("Barrier_ %d (벽 %d), 벽 아래가 카운터 윗면보다 %.2f~%.2f 아래, %s, %s%s", nBar, nWall, minOv, maxOv, lidTxt, standTxt, #kbad > 0 and (" 위반: " .. table.concat(kbad, "; ")) or ""))
	-- 게이트 탑 막이(W4-56): Plaza.Gate 안 Barrier_Tower 하나. 규칙 값은 위 ruleOk, 가로세로 자리·크기는 Tower_Base 와 같고(아치 아래 길을 줄이지 않는다),
	--   아랫면 = Tower_Base 윗면(틈 0), 윗면 >= Tower_Roof 윗면이라 받침·몸통 위 어디에도 서지 못한다
	local gateM = plaza:FindFirstChild("Gate")
	local nTagged, nBadLoc, nGate = 0, 0, 0
	for _, inst in ipairs(CollectionService:GetTagged("BarrierOnly")) do
		if inst:IsDescendantOf(workspace) then
			nTagged += 1
			if gateM and inst:IsDescendantOf(gateM) then
				nGate += 1
			elseif not ((barriers and inst:IsDescendantOf(barriers)) or (kioskF and inst:IsDescendantOf(kioskF))) then
				nBadLoc += 1
			end
		end
	end
	local towerOk, towerTxt = false, "Barrier_Tower·Tower_Base·Tower_Roof 중 없는 것"
	do
		local tw = gateM and gateM:FindFirstChild("Barrier_Tower")
		local tb = gateM and gateM:FindFirstChild("Tower_Base")
		local tr = gateM and gateM:FindFirstChild("Tower_Roof")
		if tw and tb and tr and tw:IsA("Part") and tw.Shape == Enum.PartType.Block then
			local twBot, twTop = tw.Position.Y - tw.Size.Y / 2, tw.Position.Y + tw.Size.Y / 2
			local baseTop, roofTop = tb.Position.Y + tb.Size.Y / 2, tr.Position.Y + tr.Size.Y / 2
			towerOk = ruleOk(tw) and tw.CFrame.RightVector:Dot(Vector3.xAxis) > 0.99999 and tw.CFrame.UpVector:Dot(Vector3.yAxis) > 0.99999
				and math.abs(tw.Position.X - tb.Position.X) < 1e-3 and math.abs(tw.Position.Z - tb.Position.Z) < 1e-3
				and math.abs(tw.Size.X - tb.Size.X) < 1e-3 and math.abs(tw.Size.Z - tb.Size.Z) < 1e-3
				and math.abs(twBot - baseTop) < 1e-3 and twTop >= roofTop - 1e-3
			towerTxt = string.format("Barrier_Tower y %.2f~%.2f(받침 윗면 %.2f, 지붕 윗면 %.2f), 가로세로 %.1fx%.1f(받침 %.1fx%.1f)%s",
				twBot, twTop, baseTop, roofTop, tw.Size.X, tw.Size.Z, tb.Size.X, tb.Size.Z, ruleOk(tw) and "" or ", 규칙 값 다름")
		end
	end
	local expBarrier = (BUILD_CONSTRUCTION_FENCE and 2 or 0) + 9 + 1
	check("BarrierOnly 위치 규칙: Workspace 안 태그는 Zone1.Cliffs.Barriers(울타리 뒤 2)·Zone1.Plaza.Kiosk(키오스크 9)·Zone1.Plaza.Gate(게이트 탑 막이 1) 아래에만 있다(계획 3장 태그 표). 탑 막이는 규칙 값이 같고 받침 자리를 받침 윗면부터 지붕 윗면까지 덮는다(W4-56)",
		nTagged == expBarrier and nBadLoc == 0 and nGate == 1 and towerOk, string.format("태그 %d (기대 %d), 자리 밖 %d, 게이트 %d, %s", nTagged, expBarrier, nBadLoc, nGate, towerTxt))
end
check("SpawnLocation: 위치 (0,0.5,0)·크기 (12,1,12) 그대로, 색 Gold, 속성 Zone=1, Decal 0", sp ~= nil and near(sp.Position, V(0, 0.5, 0), 0.001) and sp.Size == V(12, 1, 12) and sp.Color == PAL.Gold and sp:GetAttribute("Zone") == 1 and sp:FindFirstChildOfClass("Decal") == nil, sp and tostring(sp.Position) or "없음")
check("Baseplate: Texture 0, 색 OuterGround, 위치·크기 그대로", bp ~= nil and bp:FindFirstChildOfClass("Texture") == nil and bp.Color == PAL.OuterGround and bp.Size == V(2048, 16, 2048) and near(bp.Position, V(0, -8, 0), 0.001), bp and "" or "없음")

-- 5) 계약: Anchored·CanQuery·충돌 태그, 외부 에셋, 스크립트 0 (루트가 nil 이면 공용 함수가 SKIP 을 돌려주므로 위 4)에서 이미 FAIL 로 적혔다)
local contractBad, nParts = assertContract(zone1)
local zdBad = assertContract(zdz)
local spBad = assertContract(sp)
local bpBad = assertContract(bp)
check("계약(Anchored, 충돌 파트 CanQuery true + Ground/Cliff/Structure 태그, BarrierOnly 하나만, 장식 CanQuery false) Zone1", #contractBad == 0, string.format("검사 %d 파트, 위반 %d %s", nParts, #contractBad, contractBad[1] or ""))
check("계약 ZoneData.Zone1 (전부 충돌·질의·접촉 끔)", #zdBad == 0, zdBad[1] or "")
check("계약 SpawnLocation·Baseplate (Anchored, CanQuery)", sp ~= nil and bp ~= nil and #spBad == 0 and #bpBad == 0, (spBad[1] or "") .. (bpBad[1] or ""))
local extBad, extN = assertNoExternalAssets(zone1, { allow = { "Attachment" } }) -- Z5b 상자의 PromptAttachment 만 허용(개수·이름은 13절 ②가 본다)
local extBadZd, extNZd = assertNoExternalAssets(zdz)
check("무료 모델·외부 에셋(허용 클래스 밖, 속성 TextureId·Texture·Image·MeshId·SoundId 의 rbxassetid)·MeshPart·Union·Texture·Sound·Script 0 (SB-EV-04)", #extBad == 0 and #extBadZd == 0,
	string.format("검사 %d + %d 인스턴스, 위반 %d %s", extN, extNZd, #extBad + #extBadZd, extBad[1] or extBadZd[1] or ""))
local scripts = 0
for _, root in ipairs({ zone1, zdz }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") then scripts += 1 end
	end
end
check("스크립트·Sound 0 (Zone1, ZoneData.Zone1)", scripts == 0, tostring(scripts))

-- 6) 예산 (레벨 디자인 §6.1). 'Zone1 정적 렌더 합계' = Workspace.Zone1 아래 투명하지 않은 BasePart 수(광석은 서버가 Workspace.Nodes 에 만들므로 뺀다).
--    목표 1,300(넘으면 WARN)과 한도 1,800(넘으면 FAIL)을 따로 판정한다. 이 키트(T05) 몫은 INFO 로 따로 적는다
local render, kitRender, hiddenN, neon, guis, highlights = 0, 0, 0, 0, 0, 0
local kitFolders = { ground, cliffs, plaza, temp, spawnsF }
local transBad = {}
for _, d in ipairs(zone1:GetDescendants()) do
	if d:IsA("BasePart") then
		if d.Transparency >= 1 then
			hiddenN += 1
		else
			render += 1
			for _, f in ipairs(kitFolders) do
				if d:IsDescendantOf(f) then
					kitRender += 1
					break
				end
			end
		end
		if d.Material == Enum.Material.Neon then neon += 1 end
		if d.Transparency > 0 and not (d:IsDescendantOf(spawnsF) or CollectionService:HasTag(d, "BarrierOnly") or d.Name == "Face" or d.Name == "Fog") then transBad[#transBad + 1] = d.Name end
	elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
		guis += 1
	elseif d:IsA("Highlight") then
		highlights += 1
	end
end
warnCheck("Zone1 정적 렌더 합계 <= 목표 1,300 (넘으면 WARN)", render <= 1300, string.format("%d (목표 1,300)", render))
check("Zone1 정적 렌더 합계 <= 한도 1,800 (넘으면 FAIL)", render <= 1800, string.format("%d (한도 1,800)", render))
info("Zone1 정적 렌더 합계 중 이 키트(T05) 몫", string.format("%d (Ground·Cliffs·Plaza·TempPhase1·OreSpawns). 나머지 %d는 다른 작업(랜드마크·소품 등)", kitRender, render - kitRender))
check("투명 예외는 Face·Fog 뿐(마커·OreSpawn·BarrierOnly 제외)", #transBad == 0, transBad[1] or "")
local expHL = 1 + (BUILD_SHOP_STALL and 1 or 0)
check("Neon <= 120 / 정적 SurfaceGui <= 12 / Highlight 기대 개수(상인 1 + 가판 Keeper 1, BUILD_SHOP_STALL 에 따름)", neon <= 120 and guis <= 12 and highlights == expHL, string.format("Neon %d, SurfaceGui %d, Highlight %d (기대 %d)", neon, guis, highlights, expHL))
info("부품 수", string.format("Zone1 렌더 %d + 투명 마커·벽 %d (Ground %d, Cliffs %d, Plaza %d, TempPhase1 %d, OreSpawns %d), ZoneData %d",
	render, hiddenN, #ground:GetDescendants(), #cliffs:GetDescendants(), #plaza:GetDescendants(), #temp:GetDescendants(), #spawnsF:GetDescendants(), #zdz:GetDescendants()))

-- 7) 스트리밍 값 (Q18, 2장)
check("스트리밍: Enabled true, IntegrityMode MinimumRadiusPause, MinRadius 64, TargetRadius 1024",
	workspace.StreamingEnabled == true and workspace.StreamingIntegrityMode == Enum.StreamingIntegrityMode.MinimumRadiusPause and workspace.StreamingMinRadius == 64 and workspace.StreamingTargetRadius == 1024,
	string.format("%s %s %d %d", tostring(workspace.StreamingEnabled), workspace.StreamingIntegrityMode.Name, workspace.StreamingMinRadius, workspace.StreamingTargetRadius))

-- 8) 상인에서의 거리 (입구 평균 49.17 ±1.5, 가장 가까운 노드 >= 25)
local merchantXZ = merchantModel and xz(merchantModel:GetPivot().Position) or Vector2.new(0, -38)
local sum, cnt, nearest = { Entrance = 0, Mid = 0, Deep = 0 }, { Entrance = 0, Mid = 0, Deep = 0 }, math.huge
for _, inst in ipairs(activeSpawns) do
	local d = (xz(inst.Position) - merchantXZ).Magnitude
	local b = inst:GetAttribute("Band")
	if sum[b] then sum[b] += d cnt[b] += 1 end
	nearest = math.min(nearest, d)
end
local mean = {}
for b, c in pairs(cnt) do mean[b] = c > 0 and sum[b] / c or 0 end
check("입구 평균 직선거리 49.17 ±1.5 (활성 노드, 입구는 걷는 거리와 같다)", RESERVE_E07_E10 and math.abs(mean.Entrance - 49.17) <= 1.5 or (not RESERVE_E07_E10 and math.abs(mean.Entrance - 50.46) <= 1.5), string.format("%.2f", mean.Entrance))
check("중층 평균 직선거리 125.1 ±4, 심층 230.3 ±7", math.abs(mean.Mid - 125.1) <= 4 and math.abs(mean.Deep - 230.3) <= 7, string.format("중층 %.1f, 심층 %.1f", mean.Mid, mean.Deep))
check("상인에서 가장 가까운 활성 노드 >= 25 (UI 요청)", nearest >= 25, string.format("%.2f", nearest))

-- 9) 구조 지점 (4.7, PF-52)
local rescueF = zdz:FindFirstChild("Rescue")
local playArea = zdz:FindFirstChild("PlayArea")
if not playArea then
	check("ZoneData.Zone1.PlayArea 있음", false, "")
	return table.concat(rows, "\n") .. "\nFAIL PlayArea 가 없어 나머지 검사를 건너뛴다"
end
local rescue = rescueF and rescueF:GetChildren() or {}
local roadN, edgeN = 0, 0
for _, r in ipairs(rescue) do
	if string.sub(r.Name, -5) == "_Edge" then edgeN += 1 else roadN += 1 end
end
local expEdge = 0
for _, pt in ipairs(LAYOUT.Patches) do
	if not (RESERVE_E07_E10 and LAYOUT.Reserve[pt[1]] == true) then expEdge += 1 end
end
check("구조 지점 = 길 위 약 20개 + 패치 가장자리 (활성 패치마다 1개)", roadN >= 18 and roadN <= 23 and edgeN == expEdge, string.format("길 위 %d, 가장자리 %d (기대 %d), 합계 %d", roadN, edgeN, expEdge, #rescue))
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = mapRoots()
local cliffParams = OverlapParams.new()
cliffParams.FilterType = Enum.RaycastFilterType.Include
cliffParams.FilterDescendantsInstances = { cliffs:FindFirstChild("Colliders") }
local allSpawnXZ = {}
for _, d in ipairs(spawnsF:GetDescendants()) do
	if d:IsA("BasePart") then allSpawnXZ[#allSpawnXZ + 1] = xz(d.Position) end
end
local bad = { outside = 0, ground = 0, merchant = 0, node = 0, cliff = 0, attr = 0, tag = 0 }
local minNode, minMerchant = math.huge, math.huge
for _, r in ipairs(rescue) do
	local pos = r.Position
	local rel = playArea.CFrame:PointToObjectSpace(pos)
	if math.abs(rel.X) > playArea.Size.X / 2 or math.abs(rel.Y) > playArea.Size.Y / 2 or math.abs(rel.Z) > playArea.Size.Z / 2 then bad.outside += 1 end
	local hit = workspace:Raycast(pos + V(0, 3, 0), V(0, -6, 0), rp)
	if not (hit and CollectionService:HasTag(hit.Instance, "Ground")) then bad.ground += 1 end
	local dm = (xz(pos) - merchantXZ).Magnitude
	minMerchant = math.min(minMerchant, dm)
	if dm <= 20 then bad.merchant += 1 end
	local dn = math.huge
	for _, q in ipairs(allSpawnXZ) do dn = math.min(dn, (xz(pos) - q).Magnitude) end
	minNode = math.min(minNode, dn)
	if dn < 3 then bad.node += 1 end
	if #workspace:GetPartBoundsInRadius(V(pos.X, 5, pos.Z), 3, cliffParams) > 0 then bad.cliff += 1 end
	if r:GetAttribute("Zone") ~= 1 then bad.attr += 1 end
	if #CollectionService:GetTags(r) > 0 then bad.tag += 1 end
end
check("구조 지점: 모두 PlayArea 안·지면 광선 통과(첫 맞은 것이 태그 Ground)·상인 20 밖·노드 3 이상·절벽 3 이상·속성 Zone=1·태그 없음",
	bad.outside == 0 and bad.ground == 0 and bad.merchant == 0 and bad.node == 0 and bad.cliff == 0 and bad.attr == 0 and bad.tag == 0,
	string.format("PlayArea 밖 %d, 지면 광선 실패 %d, 상인 20 안 %d (최소 %.1f), 노드 3 안 %d (최소 %.2f), 절벽 3 안 %d, 속성 %d, 태그 %d", bad.outside, bad.ground, bad.merchant, minMerchant, bad.node, minNode, bad.cliff, bad.attr, bad.tag))
local zeroNodes, hist, sumCov = 0, {}, 0
for _, inst in ipairs(activeSpawns) do
	local c = 0
	for _, r in ipairs(rescue) do
		if (xz(inst.Position) - xz(r.Position)).Magnitude <= 30 then c += 1 end
	end
	if c == 0 then zeroNodes += 1 end
	local k = math.min(c, 5)
	hist[k] = (hist[k] or 0) + 1
	sumCov += c
end
check("구조 지점 덮개: 활성 OreSpawn 모두 반경 30 안에 1개 이상 (0인 노드 0개, PF-52)", zeroNodes == 0, string.format("0인 노드 %d개, 평균 %.1f개", zeroNodes, #activeSpawns > 0 and sumCov / #activeSpawns or 0))
info("구조 지점 덮개 표", string.format("반경 30 안 구조 지점 수별 노드 수: 0개 %d / 1개 %d / 2개 %d / 3개 %d / 4개 %d / 5개 이상 %d", hist[0] or 0, hist[1] or 0, hist[2] or 0, hist[3] or 0, hist[4] or 0, hist[5] or 0))

-- 10) 광선 격자 (4.4 BootCheck 와 같은 규칙, SB-MV-15 ③). 대상에 Baseplate 가 들어 있어 지면이 비어도 Baseplate 가 맞는다 -> 지면 구멍은 아래 10b 가 잡는다
local holes, total, firstHoles, byTag = rayGrid(DEADLINE)
local tagInfo = {}
for k, v in pairs(byTag or {}) do tagInfo[#tagInfo + 1] = k .. "=" .. v end
table.sort(tagInfo)
check("rayGrid(BootCheck 규칙): PlayArea 2스터드 격자 맞은 것 없는 지점 0", holes == 0, string.format("점 %d, 구멍 %d %s, 첫 맞은 파트 태그 %s", total or 0, holes or -1, table.concat(firstHoles or {}, ""), table.concat(tagInfo, " ")))

-- 10b) 지면 광선 격자, Baseplate 제외 (W1-58). 걷는 폴리곤(LAYOUT.Polygon) 안의 2스터드 격자 점마다 PlayArea 윗면에서 아래로 쏜다.
--      대상은 Zone1 아래 태그 Ground 파트(슬랩·문턱·광장 바닥)와 SpawnLocation 뿐이다(Baseplate·절벽·구조물 제외). 맞은 것이 없으면 지면 구멍이다.
--      시간 상한: 아래 grid 는 맨 위 DEADLINE 하나를 쓴다(기본 1번, ARGS.control 이면 대조 시험 2번 더. 위 rayGrid 와 합쳐서 그 마감을 못 넘는다).
do
	local c, s = playArea.Position, playArea.Size
	local top, h = c.Y + s.Y / 2, s.Y
	local x0, z0 = c.X - s.X / 2, c.Z - s.Z / 2
	local nx, nz = math.floor(s.X / 2), math.floor(s.Z / 2)
	local walk = {}
	for _, inst in ipairs(CollectionService:GetTagged("Ground")) do
		if inst:IsA("BasePart") and inst:IsDescendantOf(zone1) then walk[#walk + 1] = inst end
	end
	local nGround = #walk
	if sp then walk[#walk + 1] = sp end
	local function grid(list)
		local gp = RaycastParams.new()
		gp.FilterType = Enum.RaycastFilterType.Include
		gp.FilterDescendantsInstances = list
		local n, miss, firstMiss, by, minY, maxY = 0, 0, {}, {}, math.huge, -math.huge
		for iz = 0, nz do
			if os.clock() > DEADLINE then error("watchdog: groundGrid") end
			for ix = 0, nx do
				local x, z = x0 + ix * 2, z0 + iz * 2
				if inPoly(LAYOUT.Polygon, x, z) then
					n += 1
					local hit = workspace:Raycast(Vector3.new(x, top, z), Vector3.new(0, -h, 0), gp)
					if not hit then
						miss += 1
						if #firstMiss < 5 then firstMiss[#firstMiss + 1] = string.format("(%.0f,%.0f)", x, z) end
					else
						local inst = hit.Instance
						local key = inst == sp and "SpawnLocation" or (inst.Parent and inst.Parent.Name or "?")
						by[key] = (by[key] or 0) + 1
						minY, maxY = math.min(minY, hit.Position.Y), math.max(maxY, hit.Position.Y)
					end
				end
			end
			if iz % 20 == 19 then task.wait() end
		end
		return n, miss, firstMiss, by, minY, maxY
	end
	local n, miss, firstMiss, by, minY, maxY = grid(walk)
	local byInfo = {}
	for k, v in pairs(by) do byInfo[#byInfo + 1] = k .. "=" .. v end
	table.sort(byInfo)
	check("지면 광선 격자(Baseplate 제외): 걷는 폴리곤 안 2스터드 격자 점이 모두 Zone1 Ground 파트·SpawnLocation 에 맞는다(구멍 0)", n > 0 and miss == 0,
		string.format("점 %d, 구멍 %d %s, 맞은 곳 %s, 높이 %.2f~%.2f, 대상 Ground 파트 %d + SpawnLocation", n, miss, table.concat(firstMiss, ""), table.concat(byInfo, " "), minY, maxY, nGround))
	if ARGS.control then
		-- 대조 시험(맵은 바꾸지 않는다): 슬랩 G2_Lime 을 대상에서 빼서 가상 구멍을 만든다. Baseplate 를 넣으면(BootCheck 규칙) 구멍이 가려진다
		local slabsF = ground:FindFirstChild("Slabs")
		local slabG2 = slabsF and slabsF:FindFirstChild("G2_Lime")
		if slabG2 then
			local without, withBp = {}, {}
			for _, inst in ipairs(walk) do
				if inst ~= slabG2 then
					without[#without + 1] = inst
					withBp[#withBp + 1] = inst
				end
			end
			if bp then withBp[#withBp + 1] = bp end
			local _, missA = grid(without)
			local _, missB = grid(withBp)
			check("지면 격자 대조 시험(가상 구멍: G2_Lime 슬랩을 대상에서 뺌, 맵은 그대로)", missA > 0 and missB == 0, string.format("Baseplate 제외 격자는 구멍 %d점을 잡고, Baseplate 를 넣으면(BootCheck 규칙) %d점(가려짐)", missA, missB))
		else
			skipCheck("지면 격자 대조 시험", "Ground.Slabs.G2_Lime 이 없다")
		end
	end
end

-- 11) 키트 폴더 구조 (이름 중복 없음)
local dup = 0
for _, d in ipairs(zone1:GetDescendants()) do
	local seen = {}
	for _, c in ipairs(d:GetChildren()) do
		if seen[c.Name] then dup += 1 end
		seen[c.Name] = true
	end
end
check("같은 부모 아래 이름 중복 0 (Zone1)", dup == 0, tostring(dup))

-- 12) 광석 템플릿·곡괭이 Tool (레벨 디자인 §6.4 '템플릿'·'Tool' 행, 계획 4.7). T08 뒤에 의미가 있다: 폴더가 없거나 비어 있으면 SKIP(T08 전)
do
	local assetsS = ServerStorage:FindFirstChild("Assets")
	local oresF = ARGS.oresRoot or (assetsS and assetsS:FindFirstChild("Ores"))
	if not oresF or #oresF:GetChildren() == 0 then
		skipCheck("광석 템플릿 9개 (ServerStorage.Assets.Ores)", oresF and "폴더가 비어 있다(T08 전)" or "폴더가 없다(T08 전)")
	else
		local badT, foundT = {}, 0
		for _, oreId in ipairs({ "Stone", "Coal", "Copper" }) do
			for v = 1, 3 do
				local nm = string.format("Ore_%s_V%d", oreId, v)
				local m = oresF:FindFirstChild(nm)
				if not (m and m:IsA("Model")) then
					badT[#badT + 1] = nm .. " 없음(Model 아님)"
				else
					foundT += 1
					if not (m.PrimaryPart and m.PrimaryPart.Name == "Base") then badT[#badT + 1] = nm .. " PrimaryPart 가 Base 아님" end
					if type(m:GetAttribute("Width")) ~= "number" or type(m:GetAttribute("HalfHeight")) ~= "number" then badT[#badT + 1] = nm .. " Width·HalfHeight 속성(숫자) 없음" end
					if m.ModelStreamingMode ~= Enum.ModelStreamingMode.Atomic then badT[#badT + 1] = nm .. " Atomic 아님" end
					for _, d in ipairs(m:GetDescendants()) do
						if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Highlight") then
							badT[#badT + 1] = nm .. " 에 금지 클래스 " .. d.ClassName
							break
						end
					end
				end
			end
		end
		check("광석 템플릿 9개: Ore_<Stone|Coal|Copper>_V1~3 Model, PrimaryPart = Base, 속성 Width·HalfHeight(숫자), Atomic, 스크립트·Sound·Highlight 0", #badT == 0,
			string.format("템플릿 %d/9 %s", foundT, table.concat(badT, "; ", 1, math.min(#badT, 3))))
	end
	local repA = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local pickF = ARGS.pickaxesRoot or (repA and repA:FindFirstChild("Pickaxes"))
	if not pickF or #pickF:GetChildren() == 0 then
		skipCheck("곡괭이 Tool 2개 (ReplicatedStorage.Assets.Pickaxes)", pickF and "폴더가 비어 있다(T08 전)" or "폴더가 없다(T08 전)")
	else
		local badP, foundP = {}, 0
		for _, nm in ipairs({ "Pickaxe_01", "Pickaxe_02" }) do
			local t = pickF:FindFirstChild(nm)
			if not (t and t:IsA("Tool")) then
				badP[#badP + 1] = nm .. " 없음(Tool 아님)"
			else
				foundP += 1
				local handle = t:FindFirstChild("Handle")
				local nPartsT, nMassless = 0, 0
				for _, d in ipairs(t:GetDescendants()) do
					if d:IsA("BasePart") then
						nPartsT += 1
						if d.Massless then nMassless += 1 end
					end
				end
				if not (handle and handle:IsA("BasePart")) then badP[#badP + 1] = nm .. " Handle 없음" end
				if nPartsT ~= 13 then badP[#badP + 1] = string.format("%s 부품 %d (기대 13)", nm, nPartsT) end
				if nMassless ~= nPartsT then badP[#badP + 1] = string.format("%s Massless 아닌 부품 %d", nm, nPartsT - nMassless) end
			end
		end
		check("곡괭이 Tool 2개: Pickaxe_01·02 (Tool), Handle, 부품 13, 모든 부품 Massless", #badP == 0, string.format("Tool %d/2 %s", foundP, table.concat(badP, "; ", 1, math.min(#badP, 3))))
	end
end

-- 13) 숨은 상자 키트(Z5b, 웨이브 3, 레벨 디자인 부록 zone1-level-design-z5.md). Workspace.Zone1.Secrets 가 없으면 네 행 모두 SKIP(45_secrets 전).
--     기존 '계약'(5)·'외부 에셋'(5)·'정적 렌더'(6)·'이름 중복'(11) 행은 Secrets 를 자동으로 포함한다. 구조 지점 지면 광선(9)은 상자·턱이 구조 지점을 덮지 않는지 같이 본다.
do
	local TITLE1 = "숨은 상자(Z5b) ①: 상자 4개의 이름·태그 Cache·속성 CacheId(= 이름)·PrimaryPart Chest·Atomic·GetPivot = Chest 중심, Lid Model 1개(피벗 = 뒤쪽 경첩, -105도로 열면 앞쪽이 올라감), Glint1·2(Neon 0.6, 뚜껑 중심 + (0,3,0)·(0.5,3.8,0)), Deco 번호 연속, PromptAttachment(Chest 아래, 뚜껑 중심 + 1.5)"
	local TITLE2 = "숨은 상자(Z5b) ②: ProximityPrompt·스크립트·Sound 0, Attachment 는 PromptAttachment 4개뿐, 장식 부품(상자·Glint·Deco·바위)은 Anchored·충돌·질의·접촉·그림자 끔·태그 없음·투명 0, 부품 45~55, 바위 폴더 4개(각 1~2개)"
	local TITLE3 = "숨은 상자(Z5b) ③: 상자 4개의 노드(예비 포함 208) 수평 거리 >= 8·길 중심선(LAYOUT.Road) 수평 거리 >= 12, 상자·디딤돌 중심 3차원 반경 3 안에 T09 소품·랜드마크 파트 0(첨탑 앞 광장 Outer·Inner 제외)"
	local TITLE4 = "숨은 상자(Z5b) ④: NorthEastLedge 턱 윗면 5.0·상자 바닥 = 턱 윗면·디딤돌 4개(이름이 Step 으로 시작)·윗면 높이 사슬(지면 0.4 → Step1 → … → Step4 → 턱) 한 칸 3 이하·태그 Ground 하나·CanCollide·CanQuery·Anchored"
	local secretsF = zone1:FindFirstChild("Secrets")
	local CACHE_IDS = { "OakBack", "NorthEastLedge", "MidWestShoulder", "SpireBack" }
	if not secretsF then
		for _, t in ipairs({ TITLE1, TITLE2, TITLE3, TITLE4 }) do skipCheck(t, "Workspace.Zone1.Secrets 가 없다(45_secrets 전)") end
	else
		local found, nModels = {}, 0
		for _, m in ipairs(secretsF:GetChildren()) do
			if m:IsA("Model") then
				found[m.Name] = m
				nModels += 1
			end
		end
		local stepsF = secretsF:FindFirstChild("NorthEastLedge_Steps")
		-- ① 상자 구조
		local bad1 = {}
		if nModels ~= 4 then bad1[#bad1 + 1] = "Secrets 바로 아래 Model " .. nModels .. "개(기대 4)" end
		if countTag("Cache", workspace) ~= 4 then bad1[#bad1 + 1] = "Workspace 안 태그 Cache " .. countTag("Cache", workspace) .. "개(기대 4)" end
		local openTxt = {}
		for _, id in ipairs(CACHE_IDS) do
			local m = found[id]
			if not m then
				bad1[#bad1 + 1] = id .. " Model 없음"
			else
				local chest, lid = m:FindFirstChild("Chest"), m:FindFirstChild("Lid")
				if not (CollectionService:HasTag(m, "Cache") and type(m:GetAttribute("CacheId")) == "string" and m:GetAttribute("CacheId") == id) then bad1[#bad1 + 1] = id .. " 태그 Cache·속성 CacheId(문자열, 이름과 같게)" end
				if m.ModelStreamingMode ~= Enum.ModelStreamingMode.Atomic then bad1[#bad1 + 1] = id .. " Atomic 아님" end
				if not (chest and chest:IsA("BasePart") and m.PrimaryPart == chest) then
					bad1[#bad1 + 1] = id .. " PrimaryPart 가 Chest 아님"
				elseif chest.PivotOffset ~= CFrame.new() or (m:GetPivot().Position - chest.Position).Magnitude > 0.01 then
					bad1[#bad1 + 1] = id .. " GetPivot 이 Chest 중심이 아님"
				end
				local lidN = 0
				for _, c in ipairs(m:GetChildren()) do
					if c.Name == "Lid" then lidN += 1 end
				end
				if not (lid and lid:IsA("Model") and lidN == 1) then
					bad1[#bad1 + 1] = id .. " Lid Model 이 1개가 아님"
				elseif chest and chest:IsA("BasePart") then
					local lcf = lid:GetBoundingBox()
					local lc = lcf.Position
					local pv = lid:GetPivot()
					local lp = chest.CFrame:PointToObjectSpace(pv.Position)
					local sameDir = pv.RightVector:Dot(chest.CFrame.RightVector) > 0.9999 and pv.UpVector:Dot(chest.CFrame.UpVector) > 0.9999 and pv.LookVector:Dot(chest.CFrame.LookVector) > 0.9999
					-- 피벗 = 뒤쪽 경첩 선의 중앙: Chest 로컬에서 x 0, y = 몸통 윗면, z = 몸통 뒷면(앞 = +Z). 방향은 Chest 와 같다
					if not (math.abs(lp.X) < 0.05 and math.abs(lp.Y - chest.Size.Y / 2) < 0.05 and math.abs(lp.Z + chest.Size.Z / 2) < 0.05 and sameDir) then
						bad1[#bad1 + 1] = string.format("%s Lid 피벗이 뒤쪽 경첩이 아님(Chest 로컬 %.2f, %.2f, %.2f, 방향 %s)", id, lp.X, lp.Y, lp.Z, tostring(sameDir))
					end
					-- 열기: 피벗 X축으로 -105도 돌리면 뚜껑 가운데가 올라가고(앞쪽이 열린다) 뚜껑은 경첩의 앞(+Z)에 있어야 한다
					local lcLocal = pv:PointToObjectSpace(lc)
					local c1 = (pv * CFrame.Angles(math.rad(-105), 0, 0)):PointToWorldSpace(lcLocal)
					if not (lcLocal.Z > 0 and c1.Y > lc.Y + 0.2) then bad1[#bad1 + 1] = id .. " 뚜껑을 -105도 돌려도 앞쪽이 올라가지 않음" end
					openTxt[#openTxt + 1] = string.format("%.2f", c1.Y - lc.Y)
					for k, off in ipairs({ V(0, 3.0, 0), V(0.5, 3.8, 0) }) do
						local g = m:FindFirstChild("Glint" .. k)
						if not (g and g:IsA("BasePart") and g.Material == Enum.Material.Neon and (g.Size - V(0.6, 0.6, 0.6)).Magnitude < 0.001 and (g.Position - (lc + off)).Magnitude <= 0.05) then
							bad1[#bad1 + 1] = id .. " Glint" .. k .. "(Neon 0.6, 뚜껑 중심 + " .. tostring(off) .. ")"
						end
					end
					local atts = {}
					for _, d in ipairs(m:GetDescendants()) do
						if d:IsA("Attachment") then atts[#atts + 1] = d end
					end
					local att = chest:FindFirstChild("PromptAttachment")
					if not (#atts == 1 and att and att.ClassName == "Attachment" and att.Parent == chest and (att.WorldPosition - (lc + V(0, 1.5, 0))).Magnitude <= 0.05) then
						bad1[#bad1 + 1] = id .. " PromptAttachment(Chest 아래 1개, 뚜껑 중심 + 1.5, 허용 0.05)"
					end
				end
				local decoNums = {}
				for _, c in ipairs(m:GetChildren()) do
					local n = string.match(c.Name, "^Deco(%d+)$")
					if n then decoNums[#decoNums + 1] = tonumber(n) end
				end
				table.sort(decoNums)
				local seq = #decoNums > 0
				for i, n in ipairs(decoNums) do
					if n ~= i then seq = false end
				end
				if not seq then bad1[#bad1 + 1] = id .. " Deco 번호가 1부터 연속이 아님" end
			end
		end
		check(TITLE1, #bad1 == 0, string.format("상자 %d, 뚜껑 -105도 열면 가운데가 %s 올라감%s", nModels, table.concat(openTxt, "/"), #bad1 > 0 and (" 위반: " .. table.concat(bad1, "; ", 1, math.min(#bad1, 4))) or ""))
		-- ② 금지 클래스와 장식 규칙
		local bad2, nPrompt, nScr, nAtt, nParts = {}, 0, 0, 0, 0
		for _, d in ipairs(secretsF:GetDescendants()) do
			if d:IsA("ProximityPrompt") then nPrompt += 1 end
			if d:IsA("LuaSourceContainer") or d:IsA("Sound") then nScr += 1 end
			if d:IsA("Attachment") then
				nAtt += 1
				if not (d.Name == "PromptAttachment" and d.Parent and d.Parent.Name == "Chest") then bad2[#bad2 + 1] = d:GetFullName() .. " : PromptAttachment 가 아닌 Attachment" end
			end
			if d:IsA("BasePart") then
				nParts += 1
				local tags = CollectionService:GetTags(d)
				if stepsF and d:IsDescendantOf(stepsF) then
					if not (d.Anchored and d.CanCollide and d.CanQuery and not d.CanTouch and d.Transparency == 0 and #tags == 1 and tags[1] == "Ground") then bad2[#bad2 + 1] = d:GetFullName() .. " : 턱·디딤돌은 Anchored·CanCollide·CanQuery·태그 Ground 하나만" end
				elseif not (d.Anchored and not d.CanCollide and not d.CanQuery and not d.CanTouch and not d.CastShadow and d.Transparency == 0 and #tags == 0) then
					bad2[#bad2 + 1] = d:GetFullName() .. " : 장식은 Anchored·충돌·질의·접촉·그림자 끔·태그 없음·투명 0"
				end
			end
		end
		local rockN, rockBad = 0, 0
		for _, id in ipairs(CACHE_IDS) do
			local rf = secretsF:FindFirstChild(id .. "_Rocks")
			local n = 0
			if rf and rf:IsA("Folder") then
				for _, c in ipairs(rf:GetChildren()) do
					if c:IsA("BasePart") then n += 1 end
				end
			end
			rockN += n
			if not (rf and rf:IsA("Folder") and n >= 1 and n <= 2) then rockBad += 1 end
		end
		check(TITLE2, nPrompt == 0 and nScr == 0 and nAtt == 4 and #bad2 == 0 and nParts >= 45 and nParts <= 55 and rockBad == 0,
			string.format("ProximityPrompt %d, 스크립트·Sound %d, Attachment %d, 부품 %d(45~55), 바위 %d(폴더 이상 %d), Zone1 정적 렌더 합계 %d%s", nPrompt, nScr, nAtt, nParts, rockN, rockBad, render, #bad2 > 0 and (" 위반: " .. table.concat(bad2, "; ", 1, math.min(#bad2, 3))) or ""))
		-- ③ 거리: 노드·길은 수평(XZ), 소품·랜드마크는 3차원(회전한 경계 상자까지. 원기둥은 월드 경계 상자로 근사)
		local function reach(part, p)
			local c, sz = part.CFrame, part.Size
			local sh = part:IsA("Part") and part.Shape or nil
			if sh == Enum.PartType.Ball then return math.max((p - c.Position).Magnitude - sz.X / 2, 0) end
			if sh == Enum.PartType.Cylinder then
				local ax = c.RightVector
				local h, r = sz.X / 2, math.max(sz.Y, sz.Z) / 2
				local hx, hy, hz = math.abs(ax.X) * h + r * math.sqrt(math.max(1 - ax.X * ax.X, 0)), math.abs(ax.Y) * h + r * math.sqrt(math.max(1 - ax.Y * ax.Y, 0)), math.abs(ax.Z) * h + r * math.sqrt(math.max(1 - ax.Z * ax.Z, 0))
				return V(math.max(math.abs(p.X - c.X) - hx, 0), math.max(math.abs(p.Y - c.Y) - hy, 0), math.max(math.abs(p.Z - c.Z) - hz, 0)).Magnitude
			end
			local lp, hh = c:PointToObjectSpace(p), sz / 2
			return V(math.max(math.abs(lp.X) - hh.X, 0), math.max(math.abs(lp.Y) - hh.Y, 0), math.max(math.abs(lp.Z) - hh.Z, 0)).Magnitude
		end
		local function segDist(p, a, b)
			local ab = b - a
			local t = math.clamp((p - a):Dot(ab) / ab:Dot(ab), 0, 1)
			return (p - (a + ab * t)).Magnitude
		end
		local pool = {}
		for _, rootName in ipairs({ "Props", "Landmarks" }) do
			local r = zone1:FindFirstChild(rootName)
			if r then
				for _, d in ipairs(r:GetDescendants()) do
					if d:IsA("BasePart") and not (d.Parent and d.Parent.Name == "SpirePlaza" and (d.Name == "Outer" or d.Name == "Inner")) then pool[#pool + 1] = d end
				end
			end
		end
		local pts = {}
		for _, id in ipairs(CACHE_IDS) do
			local m = found[id]
			if m and m.PrimaryPart then pts[#pts + 1] = { name = id, pos = m.PrimaryPart.Position, chest = true } end
		end
		for i = 1, 4 do
			local st = stepsF and stepsF:FindFirstChild("Step" .. i)
			if st then pts[#pts + 1] = { name = "Step" .. i, pos = st.Position, chest = false } end
		end
		local minNode, minRoad, minProp, minPropName = math.huge, math.huge, math.huge, "-"
		local bad3 = {}
		for _, pt in ipairs(pts) do
			local pxz = xz(pt.pos)
			if pt.chest then
				local dn = math.huge
				for _, q in ipairs(allSpawnXZ) do dn = math.min(dn, (pxz - q).Magnitude) end
				local dr = math.huge
				for i = 1, #LAYOUT.Road - 1 do
					dr = math.min(dr, segDist(pxz, Vector2.new(LAYOUT.Road[i][1], LAYOUT.Road[i][2]), Vector2.new(LAYOUT.Road[i + 1][1], LAYOUT.Road[i + 1][2])))
				end
				minNode, minRoad = math.min(minNode, dn), math.min(minRoad, dr)
				if dn < 8 then bad3[#bad3 + 1] = string.format("%s 노드 %.1f < 8", pt.name, dn) end
				if dr < 12 then bad3[#bad3 + 1] = string.format("%s 길 %.1f < 12", pt.name, dr) end
			end
			for _, d in ipairs(pool) do
				local dd = reach(d, pt.pos)
				if dd < minProp then minProp, minPropName = dd, pt.name .. " ~ " .. d.Name end
				if dd < 3 then bad3[#bad3 + 1] = string.format("%s 반경 3 안에 %s (%.2f)", pt.name, d:GetFullName(), dd) end
			end
		end
		check(TITLE3, #pts == 8 and #bad3 == 0, string.format("노드 최소 %.1f(>= 8, 활성 %d + 예비 포함 %d개), 길 중심선 최소 %.1f(>= 12), 소품·랜드마크 3차원 최소 %.2f(>= 3, %s, 검사 부품 %d)%s", minNode, #activeSpawns, #allSpawnXZ, minRoad, minProp, minPropName, #pool, #bad3 > 0 and (" 위반: " .. table.concat(bad3, "; ", 1, math.min(#bad3, 3))) or ""))
		-- ④ NorthEastLedge: 턱 윗면 5.0, 디딤돌 4개, 윗면 높이 사슬
		local bad4 = {}
		local ledge = stepsF and stepsF:FindFirstChild("Ledge")
		local stepParts = {}
		for _, c in ipairs(stepsF and stepsF:GetChildren() or {}) do
			if c:IsA("BasePart") and string.sub(c.Name, 1, 4) == "Step" then stepParts[#stepParts + 1] = c end
		end
		table.sort(stepParts, function(a, b) return a.Name < b.Name end)
		local GROUND_TOP = 0.40 -- 걷는 슬랩 윗면
		local chain = { GROUND_TOP }
		for _, c in ipairs(stepParts) do chain[#chain + 1] = c.Position.Y + c.Size.Y / 2 end
		local ledgeTop = ledge and (ledge.Position.Y + ledge.Size.Y / 2) or nil
		if ledgeTop then chain[#chain + 1] = ledgeTop end
		if not (ledge and ledge:IsA("BasePart") and math.abs(ledgeTop - 5.0) < 0.01) then bad4[#bad4 + 1] = "턱(Ledge) 윗면이 5.0 이 아님" end
		if #stepParts ~= 4 then bad4[#bad4 + 1] = "디딤돌 " .. #stepParts .. "개(기대 4)" end
		local maxStep, minStep = 0, math.huge
		for i = 2, #chain do
			local dd = chain[i] - chain[i - 1]
			maxStep, minStep = math.max(maxStep, math.abs(dd)), math.min(minStep, dd)
		end
		if maxStep > 3 then bad4[#bad4 + 1] = string.format("윗면 높이 차 최대 %.2f > 3", maxStep) end
		if minStep <= 0 then bad4[#bad4 + 1] = "윗면이 오르막이 아님" end
		local nechest = found.NorthEastLedge and found.NorthEastLedge.PrimaryPart
		if not (nechest and ledgeTop and math.abs((nechest.Position.Y - nechest.Size.Y / 2) - ledgeTop) < 0.02) then bad4[#bad4 + 1] = "NorthEastLedge 상자 바닥이 턱 윗면과 다름" end
		local walkList = {}
		if ledge then walkList[1] = ledge end
		for _, c in ipairs(stepParts) do walkList[#walkList + 1] = c end
		for _, d in ipairs(walkList) do
			local tags = CollectionService:GetTags(d)
			if not (d.Anchored and d.CanCollide and d.CanQuery and #tags == 1 and tags[1] == "Ground") then bad4[#bad4 + 1] = d.Name .. " Anchored·CanCollide·CanQuery·Ground 하나" end
		end
		local chainTxt = {}
		for _, h in ipairs(chain) do chainTxt[#chainTxt + 1] = string.format("%.2f", h) end
		check(TITLE4, #bad4 == 0, string.format("턱 윗면 %.2f, 디딤돌 %d개, 윗면 사슬 %s, 한 칸 최대 %.2f(<= 3)%s", ledgeTop or -1, #stepParts, table.concat(chainTxt, " → "), maxStep, #bad4 > 0 and (" 위반: " .. table.concat(bad4, "; ", 1, math.min(#bad4, 4))) or ""))
	end
end

-- 결과
local pass = 0
for _, r in ipairs(rows) do
	if string.sub(r, 1, 4) == "PASS" then pass += 1 end
end
rows[#rows + 1] = string.format("RESULT PASS %d / FAIL %d / WARN %d / SKIP %d", pass, fails, warns, skips)
if ARGS.csv then
	local csv = {}
	for _, inst in ipairs(activeSpawns) do
		local p = inst.Position
		local _, yy = inst.CFrame:ToOrientation()
		csv[#csv + 1] = string.format("%s,%s,%s,%.2f,%.2f,%d,%d", string.sub(inst.Name, 4), inst:GetAttribute("Band"), inst:GetAttribute("Patch"), p.X, p.Z, math.floor(math.deg(yy) + 360.5) % 360, inst:GetAttribute("Variant"))
	end
	table.sort(csv)
	rows[#rows + 1] = "CSV_ORE id,band,patch,x,z,yaw,variant"
	for _, l in ipairs(csv) do rows[#rows + 1] = l end
	local rcsv = {}
	for _, r in ipairs(rescue) do rcsv[#rcsv + 1] = string.format("%s,%.2f,%.2f", r.Name, r.Position.X, r.Position.Z) end
	table.sort(rcsv)
	rows[#rows + 1] = "CSV_RESCUE name,x,z"
	for _, l in ipairs(rcsv) do rows[#rows + 1] = l end
end
return table.concat(rows, "\n")
