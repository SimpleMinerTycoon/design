--!nocheck
-- 30_plaza.luau : 존 1 광장·장터·임시 구조물 키트 (디자인팀, 웨이브 1 T05)
-- 만드는 것:
--   Workspace.Zone1.Plaza (이 폴더만 지우고 다시 만든다)
--     Floors: 광장·장터 바닥·테두리, 엠블럼 2, 판매 링 2 (8)    Gate: 존 문 아치 + 게이트 타워 (14 + 탑 막이 1, Atomic, 보 앞뒤 간판 2)
--     Kiosk(Folder): Booth(키오스크 22 + 투명 벽 9, Atomic) + Merchant(상인 NPC 10, Persistent, 태그 Merchant, 속성 Zone·Role)
--     DepthBoard: 깊이 안내판 (8, 간판 1)    Beds: 화단 4 x 3    ReturnAltar: 귀환 포탈 돌 제단 9 + 표지 1 (간판 1)
--   Workspace.Zone1.TempPhase1 (이 폴더만 지우고 다시 만든다. Phase2Action 속성은 달지 않는다 - 소켓은 ServerStorage.ZoneData)
--     Stall: 임시 가판 23 + Keeper NPC 10 (태그 ShopStall, Persistent, 피벗 (15.5, 0.7, -38). BUILD_SHOP_STALL = false 이면 생략)
--     Portal2: 포탈 2 자리표시 (태그 Portal, 속성 Zone = 2·Locked = true, Persistent, 피벗 (-52, 0.9, -4)).
--       자식: Frame(Model), Face(Part), Lock(Model), Chains(Folder: Chain1~3 각 HalfA·HalfB), Diorama(Model), Fog(Part), Sign(Part, SurfaceGui Board: Title·Progress)
--     Fence: 공사 울타리·표지 (말뚝·가로대·표지 3. BUILD_CONSTRUCTION_FENCE = false 이면 생략. 투명 벽은 20_cliffs)
--   SpawnLocation: 위치·크기 그대로, 색 Gold, 태그 ZoneArrival, 속성 Zone = 1, 기본 Decal 삭제
-- 간판 글자는 한국어이고 TextLabel 속성 StringKey 에 키를 단다(world.<간판>.<줄>, Q28). NPC 2명에만 Highlight 가 있다.
-- 충돌: 바닥(Ground), 존 문 기둥·타워 몸통·포탈 2 받침/기둥/면(Structure), 키오스크 Base·Counter(태그 없음, 면제). 나머지는 충돌·질의 없는 장식.
--   키오스크 투명 벽 9(Booth 안 Barrier_Wall1~8 + Barrier_Lid, 태그 BarrierOnly 하나만, CanCollide true, CanQuery false, 투명 1. 아래 Plaza.Kiosk 절).
--     웨이브 3(W3-51): 벽 윗면을 8.15 -> 13.2 로 올려 벽 위와 지붕 위에 올라서지 못하게 했다. 뚜껑은 그대로(윗면 8.15).
--   게이트 탑 막이 1(Gate 안 Barrier_Tower, 같은 규칙. 받침 7 x 7 자리를 y 2.3~30.5 로 덮는다. 웨이브 4c W4-56, 아래 Plaza.Gate 절).
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 실행.
-- 웨이브 3(W3-01): 다른 작업이 Plaza·TempPhase1·SpawnLocation 을 읽는 동안 폴더가 없는 순간이 생기지 않게, 새 폴더를 DataModel 밖에서 다 만든 뒤
--   옛 폴더를 지우고 새 폴더를 붙이는 일을 양보 없이 한 번에 한다(아래 '바꿔 끼우기'). lib 의 rebuild() 는 옛 폴더를 바로 지우므로 이 키트는 쓰지 않는다.

kitBegin("30_plaza", 180)
local zone1 = zone1Root()
local function freshFolder(name)
	local f = Instance.new("Folder")
	f.Name = name
	f:SetAttribute("BuildKit", "30_plaza")
	return f
end
local plaza = freshFolder("Plaza")
local temp = freshFolder("TempPhase1")
local ATOMIC, PERSIST = Enum.ModelStreamingMode.Atomic, Enum.ModelStreamingMode.Persistent
local GROUND = { collide = true, tag = "Ground" }
local STRUCT = { collide = true, tag = "Structure" }
local STRUCT_SH = { collide = true, tag = "Structure", shadow = true }
-- 투명 벽 옵션(BarrierOnly 하나만·CanCollide·CanQuery 끔·투명 1·렌더 예산 밖). 부를 때마다 새 표(D() 가 받은 표에 shape 를 쓴다). 키오스크 벽 9 + 게이트 탑 막이 1
local function barrierOpts() return { collide = true, query = false, tag = "BarrierOnly", trans = 1, hidden = true } end
local LEFT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center

-- NPC 블록 인형(Humanoid 없음). o: shirt, hat("hat" 챙 있는 모자 | "cap" 앞챙 캡), hatColor, mustache, badge, stream, tag, attrs
local function buildNpc(parent, name, fr, o)
	local m = M(parent, name, { stream = o.stream, tag = o.tag, attrs = o.attrs })
	local defs = {
		{ "LegL", 0.9, 1.2, 0.9, -0.55, 0.6, 0, "NpcPants" },
		{ "LegR", 0.9, 1.2, 0.9, 0.55, 0.6, 0, "NpcPants" },
		{ "Torso", 2.0, 1.7, 1.3, 0, 2.05, 0, o.shirt },
		{ "Apron", 1.5, 1.3, 0.2, 0, 1.95, -0.75, "Cream2" },
		{ "ArmL", 0.7, 1.4, 0.7, -1.35, 2.15, 0, "Skin" },
		{ "ArmR", 0.7, 1.4, 0.7, 1.35, 2.15, 0, "Skin" },
		{ "Head", 1.7, 1.7, 1.7, 0, 3.75, 0, "Skin" },
	}
	if o.hat == "hat" then
		defs[#defs + 1] = { "HatBrim", 2.3, 0.2, 2.3, 0, 4.7, 0, o.hatColor }
		defs[#defs + 1] = { "HatCrown", 1.4, 1.0, 1.4, 0, 5.3, 0, o.hatColor }
	else
		defs[#defs + 1] = { "CapBrim", 1.2, 0.2, 2.2, 0, 4.75, -1.0, o.hatColor }
		defs[#defs + 1] = { "CapCrown", 1.4, 1.0, 1.4, 0, 5.3, 0, o.hatColor }
	end
	if o.mustache then defs[#defs + 1] = { "Mustache", 1.1, 0.3, 0.2, 0, 3.35, -0.92, "White" } end
	if o.badge then defs[#defs + 1] = { "Badge", 0.5, 0.5, 0.1, 0.6, 2.4, -0.7, "Gold" } end
	parts(m, fr, defs)
	m.PrimaryPart = m:FindFirstChild("Torso")
	local face = Instance.new("Decal")
	face.Name = "Face"
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = m:FindFirstChild("Head")
	local hl = Instance.new("Highlight")
	hl.Name = "ToonOutline"
	hl.FillTransparency = 1
	hl.OutlineColor = PAL.Ink
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Adornee = m
	hl.Enabled = true
	hl.Parent = m
	return m
end

-- ===== Plaza.Floors =====
local floors = F(plaza, "Floors")
P(floors, "PlazaRim", V(80, 0.2, 54), at(0, 0.5, -1), "PlazaRim", GROUND)
P(floors, "PlazaFloor", V(76, 0.3, 50), at(0, 0.55, -1), "Cream", GROUND)
P(floors, "MarketRim", V(48, 0.2, 28), at(0, 0.5, -38), "PlazaRim", GROUND)
P(floors, "MarketFloor", V(44, 0.3, 24), at(0, 0.55, -38), "Cream", GROUND)
D(floors, "EmblemOuter", 24, 0.1, at(0, 0.75, 0), "CreamLight")
D(floors, "EmblemInner", 16, 0.14, at(0, 0.77, 0), "Gold")
D(floors, "SellRingOuter", 14, 0.12, at(0, 0.76, -38), "Gold")
D(floors, "SellRingInner", 11.6, 0.16, at(0, 0.78, -38), "CreamLight")

-- ===== Plaza.Gate: 존 문(아치) + 게이트 타워. 원점 = (0, 장터 바닥 0.7, -26) =====
local gateFr = at(0, 0.7, -26)
local gate = M(plaza, "Gate", { stream = ATOMIC })
parts(gate, gateFr, {
	{ "PillarW_Base", 4.6, 1.6, 4.6, -14, 0.8, 0, "StoneDark", STRUCT },
	{ "PillarW_Shaft", 3.4, 13, 3.4, -14, 8.1, 0, "StoneLight", STRUCT_SH },
	{ "PillarW_Cap", 4.6, 1.2, 4.6, -14, 15.2, 0, "StoneDark" },
	{ "Tower_Base", 7, 1.6, 7, 14, 0.8, 0, "StoneDark", STRUCT },
	{ "Tower_Shaft1", 5.4, 8, 5.4, 14, 5.6, 0, "Cream2", STRUCT_SH },
	{ "Tower_Shaft2", 4.6, 8, 4.6, 14, 13.6, 0, "Gold", STRUCT_SH },
	{ "Tower_Shaft3", 3.8, 8, 3.8, 14, 21.6, 0, "Cream2", STRUCT_SH },
	{ "Tower_Lantern", 4.6, 3, 4.6, 14, 27.1, 0, "LanternGlow", { material = Enum.Material.Neon } },
	{ "Tower_Roof", 5.8, 1.2, 5.8, 14, 29.2, 0, "Red" },
	{ "Tower_Spike", 1.6, 2.4, 1.6, 14, 31.0, 0, "Red", nil, 0, 45, 0 },
	{ "Beam", 33, 3, 3.8, 0, 17.3, 0, "WoodLight", { shadow = true } },
	{ "BannerW", 2.6, 6, 0.3, -8.5, 12.8, 2.1, "Gold" },
	{ "BannerE", 2.6, 6, 0.3, 8.5, 12.8, 2.1, "Red" },
})
-- 금화는 세워서(축이 z) 스폰 쪽에서 둥글게 보이게 한다
P(gate, "Tower_Coin", V(0.5, 3.6, 3.6), rel(gateFr, 14, 32.5, 0, 0, 90, 0), "Gold", { shape = "Cylinder", material = Enum.Material.Metal })
-- 게이트 탑 막이(W4-56, FD-VDZ-1, 웨이브 4c). T18 H-05: 땅 모서리에서 밀며 점프를 연타하면 받침(윗면 2.3)을 거쳐 Shaft1 윗면(10.3)에 올라섰다
--   (연속 점프 첫 두 번 8.72·8.05 > 층 사이 8.0). 받침 7 x 7 자리를 받침 윗면 2.3 부터 지붕(Tower_Roof) 윗면 30.5 까지 덮어 받침·몸통 위 어디에도 서지 못한다.
--   둘레에서 설 수 있는 가장 높은 면 + 8.8 은 30.5 에 닿지 않는다. 가로세로가 받침과 같아 아치 아래 길과 탑 둘레 땅은 줄지 않는다. Gate(Atomic) 안이라 탑과 같이 스트리밍된다.
--   서쪽 기둥은 받침 윗면 2.3 + 8.8 = 11.1 이 몸통 윗면 15.3 보다 낮고 머리·보·깃발은 충돌이 없어 막지 않는다.
P(gate, "Barrier_Tower", V(7, 28.2, 7), rel(gateFr, 14, 15.7, 0), "White", barrierOpts())
local beam = gate:FindFirstChild("Beam")
local gateRows = {
	{ name = "Title", text = "초원 채석장", key = "world.zone1.title", y0 = 0, y1 = 0.64, size = 66 },
	{ name = "Sub", text = "ZONE 1", key = "world.zone1.sub", y0 = 0.64, y1 = 1, size = 30 },
}
signGui(beam, Enum.NormalId.Front, "BoardFront", 40, gateRows)
signGui(beam, Enum.NormalId.Back, "BoardBack", 40, gateRows)
task.wait()

-- ===== Plaza.Kiosk: 키오스크 구조물 + 상인 NPC (Kiosk 는 Folder, Booth·Merchant 는 형제) =====
local kiosk = F(plaza, "Kiosk")
local booth = M(kiosk, "Booth", { stream = ATOMIC })
local bFr = at(0, 0.7, -38)
D(booth, "Base", 8.4, 0.5, rel(bFr, 0, 0.25, 0), "StoneDark", { collide = true })
for k = 0, 7 do
	local th = rad(k * 45)
	P(booth, "Counter" .. (k + 1), V(0.9, 2.4, 2.7), rel(bFr, 3.14 * math.cos(th), 1.7, 3.14 * math.sin(th), 0, -k * 45, 0), "WoodLight", { collide = true })
end
for i, s in ipairs({ { 2.6, 2.6 }, { -2.6, 2.6 }, { 2.6, -2.6 }, { -2.6, -2.6 } }) do
	P(booth, "Post" .. i, V(0.4, 6.6, 0.4), rel(bFr, s[1], 3.8, s[2]), "Wood")
end
local roofY = { 7.3, 7.35, 7.4, 7.45 }
for i = 1, 4 do
	P(booth, "Roof" .. i, V(10.6, 0.3, 2.8), rel(bFr, 0, roofY[i], 0, 0, (i - 1) * 45, 0), (i % 2 == 1) and "Red" or "Cream2")
end
P(booth, "RoofCap", V(1.6, 1.6, 1.6), rel(bFr, 0, 8.5, 0, 45, 0, 45), "Red")
P(booth, "Finial", V(0.3, 1.6, 1.6), rel(bFr, 0, 9.9, 0, 0, 90, 0), "Gold", { shape = "Cylinder", material = Enum.Material.Metal })
for i, k in ipairs({ 1, 3, 5 }) do
	local th = rad(k * 45)
	D(booth, "CoinStack" .. i, 0.9, 0.5, rel(bFr, 3.14 * math.cos(th), 3.15, 3.14 * math.sin(th)), "Gold", { material = Enum.Material.Metal })
end
-- 투명 벽(W2-51, 높이는 W2-56·W3-51): 점프(7.2)로 카운터(윗면 3.6)를 넘어 상인 자리 안에 서는 것과 지붕 위에 올라서는 것을 막는다.
--   카운터 8개 위에 같은 자리·방향·두께(0.9 x 2.7)로 얹은 벽 8 + 지붕 높이의 뚜껑 1.
--   벽은 월드 y 3.55(카운터 윗면보다 0.05 아래라 카운터와 겹친다)에서 WALL_TOP 13.2까지다. 바깥 면이 카운터 바깥 면과 같아서
--   걸을 수 있는 자리(길·판매 링·Base 가장자리)는 줄지 않는다. 뚜껑은 지름 7.0(반지름 3.5)이라 벽 자리(바깥 면 3.59) 안에 있고 속 빈 팔각(안쪽 변 2.69)을 덮는다.
--   벽 윗면 식(W3-51): 벽 윗면 >= 가까운 설 수 있는 가장 높은 면 + 점프 실측 8.8(발이 오르는 높이) + 2. Base 윗면 1.2만 보면 12.0이지만,
--   가까운 Gate/Tower_Base·PillarW_Base 윗면 2.3(중심 (14, -26)·(-14, -26), 키오스크 중심에서 가장자리까지 약 13.5)까지 보면 2.3 + 8.8 + 2 = 13.1이라 13.2로 한다.
--   뚜껑은 그대로다: 윗면 LID_TOP 8.15 = 가장 낮은 지붕 널 Roof1 윗면, 상인 머리 위(월드 7.0)는 뚜껑 아래(7.85). 벽이 8.15 위로 더 올라가 있어 뚜껑 위에도 서지 못한다.
--   규칙은 절벽 투명 벽과 같다(BarrierOnly 하나만, CanCollide, CanQuery 끔, 투명 1).
--   Booth(Atomic) 안에 둔다: 벽이 카운터와 함께 스트리밍으로 들어오고 나가서 '카운터만 있고 벽이 없는' 순간이 없다(Kiosk 폴더에 따로 두면 부품마다 따로 스트리밍된다).
local WALL_BOTTOM, WALL_TOP = 3.55, 13.2 -- 월드 y
local LID_TOP = 8.15 -- 월드 y. 뚜껑 윗면(= Roof1 윗면). 벽 윗면과 따로 둔다
for k = 0, 7 do
	local th = rad(k * 45)
	P(booth, "Barrier_Wall" .. (k + 1), V(0.9, WALL_TOP - WALL_BOTTOM, 2.7),
		rel(bFr, 3.14 * math.cos(th), (WALL_BOTTOM + WALL_TOP) / 2 - 0.7, 3.14 * math.sin(th), 0, -k * 45, 0), "White", barrierOpts())
end
D(booth, "Barrier_Lid", 7.0, 0.3, rel(bFr, 0, LID_TOP - 0.15 - 0.7, 0), "White", barrierOpts())
-- 상인 NPC: 키오스크 가운데, 북쪽(-z)을 본다. PrimaryPart = Torso(피벗 = Torso 중심). 서버·클라이언트는 위치를 GetPivot() 으로만 읽는다
buildNpc(kiosk, "Merchant", at(0, 1.2, -38), { shirt = "Red", hat = "hat", hatColor = "Gold", mustache = true, stream = PERSIST, tag = "Merchant", attrs = { Zone = ZONE.Id, Role = "Sell" } })
task.wait()

-- ===== Plaza.DepthBoard: 깊이 안내판(영구), 중심 (-15.5, -38), 정면 +x =====
local dbFr = at(-15.5, 0.7, -38)
local depth = M(plaza, "DepthBoard")
parts(depth, dbFr, {
	{ "Post1", 0.5, 7, 0.5, 0, 3.5, 3.6, "Wood" },
	{ "Post2", 0.5, 7, 0.5, 0, 3.5, -3.6, "Wood" },
	{ "Board", 0.5, 5.2, 8.4, 0, 5.4, 0, "WoodLight" },
	{ "Header", 0.6, 1.2, 8.8, 0, 8.4, 0, "WoodDark" },
	{ "Roof", 1.2, 0.3, 9.4, 0, 9.1, 0, "Wood" },
	{ "IconStone", 0.9, 0.9, 0.9, 0.7, 6.02, 2.9, "OreStone", nil, 0, 20, 0 },
	{ "IconCoal", 0.9, 0.9, 0.9, 0.7, 5.14, 2.9, "OreCoal", nil, 0, 35, 0 },
	{ "IconCopper", 0.9, 0.9, 0.9, 0.7, 4.26, 2.9, "OreCopperVein", nil, 0, 50, 0 },
})
signGui(depth:FindFirstChild("Board"), Enum.NormalId.Right, "Board", 40, {
	{ name = "Title", text = "채석장 안내", key = "world.depth.title", y0 = 0.04, y1 = 0.26, size = 34 },
	{ name = "Entrance", text = "입구 · 돌", key = "world.depth.entrance", y0 = 0.30, y1 = 0.46, size = 20, x0 = 0.24, align = LEFT },
	{ name = "Mid", text = "중층 · 돌, 석탄", key = "world.depth.mid", y0 = 0.47, y1 = 0.63, size = 20, x0 = 0.24, align = LEFT },
	{ name = "Deep", text = "심층 · 돌, 석탄, 구리", key = "world.depth.deep", y0 = 0.64, y1 = 0.80, size = 20, x0 = 0.24, align = LEFT },
	{ name = "Tip", text = "깊이 들어갈수록 값비싼 광석이 나와요", key = "world.depth.tip", y0 = 0.82, y1 = 0.98, size = 15, align = CENTER },
})

-- ===== Plaza.Beds: 장터 화단 4 (흙 원판 1 + 덤불 큐브 2) =====
local beds = F(plaza, "Beds")
local bedPos = { { -20.5, -29 }, { 20.5, -29 }, { -20.5, -47.5 }, { 20.5, -47.5 } }
local flowerColors = { "FlowerY", "FlowerP", "FlowerW", "FlowerB" }
for i, pos in ipairs(bedPos) do
	local bed = M(beds, "Bed" .. i)
	local fr = at(pos[1], 0.7, pos[2])
	D(bed, "Soil", 3.2, 0.5, rel(fr, 0, 0.25, 0), "Dirt")
	P(bed, "BushA", V(1.3, 0.9, 1.3), rel(fr, -0.45, 0.95, 0.2, 0, 25, 0), "Leaf2")
	P(bed, "BushB", V(0.9, 0.7, 0.9), rel(fr, 0.55, 0.85, -0.35, 0, 60, 0), flowerColors[i])
end

-- ===== Plaza.ReturnAltar: 귀환 포탈 소켓(돌 원형 제단). 1주 차에는 꺼진 회색 패드 + "곧 열려요" 표지 =====
local aFr = at(0, 0.7, 18)
local altar = M(plaza, "ReturnAltar")
D(altar, "Pad", 10, 0.3, rel(aFr, 0, 0.15, 0), "StoneDark")
for k = 0, 7 do
	local th = rad(k * 45)
	P(altar, "Stone" .. (k + 1), V(1.2, 4.2, 1.2), rel(aFr, 6.4 * math.cos(th), 2.1, 6.4 * math.sin(th), 0, -k * 45, 0), "StoneLight")
end
local altarSign = P(altar, "Sign", V(7.2, 1.6, 0.3), rel(aFr, 0, 0.8, -7.7), "WoodLight")
signGui(altarSign, Enum.NormalId.Front, "Board", 40, {
	{ name = "Text", text = "광장으로 가는 길 · 곧 열려요", key = "world.return.sign", y0 = 0.05, y1 = 0.95, size = 22 },
})
task.wait()

-- ===== TempPhase1.Stall: 임시 상점 가판 (정면 +x 로컬 프레임을 180도 돌려 키오스크 쪽(-x)을 보게 한다) =====
local stallFr = at(15.5, 0.7, -38, 0, 180, 0)
local stall
if BUILD_SHOP_STALL then
	stall = M(temp, "Stall", { stream = PERSIST, tag = "ShopStall", attrs = { Zone = ZONE.Id } })
	parts(stall, stallFr, {
		{ "BackWall", 0.5, 5.6, 7.6, -3.8, 2.8, 0, "WoodLight" },
		{ "SideWallL", 6.6, 1.4, 0.5, -0.2, 0.7, 3.9, "Wood" },
		{ "SideWallR", 6.6, 1.4, 0.5, -0.2, 0.7, -3.9, "Wood" },
		{ "Counter", 1.4, 2.6, 7.2, 3.2, 1.3, 0, "Wood" },
		{ "CounterTop", 2.2, 0.3, 7.8, 3.2, 2.75, 0, "CreamLight" },
		{ "Post1", 0.5, 6.4, 0.5, 3.9, 3.2, 3.9, "Wood" },
		{ "Post2", 0.5, 6.4, 0.5, 3.9, 3.2, -3.9, "Wood" },
		{ "Post3", 0.5, 6.4, 0.5, -3.9, 3.2, 3.9, "Wood" },
		{ "Post4", 0.5, 6.4, 0.5, -3.9, 3.2, -3.9, "Wood" },
		{ "Valance", 0.3, 0.9, 8.1, 4.85, 6.0, 0, "Cream2" },
		{ "Rack", 0.2, 1.2, 3.4, -3.45, 3.6, 0, "Wood" },
		{ "MiniPick1Handle", 0.12, 1.0, 0.12, -3.3, 3.6, 0.9, "Steel" },
		{ "MiniPick1Head", 0.12, 0.16, 0.8, -3.3, 4.05, 0.9, "Steel" },
		{ "MiniPick2Handle", 0.12, 1.0, 0.12, -3.3, 3.6, -0.9, "Steel" },
		{ "MiniPick2Head", 0.12, 0.16, 0.8, -3.3, 4.05, -0.9, "Steel" },
		{ "BagDisplay1", 1.0, 1.2, 1.0, 3.2, 3.5, 1.6, "Brown" },
		{ "BagDisplay2", 1.0, 1.2, 1.0, 3.2, 3.5, -1.6, "Blue" },
	})
	for i = 1, 6 do
		P(stall, "Awning" .. i, V(9.4, 0.4, 1.35), rel(stallFr, 0.4, 6.7, -3.375 + 1.35 * (i - 1), 0, 0, -8), (i % 2 == 1) and "Blue" or "Cream2")
	end
	buildNpc(stall, "Keeper", rel(stallFr, 0.4, 0, 0, 0, -90, 0), { shirt = "Blue", hat = "cap", hatColor = "Blue", badge = true })
	stall.WorldPivot = at(15.5, 0.7, -38, 0, 180, 0)
end
task.wait()

-- ===== TempPhase1.Portal2: 포탈 2 자리표시(잠김). 정면 +x, 로컬 y 0 = 바닥 슬랩 윗면 0.4. 피벗 = (-52, 0.9, -4) =====
local pFr = at(-52, 0.4, -4)
local portal = M(temp, "Portal2", { stream = PERSIST, tag = "Portal", attrs = { Zone = 2, Locked = true } })
local frame = M(portal, "Frame")
parts(frame, pFr, {
	{ "Dais", 14, 0.5, 16, 0, 0.25, 0, "StoneDark", STRUCT },
	{ "PillarN", 3.2, 15, 3.2, 0, 8.0, -5.6, "StoneLight", STRUCT_SH },
	{ "PillarS", 3.2, 15, 3.2, 0, 8.0, 5.6, "StoneLight", STRUCT_SH },
	{ "CapN", 4.2, 1, 4.2, 0, 16.0, -5.6, "StoneDark" },
	{ "CapS", 4.2, 1, 4.2, 0, 16.0, 5.6, "StoneDark" },
	{ "Lintel", 3.6, 2.6, 15.6, 0, 17.8, 0, "StoneLight" },
})
-- 잠긴 면(투명 0.35 예외)
P(portal, "Face", V(0.4, 14.6, 8), rel(pFr, 0, 7.8, 0), "PortalLocked", { trans = 0.35, collide = true, tag = "Structure" })
-- 쇠사슬 3개(Z2 가 반쪽 둘로 가른다): 면 앞에서 X자 두 줄 + 가로 한 줄
local chains = F(portal, "Chains")
for i, rx in ipairs({ 35, -35, 0 }) do
	local cf = rel(pFr, 0.5 + 0.1 * (i - 1), 7.8, 0, rx, 0, 0)
	local chain = M(chains, "Chain" .. i)
	P(chain, "HalfA", V(0.3, 0.3, 4.7), cf * CFrame.new(0, 0, -2.4), "Iron", { material = Enum.Material.Metal })
	P(chain, "HalfB", V(0.3, 0.3, 4.7), cf * CFrame.new(0, 0, 2.4), "Iron", { material = Enum.Material.Metal })
	chain.WorldPivot = cf
end
-- 자물쇠 (몸 1 + 걸쇠 3)
local lock = M(portal, "Lock")
parts(lock, pFr, {
	{ "Body", 1.6, 1.8, 1.4, 0.9, 8, 0, "Gold" },
	{ "HaspL", 0.3, 1.0, 0.3, 0.9, 9.4, -0.55, "Gold" },
	{ "HaspR", 0.3, 1.0, 0.3, 0.9, 9.4, 0.55, "Gold" },
	{ "HaspTop", 0.3, 0.3, 1.4, 0.9, 9.9, 0, "Gold" },
})
-- 면 너머 받침의 사막 디오라마 10부품 (Z2 가 앞의 안개 판을 걷으면 보인다)
local dio = M(portal, "Diorama")
parts(dio, pFr, {
	{ "Floor", 5.6, 0.3, 7.2, -3.8, 0.65, 0, "Sand" },
	{ "Backdrop", 0.2, 13.6, 7.6, -6.7, 7.4, 0, "SkyPale" },
	{ "Hill1", 3.2, 2.0, 2.4, -4.6, 1.8, -2.0, "PlazaRim", { shape = "Wedge" }, 0, -90, 0 },
	{ "Hill2", 3.4, 2.6, 2.4, -5.4, 2.1, 1.6, "WoodLight", { shape = "Wedge" }, 0, -90, 0 },
	{ "Hill3", 2.6, 1.4, 2.0, -2.8, 1.5, 2.6, "Sand", { shape = "Wedge" }, 0, -90, 0 },
	{ "Cactus1", 0.5, 2.2, 0.5, -3.2, 2.0, -2.4, "Leaf3" },
	{ "Cactus1Arm", 0.9, 0.4, 0.4, -3.6, 2.5, -2.4, "Leaf3" },
	{ "Cactus2", 0.5, 1.6, 0.5, -2.2, 1.7, 0.8, "Leaf3" },
	{ "Cactus2Arm", 0.9, 0.4, 0.4, -2.6, 2.0, 0.8, "Leaf3" },
	{ "Sun", 1.8, 1.8, 1.8, -6.3, 9.6, 1.2, "LanternGlow", { shape = "Ball", material = Enum.Material.Neon } },
})
-- 안개 판(기본 불투명, 투명 예외 2번째): Z2 가 투명도를 0 -> 1 로 걷는다
P(portal, "Fog", V(0.2, 14.2, 7.8), rel(pFr, -0.5, 7.8, 0), "White")
-- 간판: 보 앞(+x)의 SurfaceGui. Title = 사막 협곡, Progress = 두 줄(Z2 가 '쇠사슬 n/3 · 코인 n/400 · 총 Lv n/10' 으로 바꾼다)
local portalSign = P(portal, "Sign", V(0.3, 3.4, 14.4), rel(pFr, 2.4, 17.9, 0), "WoodDark")
signGui(portalSign, Enum.NormalId.Right, "Board", 40, {
	{ name = "Title", text = "사막 협곡", key = "world.portal2.title", y0 = 0.02, y1 = 0.48, size = 52 },
	{ name = "Progress", text = "400 코인 · 총 Lv 10\n잠겨 있어요", key = "world.portal2.progress", y0 = 0.48, y1 = 0.98, size = 28 },
})
portal.WorldPivot = at(-52, 0.9, -4)
task.wait()

-- ===== TempPhase1.Fence: 펫 캠프 예약지 공사 울타리 + 표지 3 (x = 42 선 z -14 ~ 40, z = -14 선 x 42 ~ 96. 끝은 절벽 안쪽 면에 닿는다) =====
local fenceCount = 0
if BUILD_CONSTRUCTION_FENCE then
	local fence = M(temp, "Fence")
	local ground0 = 0.4
	for k = 0, 9 do
		P(fence, "PostA" .. (k + 1), V(0.5, 3.2, 0.5), at(42, ground0 + 1.6, -14 + 6 * k), "Wood")
		if k >= 1 then P(fence, "PostB" .. k, V(0.5, 3.2, 0.5), at(42 + 6 * k, ground0 + 1.6, -14), "Wood") end
	end
	P(fence, "RailA1", V(0.3, 0.3, 54), at(42, ground0 + 1.2, 13), "WoodLight")
	P(fence, "RailA2", V(0.3, 0.3, 54), at(42, ground0 + 2.4, 13), "WoodLight")
	P(fence, "RailB1", V(54, 0.3, 0.3), at(69, ground0 + 1.2, -14), "WoodLight")
	P(fence, "RailB2", V(54, 0.3, 0.3), at(69, ground0 + 2.4, -14), "WoodLight")
	local signRows = { { name = "Text", text = "펫 캠프 · 곧 열려요", key = "world.camp.sign", y0 = 0.02, y1 = 0.98, size = 20 } }
	local s1 = P(fence, "Sign1", V(0.2, 1.2, 4.4), at(41.75, ground0 + 1.8, 12), "WoodDark")
	signGui(s1, Enum.NormalId.Left, "Board", 40, signRows)
	local s2 = P(fence, "Sign2", V(4.4, 1.2, 0.2), at(60, ground0 + 1.8, -14.25), "WoodDark")
	signGui(s2, Enum.NormalId.Front, "Board", 40, signRows)
	local s3 = P(fence, "Sign3", V(4.4, 1.2, 0.2), at(84, ground0 + 1.8, -14.25), "WoodDark")
	signGui(s3, Enum.NormalId.Front, "Board", 40, signRows)
	fenceCount = #fence:GetChildren()
	fence.WorldPivot = at(42, 0.4, -14)
end
-- ===== 바꿔 끼우기(W3-01): 여기부터 SpawnLocation 손질까지 양보하지 않는다. 같은 이름의 옛 폴더를 지우고 새 폴더를 붙인다 =====
for _, f in ipairs({ plaza, temp }) do
	local old = zone1:FindFirstChild(f.Name)
	if old then old:Destroy() end
	f.Parent = zone1
end

-- ===== SpawnLocation: 위치·크기는 그대로, 색 Gold, 태그 ZoneArrival, 속성 Zone = 1, 기본 Decal 삭제 (그 밖의 속성은 건드리지 않는다: 면 종류(TopSurface 등) 포함, 계획 3장) =====
local sp = workspace:FindFirstChild("SpawnLocation")
local decalsLeft = -1
if sp then
	sp.Color = PAL.Gold
	for _ = 1, 16 do -- Decal 을 다 지울 때까지. 반복 상한을 둔다(새 규칙 9): Decal 이 16개를 넘는 일은 없다
		local dec = sp:FindFirstChildOfClass("Decal")
		if not dec then break end
		dec:Destroy()
	end
	CollectionService:AddTag(sp, "ZoneArrival")
	sp:SetAttribute("Zone", ZONE.Id)
	decalsLeft = #sp:GetChildren()
end

-- 자체 점검
kitEnd()
local bad1 = assertContract(plaza)
local bad1b = assertContract(temp)
local bad2 = assertNoExternalAssets(plaza)
local bad2b = assertNoExternalAssets(temp)
local h1, c1 = snapshot(plaza)
local h2, c2 = snapshot(temp)
log("Plaza 계약 위반 %d / TempPhase1 계약 위반 %d, 외부 에셋·허용 밖 클래스 %d / %d", #bad1, #bad1b, #bad2, #bad2b)
log("snapshot Plaza %s (인스턴스 %d), TempPhase1 %s (인스턴스 %d), Fence 자식 %d, SpawnLocation 자식 %d", tostring(h1), c1, tostring(h2), c2, fenceCount, decalsLeft)
for i = 1, math.min(#bad1, 6) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad1b, 6) do log("  계약: %s", bad1b[i]) end
for i = 1, math.min(#bad2, 6) do log("  에셋: %s", bad2[i]) end
for i = 1, math.min(#bad2b, 6) do log("  에셋: %s", bad2b[i]) end
return table.concat(LOG, "\n")
