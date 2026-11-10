--!nocheck
-- 99_validate.luau : 존 1 맵 기본 키트 검증 (디자인팀, 웨이브 1 T05). 읽기만 한다(아무것도 고치지 않는다). Edit 모드에서 실행.
-- 기대 개수는 스위치에서 계산한다: RESERVE_E07_E10 = true 이면 OreSpawn 활성 192(80/48/64) + 예비 16(E07·E10 TempReserve), false 이면 208(96/48/64).
-- 검사: 개수·예산·Anchored·CanQuery·충돌 태그·볼륨 위치(Workspace 에 볼륨·마커·소켓 0)·스크립트/외부 에셋 0·MapRoot·ShopStall·스트리밍 값·구조 지점(PF-52)·공용 점검 함수.
-- ARGS.csv = true: OreSpawn 좌표 CSV 와 구조 지점 CSV 도 돌려준다(도구 zone1_layout_check.py --csv / --rescue 와 0.1 이내 대조).
-- ARGS.snap = true: 키트별 snapshot 해시만 돌려준다(재실행 같은 결과, 남의 폴더 변경 0 확인용).
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 실행.

local rows, fails = {}, 0
local function check(name, pass, detail)
	if not pass then fails += 1 end
	rows[#rows + 1] = string.format("%s %s %s", pass and "PASS" or "FAIL", name, detail or "")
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

if ARGS.snap then
	local out = {}
	for _, e in ipairs({ { "Ground", ground }, { "Cliffs", cliffs }, { "Plaza", plaza }, { "OreSpawns", spawnsF }, { "TempPhase1", temp }, { "ZoneData.Zone1", zdz } }) do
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

-- 3) 태그 개수 (4.2절)
local merchantModel = plaza:FindFirstChild("Kiosk") and plaza.Kiosk:FindFirstChild("Merchant")
local portalModel = temp:FindFirstChild("Portal2")
local stallModel = temp:FindFirstChild("Stall")
check("태그 Merchant 1 (Plaza.Kiosk.Merchant)", countTag("Merchant") == 1 and merchantModel ~= nil and CollectionService:HasTag(merchantModel, "Merchant"), tostring(countTag("Merchant")))
check("태그 Portal 1 (TempPhase1.Portal2)", countTag("Portal") == 1 and portalModel ~= nil and CollectionService:HasTag(portalModel, "Portal"), tostring(countTag("Portal")))
check("태그 ZoneArrival 1 (SpawnLocation)", countTag("ZoneArrival") == 1 and CollectionService:HasTag(workspace.SpawnLocation, "ZoneArrival"), tostring(countTag("ZoneArrival")))
check("태그 ShopStall (BUILD_SHOP_STALL)", countTag("ShopStall") == (BUILD_SHOP_STALL and 1 or 0), tostring(countTag("ShopStall")))
check("ZoneData 태그 PlayArea 1·BandZone 3·PlaceZone 1·GuideMarker 4·Socket 4", countTag("PlayArea", zdz) == 1 and countTag("BandZone", zdz) == 3 and countTag("PlaceZone", zdz) == 1 and countTag("GuideMarker", zdz) == 4 and countTag("Socket", zdz) == 4,
	string.format("%d/%d/%d/%d/%d", countTag("PlayArea", zdz), countTag("BandZone", zdz), countTag("PlaceZone", zdz), countTag("GuideMarker", zdz), countTag("Socket", zdz)))
check("볼륨·마커·소켓 태그는 ZoneData 밖에 0 (SB-SV-09)", countTag("PlayArea") == 1 and countTag("BandZone") == 3 and countTag("PlaceZone") == 1 and countTag("GuideMarker") == 4 and countTag("Socket") == 4, "")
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
local sp = workspace.SpawnLocation
check("SpawnLocation: 위치 (0,0.5,0)·크기 (12,1,12) 그대로, 색 Gold, 속성 Zone=1, Decal 0", near(sp.Position, V(0, 0.5, 0), 0.001) and sp.Size == V(12, 1, 12) and sp.Color == PAL.Gold and sp:GetAttribute("Zone") == 1 and sp:FindFirstChildOfClass("Decal") == nil, tostring(sp.Position))
local bp = workspace.Baseplate
check("Baseplate: Texture 0, 색 OuterGround, 위치·크기 그대로", bp:FindFirstChildOfClass("Texture") == nil and bp.Color == PAL.OuterGround and bp.Size == V(2048, 16, 2048) and near(bp.Position, V(0, -8, 0), 0.001), "")

-- 5) 계약: Anchored·CanQuery·충돌 태그, 외부 에셋, 스크립트 0
local contractBad, nParts = assertContract(zone1)
local zdBad = assertContract(zdz)
local spBad = assertContract(sp)
local bpBad = assertContract(bp)
check("계약(Anchored, 충돌 파트 CanQuery true + Ground/Cliff/Structure 태그, BarrierOnly 하나만, 장식 CanQuery false) Zone1", #contractBad == 0, string.format("검사 %d 파트, 위반 %d %s", nParts, #contractBad, contractBad[1] or ""))
check("계약 ZoneData.Zone1 (전부 충돌·질의·접촉 끔)", #zdBad == 0, zdBad[1] or "")
check("계약 SpawnLocation·Baseplate (Anchored, CanQuery)", #spBad == 0 and #bpBad == 0, (spBad[1] or "") .. (bpBad[1] or ""))
local extBad = assertNoExternalAssets(zone1)
local extBadZd = assertNoExternalAssets(zdz)
check("무료 모델·외부 에셋·MeshPart·Union·Texture·Sound·Script 0, 허용 클래스만 (SB-EV-04)", #extBad == 0 and #extBadZd == 0, extBad[1] or extBadZd[1] or "")
local scripts = 0
for _, root in ipairs({ zone1, zdz }) do
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") then scripts += 1 end
	end
end
check("스크립트·Sound 0 (Zone1, ZoneData.Zone1)", scripts == 0, tostring(scripts))

-- 6) 예산 (레벨 디자인 §6.1)
local render, hiddenN, neon, guis, highlights = 0, 0, 0, 0, 0
local transBad = {}
for _, d in ipairs(zone1:GetDescendants()) do
	if d:IsA("BasePart") then
		if d.Transparency >= 1 then
			hiddenN += 1
		else
			render += 1
		end
		if d.Material == Enum.Material.Neon then neon += 1 end
		if d.Transparency > 0 and not (d:IsDescendantOf(spawnsF) or CollectionService:HasTag(d, "BarrierOnly") or d.Name == "Face" or d.Name == "Fog") then transBad[#transBad + 1] = d.Name end
	elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
		guis += 1
	elseif d:IsA("Highlight") then
		highlights += 1
	end
end
check("정적 렌더 부품(Zone1, 광석 제외) <= 1,800 (이 키트 몫)", render <= 1800, string.format("%d (이 키트 몫. 전체 목표 약 1,240)", render))
check("투명 예외는 Face·Fog 뿐(마커·OreSpawn·BarrierOnly 제외)", #transBad == 0, transBad[1] or "")
check("Neon <= 120 / 정적 SurfaceGui <= 12 / Highlight 2(NPC) / ParticleEmitter·Light 0", neon <= 120 and guis <= 12 and highlights == 2, string.format("Neon %d, SurfaceGui %d, Highlight %d", neon, guis, highlights))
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

-- 10) 광선 격자 (4.4 BootCheck 와 같은 규칙, SB-MV-15 ③)
local holes, total, firstHoles, byTag = rayGrid()
local tagInfo = {}
for k, v in pairs(byTag or {}) do tagInfo[#tagInfo + 1] = k .. "=" .. v end
table.sort(tagInfo)
check("rayGrid: PlayArea 2스터드 격자 맞은 것 없는 지점 0", holes == 0, string.format("점 %d, 구멍 %d %s, 첫 맞은 파트 태그 %s", total or 0, holes or -1, table.concat(firstHoles or {}, ""), table.concat(tagInfo, " ")))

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

-- 결과
local pass = 0
for _, r in ipairs(rows) do
	if string.sub(r, 1, 4) == "PASS" then pass += 1 end
end
rows[#rows + 1] = string.format("RESULT PASS %d / FAIL %d", pass, fails)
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
