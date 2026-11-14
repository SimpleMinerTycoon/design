--!nocheck
-- 50_props.luau : 존 1 소품 키트 (디자인팀, 웨이브 2 T09)
-- 만드는 것(Workspace.Zone1.Props, 종류별 하위 폴더 10개, 합 182개·572부품. 표와 규칙은 docs/zone1-level-design-t09.md 2장):
--   Trees 30x5, Pines 20x4, Bushes 24x2, Grass 30x3, Flowers 30x2, Rocks 20x2, Carts 2x11, Crates 6x2, Crystals 10x3, CliffPines 10x4
-- 호출: 종류마다 execute_luau 한 번. ARGS.kind = 종류 이름이면 그 하위 폴더만 지우고 다시 만든다(Props 폴더와 다른 종류는 건드리지 않는다).
--   ARGS.kind = "verify" 이면 아무것도 만들지 않고 Props 전체를 점검한다. ARGS.dry = true 이면 자리만 계산해 개수를 돌려준다.
-- 결정성: 종류마다 Random.new(1501 + 순번), 순번은 0부터(Trees 1501 ... CliffPines 1510). 우선순위가 앞선 종류의 자리는 같은 호출 안에서 같은 시드로
--   다시 계산해 피한다(Studio 에 있는 폴더를 읽지 않는다). 그래서 어떤 순서로 몇 번을 다시 돌려도 같은 결과다.
--   자리를 다 뽑은 뒤 같은 Random 으로 크기·색·회전을 뽑는다(앞선 종류는 자리만 계산한다).
-- 규칙: 전부 Anchored, CanCollide·CanQuery·CanTouch 끔, 태그 없음. 개체마다 Model(Atomic, PrimaryPart = 첫 부품). 최대 치수 8 미만이면 CastShadow 끔.
--   task.wait 없음. 자리 거절 반복에는 횟수 상한과 os.clock 5초 상한(넘으면 error). 개체는 DataModel 밖 폴더에서 다 만든 뒤 한 번에 넣는다.
-- 금지 거리(소품 중심): OreSpawn 3, 길 중심선 9, 광장·구조물·TempPhase1·랜드마크 4, 마커 5, 구조 지점 3 이상 + Z5b 예약 구역(아래 ZONES). 종류별 여유는 RULE.
-- 웨이브 2c 자리 규칙(W2-35, 네 가지):
--   (1) 절벽 위 소나무(CliffPines)는 그 자리 (x, z)를 덮는 Cliffs 부품(콜라이더·면 장식·모자) 가운데 가장 높은 윗면에 선다. x·z 는 그대로이고 y 만 cliffTop 으로 정한다.
--   (2) 나무·소나무의 잎은 모든 OreSpawn(예비 포함 208)에서 수평으로 LEAF_GAP(2.5) 이상 떨어진다. 자리 뽑기는 중심 거리 규칙(OreSpawn 과 가로나 세로 한쪽이
--       잎이 뻗는 최대 거리 TREE_REACH·PINE_REACH + 2.5 이상)으로 하고, 점검(ARGS.kind = "verify")은 실제 잎 부품의 가로세로 경계 상자(Trees: Crown·Leaf1~3, Pines: Tier1~3)로 한다.
--   (3) 문 중심 (0, -123)·(0, -211) 반경 18(DOOR_R) 안에는 나무·소나무를 두지 않는다(중심 기준. 덤불·풀·꽃·바위는 둘 수 있다).
--   (4) 풀·꽃의 길 중심선 여유(RULE.road)는 9.5 다.
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 실행한다. 40_landmarks 를 먼저 실행해 둔다.

local DEADLINE = os.clock() + 5
local ATOMIC = Enum.ModelStreamingMode.Atomic
local Y0 = 0.40
local KINDS = { "Trees", "Pines", "Bushes", "Grass", "Flowers", "Rocks", "Carts", "Crates", "Crystals", "CliffPines" }
local KIDX = {}
for i, k in ipairs(KINDS) do KIDX[k] = i - 1 end
-- 자리를 정하는 우선순위(시드 순번과 별개): 자리가 정해진 수레·상자를 먼저, 다음 큰 것, 작은 것 순. 앞선 종류의 자리를 뒤 종류가 피한다
local PRIORITY = { "Carts", "Crates", "Crystals", "CliffPines", "Trees", "Pines", "Rocks", "Bushes", "Grass", "Flowers" }
local PIDX = {}
for i, k in ipairs(PRIORITY) do PIDX[k] = i end
local KCOUNT = { Trees = 30, Pines = 20, Bushes = 24, Grass = 30, Flowers = 30, Rocks = 20, Carts = 2, Crates = 6, Crystals = 10, CliffPines = 10 }
local KPARTS = { Trees = 5, Pines = 4, Bushes = 2, Grass = 3, Flowers = 2, Rocks = 2, Carts = 11, Crates = 2, Crystals = 3, CliffPines = 4 }
local BANDQ = {
	Trees = { Entrance = 14, Mid = 16 }, Pines = { Entrance = 6, Mid = 14 }, Bushes = { Entrance = 14, Mid = 10 },
	Grass = { Entrance = 18, Mid = 12 }, Flowers = { Entrance = 24, Mid = 6 }, Rocks = { Entrance = 6, Mid = 6, Deep = 8 },
	Crystals = { Deep = 10 }, CliffPines = { Entrance = 6, Mid = 4 },
}
local BAND_ORDER = { "Entrance", "Mid", "Deep" }
local BAND_BOX = { Entrance = { -96, 96, -123, 40 }, Mid = { -70, 70, -211, -123 }, Deep = { -102, 102, -322, -211 } }
local function bandOf(z)
	if z > -123 then return "Entrance" elseif z > -211 then return "Mid" end
	return "Deep"
end
-- 웨이브 2c(W2-35) 자리 규칙 값. 문 중심은 Landmarks 의 RockGate·CrystalGate 중심이다
local DOORS = { { 0, -123 }, { 0, -211 } }
local DOOR_R = 18 -- 문 중심 반경 안에는 나무·소나무를 두지 않는다(문 기둥이 나무에 가리지 않게)
local LEAF_GAP = 2.5 -- 잎 경계 상자와 모든 OreSpawn 중심 사이 최소 수평 거리(HP 바가 잎에 가리지 않게)
-- 잎이 줄기 중심에서 가로세로로 뻗을 수 있는 가장 먼 거리(경계 상자 기준). 아래 BUILD 의 크기·위치 범위 최댓값으로 잡아 올린 값이라 어떤 회전에서도 넘지 않는다.
--   Trees: 곁 잎 중심 최대 3.2 + 곁 잎(한 변 ss <= 5.6, 높이 0.76 ss)의 반대각선 0.5 x 5.6 x sqrt(2 + 0.76^2) = 4.50 -> 7.7 (가운데 큰 잎은 0.5 x sqrt(2 x 9.4^2 + 6.39^2) = 7.38)
--   Pines: 맨 아래 층 한 변 최대 6.8 인 정사각형이 y 로 돌 때 가로세로 반폭 최대 0.5 x 6.8 x sqrt(2) = 4.81
local TREE_REACH, PINE_REACH = 7.7, 4.81
-- 종류별 규칙: patch = 패치 중심에서 최소 거리, road = 길 중심선, struct = 구조물, edge = 절벽(걷는 영역 가장자리) 안쪽 최소, edgeMax = 최대,
--   rad = 점유 반지름, gap = 간격 여유(두 개체 중심 사이 = 반지름 합 + 여유), leaf = 잎이 뻗는 최대 거리(OreSpawn 중심 거리 규칙), door = 문 중심 반경(W2-35)
--   Trees 는 잎 규칙(leaf)이 더해져 중층 자리가 12/16 으로 모자라서 edge 를 7 에서 5 로, gap 을 1.5 에서 1 로 줄였다(W2-35 가 허락한 여유 조정. edgeMax 는 그대로.
--   OreSpawn·길·구조물·마커·구조 지점·Z5b 금지 거리와 새 규칙 네 가지는 줄이지 않았다). 30개(입구 14 / 중층 16)가 모두 들어간다.
local RULE = {
	Trees = { patch = 14, road = 11, struct = 6, edge = 5, edgeMax = 40, rad = 4.6, gap = 1, leaf = TREE_REACH, door = DOOR_R },
	Pines = { patch = 12, road = 10, struct = 5, edge = 6, edgeMax = 40, rad = 3.4, gap = 1, leaf = PINE_REACH, door = DOOR_R },
	Bushes = { patch = 11.5, road = 9.5, struct = 4, edge = 4, rad = 2, gap = 0.8 },
	Grass = { patch = 11, road = 9.5, struct = 4, edge = 3.5, rad = 0.9, gap = 0.4 },
	Flowers = { patch = 11, road = 9.5, struct = 4, edge = 3.5, rad = 0.6, gap = 0.3 },
	Rocks = { patch = 12.5, road = 10, struct = 5, edge = 5, rad = 2.6, gap = 1 },
	Carts = { patch = 12, road = 10, struct = 5, edge = 5, rad = 3.4, gap = 1 },
	Crates = { patch = 11.5, road = 9.5, struct = 4, edge = 4, rad = 1.8, gap = 0.6 },
	Crystals = { patch = 13, road = 10, struct = 6, edge = 6, edgeMax = 30, rad = 2.8, gap = 4 },
	CliffPines = { cliff = true, patch = 3, road = 9, struct = 4, rad = 6, gap = 10 },
}
local CLUSTER = { Grass = { size = 3, rad = 2.6 }, Flowers = { size = 4, rad = 2.4 } }
-- 수레·상자는 앵커 창({ x, z, 반지름 })에서 시드로 뽑는다. 상자·통은 CRATE_TYPE 순서(상자, 통, 상자, 통, 상자, 통)로 만든다
local ANCHOR = {
	Carts = { { -20, -108, 5 }, { 20, -190, 5 } },
	Crates = { { -20, -108, 8 }, { -20, -108, 8 }, { -20, -108, 8 }, { 20, -190, 8 }, { 20, -190, 8 }, { 20, -190, 8 } },
}
local CRATE_TYPE = { "Crate", "Barrel", "Crate", "Barrel", "Crate", "Barrel" }
-- 절벽 위 소나무가 서는 모자(Cliffs.Caps)의 변 번호: 입구·광장 모자(잔디색)와 중층 모자(갈색)
local CAP_GROUP = {}
for _, e in ipairs({ 1, 2, 3, 4, 22, 23, 24, 25, 26 }) do CAP_GROUP[e] = "Entrance" end
for _, e in ipairs({ 5, 6, 7, 8, 18, 19, 20, 21 }) do CAP_GROUP[e] = "Mid" end
-- Z5b 예약(상자 반경 10, 큰 참나무 잎 아래 반지름 12, 첨탑 앞 원형 광장 반지름 15 + 4)과 북동 턱 24x24
local ZONES = { { -74, -22, 10 }, { 78, -100, 10 }, { -58, -186, 10 }, { 0, -314, 10 }, { -66, -26, 12 }, { 0, -304, 19 } }
local LEDGE = { 66, 90, -112, -88 }
local RESCUE_MIN, MARKER_MIN = 3.5, 5.5

-- ===== 장애물(Studio 에서 읽는다): 패치 중심, OreSpawn, 구조 지점, 마커·소켓 상자, 구조물 상자(Plaza·TempPhase1·Landmarks 의 모든 부품) =====
local function aabbOf(p)
	local c = { p.CFrame:GetComponents() }
	local s = p.Size
	return { c[1], c[3], 0.5 * (math.abs(c[4]) * s.X + math.abs(c[5]) * s.Y + math.abs(c[6]) * s.Z), 0.5 * (math.abs(c[10]) * s.X + math.abs(c[11]) * s.Y + math.abs(c[12]) * s.Z) }
end
local zone1 = zone1Root()
local ob = { patches = {}, spawns = {}, rescue = {}, markers = {}, structs = {} }
for _, pt in ipairs(LAYOUT.Patches) do ob.patches[#ob.patches + 1] = { pt[4], pt[5] } end
do
	local sf = zone1:FindFirstChild("OreSpawns")
	for _, d in ipairs(sf and sf:GetDescendants() or {}) do
		if d:IsA("BasePart") then ob.spawns[#ob.spawns + 1] = { d.Position.X, d.Position.Z } end
	end
	local zd = ServerStorage:FindFirstChild("ZoneData")
	local zdz = zd and zd:FindFirstChild("Zone1")
	local rf = zdz and zdz:FindFirstChild("Rescue")
	for _, d in ipairs(rf and rf:GetChildren() or {}) do
		if d:IsA("BasePart") then ob.rescue[#ob.rescue + 1] = { d.Position.X, d.Position.Z } end
	end
	for _, fname in ipairs({ "Markers", "Sockets" }) do
		local f = zdz and zdz:FindFirstChild(fname)
		for _, d in ipairs(f and f:GetChildren() or {}) do
			if d:IsA("BasePart") then ob.markers[#ob.markers + 1] = aabbOf(d) end
		end
	end
	for _, rname in ipairs({ "Plaza", "TempPhase1", "Landmarks" }) do
		local f = zone1:FindFirstChild(rname)
		for _, d in ipairs(f and f:GetDescendants() or {}) do
			if d:IsA("BasePart") then ob.structs[#ob.structs + 1] = aabbOf(d) end
		end
	end
end

-- ===== 거리 계산 =====
local POLY, ROAD = LAYOUT.Polygon, LAYOUT.Road
local function boxDist(b, x, z)
	local dx = math.max(math.abs(x - b[1]) - b[3], 0)
	local dz = math.max(math.abs(z - b[2]) - b[4], 0)
	return math.sqrt(dx * dx + dz * dz)
end
local function segDist(px, pz, ax, az, bx, bz)
	local dx, dz = bx - ax, bz - az
	local t = ((px - ax) * dx + (pz - az) * dz) / (dx * dx + dz * dz)
	if t < 0 then t = 0 elseif t > 1 then t = 1 end
	local qx, qz = ax + t * dx, az + t * dz
	return math.sqrt((px - qx) * (px - qx) + (pz - qz) * (pz - qz))
end
local function polyEdgeDist(x, z)
	local m, n = math.huge, #POLY
	for i = 1, n do
		local a, b = POLY[i], POLY[i % n + 1]
		local d = segDist(x, z, a[1], a[2], b[1], b[2])
		if d < m then m = d end
	end
	return m
end
local function roadDist(x, z)
	local m = math.huge
	for i = 1, #ROAD - 1 do
		local a, b = ROAD[i], ROAD[i + 1]
		local d = segDist(x, z, a[1], a[2], b[1], b[2])
		if d < m then m = d end
	end
	return m
end
local function nearestOf(list, x, z)
	local m = math.huge
	for i = 1, #list do
		local dx, dz = list[i][1] - x, list[i][2] - z
		local d = dx * dx + dz * dz
		if d < m then m = d end
	end
	return math.sqrt(m)
end
local function nearestBox(list, x, z)
	local m = math.huge
	for i = 1, #list do
		local d = boxDist(list[i], x, z)
		if d < m then m = d end
	end
	return m
end
local function inZone(x, z, pad)
	for _, c in ipairs(ZONES) do
		local dx, dz = x - c[1], z - c[2]
		if dx * dx + dz * dz < (c[3] + pad) * (c[3] + pad) then return true end
	end
	return x > LEDGE[1] - pad and x < LEDGE[2] + pad and z > LEDGE[3] - pad and z < LEDGE[4] + pad
end

-- 자리 하나가 규칙에 맞는가(값싼 검사부터). occ = 앞서 정한 자리 { x, z, 반지름 } 목록
local function okPoint(x, z, R, occ)
	if not R.cliff then
		if not inPoly(POLY, x, z) then return false end
		local ed = polyEdgeDist(x, z)
		if ed < R.edge or ed > (R.edgeMax or 1e9) then return false end
	end
	local pr = R.patch * R.patch
	for i = 1, #ob.patches do
		local dx, dz = ob.patches[i][1] - x, ob.patches[i][2] - z
		if dx * dx + dz * dz < pr then return false end
	end
	if roadDist(x, z) < R.road then return false end
	if R.door then -- 웨이브 2c(W2-35): 문 중심 반경 안에는 나무·소나무를 두지 않는다
		for i = 1, #DOORS do
			local dx, dz = DOORS[i][1] - x, DOORS[i][2] - z
			if dx * dx + dz * dz < R.door * R.door then return false end
		end
	end
	if inZone(x, z, 1) then return false end
	for i = 1, #ob.rescue do
		local dx, dz = ob.rescue[i][1] - x, ob.rescue[i][2] - z
		if dx * dx + dz * dz < RESCUE_MIN * RESCUE_MIN then return false end
	end
	for i = 1, #ob.markers do
		if boxDist(ob.markers[i], x, z) < MARKER_MIN then return false end
	end
	local sm = R.struct
	for i = 1, #ob.structs do
		local b = ob.structs[i]
		local dx = math.abs(x - b[1]) - b[3]
		if dx < sm then
			local dz = math.abs(z - b[2]) - b[4]
			if dz < sm then
				dx, dz = math.max(dx, 0), math.max(dz, 0)
				if dx * dx + dz * dz < sm * sm then return false end
			end
		end
	end
	if R.leaf then -- 웨이브 2c(W2-35): 잎이 OreSpawn 위를 덮지 않게(가로나 세로 한쪽이 잎 최대 거리 + LEAF_GAP 이상)
		local need = R.leaf + LEAF_GAP
		for i = 1, #ob.spawns do
			local s = ob.spawns[i]
			if math.abs(s[1] - x) < need and math.abs(s[2] - z) < need then return false end
		end
	end
	for i = 1, #occ do
		local o = occ[i]
		local dx, dz = o[1] - x, o[2] - z
		local need = R.rad + o[3] + R.gap
		if dx * dx + dz * dz < need * need then return false end
	end
	return true
end

-- ===== 자리 뽑기 =====
local MAXTRY = 8000
local function genBands(kind, rng, occ)
	local R, cl, out, tries = RULE[kind], CLUSTER[kind], {}, 0
	for _, band in ipairs(BAND_ORDER) do
		local want = BANDQ[kind][band]
		if want then
			local box, got, t = BAND_BOX[band], 0, 0
			while got < want and t < MAXTRY do
				t += 1
				if t % 200 == 0 and os.clock() > DEADLINE then error("watchdog: props " .. kind) end
				local x, z = rng:NextNumber(box[1], box[2]), rng:NextNumber(box[3], box[4])
				if okPoint(x, z, R, occ) then
					got += 1
					out[#out + 1] = { x = x, z = z, band = band }
					occ[#occ + 1] = { x, z, R.rad }
					if cl then
						local made, tr, wantMore = 0, 0, math.min(cl.size - 1, want - got)
						while made < wantMore and tr < 30 do
							tr += 1
							local a, d = rng:NextNumber(0, 6.2832), rng:NextNumber(0.9, cl.rad)
							local x2, z2 = x + d * math.cos(a), z + d * math.sin(a)
							if okPoint(x2, z2, R, occ) then
								made += 1
								got += 1
								out[#out + 1] = { x = x2, z = z2, band = band }
								occ[#occ + 1] = { x2, z2, R.rad }
							end
						end
					end
				end
			end
			tries += t
			if got < want then out.short = (out.short or "") .. string.format(" %s %d/%d", band, got, want) end
		end
	end
	out.tries = tries
	return out
end
local function genAnchored(kind, rng, occ)
	local R, out, tries = RULE[kind], {}, 0
	for i, a in ipairs(ANCHOR[kind]) do
		local t, placed = 0, false
		while not placed and t < 600 do
			t += 1
			if t % 100 == 0 and os.clock() > DEADLINE then error("watchdog: props " .. kind) end
			local ang, d = rng:NextNumber(0, 6.2832), a[3] * math.sqrt(rng:NextNumber(0, 1))
			local x, z = a[1] + d * math.cos(ang), a[2] + d * math.sin(ang)
			if okPoint(x, z, R, occ) then
				placed = true
				out[#out + 1] = { x = x, z = z, band = bandOf(z) }
				occ[#occ + 1] = { x, z, R.rad }
			end
		end
		tries += t
		if not placed then out.short = (out.short or "") .. " 앵커" .. i end
	end
	out.tries = tries
	return out
end
-- 절벽 위 소나무 높이(W2-35): (x, z) 를 덮는 Cliffs 부품(콜라이더·면 장식·모자·투명 벽) 가운데 가장 높은 윗면의 높이.
--   세로 직선(x, z 고정)과 회전한 상자의 교차 구간 끝으로 잰다. 덮는 부품이 없으면(고른 모자가 늘 덮으므로 일어나지 않는다) fallback 을 돌려준다.
local function cliffTop(x, z, fallback)
	local best = -math.huge
	local cliffsF = zone1:FindFirstChild("Cliffs")
	for _, d in ipairs(cliffsF and cliffsF:GetDescendants() or {}) do
		if d:IsA("BasePart") then
			local cf, hs = d.CFrame, d.Size * 0.5
			local o = cf:PointToObjectSpace(Vector3.new(x, 0, z))
			local dr = cf:VectorToObjectSpace(Vector3.new(0, 1, 0))
			local oa, da, ha = { o.X, o.Y, o.Z }, { dr.X, dr.Y, dr.Z }, { hs.X, hs.Y, hs.Z }
			local t0, t1, hit = -math.huge, math.huge, true
			for i = 1, 3 do
				if math.abs(da[i]) < 1e-9 then
					if math.abs(oa[i]) > ha[i] + 1e-6 then hit = false break end
				else
					local a, b = (-ha[i] - oa[i]) / da[i], (ha[i] - oa[i]) / da[i]
					if a > b then a, b = b, a end
					if a > t0 then t0 = a end
					if b < t1 then t1 = b end
				end
			end
			if hit and t0 <= t1 + 1e-6 and t1 > best then best = t1 end
		end
	end
	return best > -math.huge and best or fallback
end
local function genCliff(rng, occ)
	local R, out, tries = RULE.CliffPines, {}, 0
	local groups = { Entrance = {}, Mid = {} }
	for _, c in ipairs(zone1.Cliffs.Caps:GetChildren()) do
		local e = tonumber(string.match(c.Name, "^Cap_(%d+)_"))
		local g = e and CAP_GROUP[e]
		if g then table.insert(groups[g], c) end
	end
	for _, g in ipairs({ "Entrance", "Mid" }) do
		table.sort(groups[g], function(a, b) return a.Name < b.Name end)
		local want, got, t, used = BANDQ.CliffPines[g], 0, 0, {}
		while got < want and t < 800 do
			t += 1
			if t % 100 == 0 and os.clock() > DEADLINE then error("watchdog: props CliffPines") end
			local c = groups[g][rng:NextInteger(1, #groups[g])]
			if not used[c] then
				local u = rng:NextNumber(-c.Size.X / 2 + 4, c.Size.X / 2 - 4)
				local w = rng:NextNumber(0, 4)
				local wp = c.CFrame:PointToWorldSpace(Vector3.new(u, c.Size.Y / 2, w))
				if okPoint(wp.X, wp.Z, R, occ) then
					used[c] = true
					got += 1
					local top = cliffTop(wp.X, wp.Z, wp.Y) -- 옆 절벽이 더 높으면 그 윗면에 선다(오차 안이면 고른 모자 윗면 그대로)
					out[#out + 1] = { x = wp.X, y = (top > wp.Y + 1e-3) and top or wp.Y, z = wp.Z, band = g }
					occ[#occ + 1] = { wp.X, wp.Z, R.rad }
				end
			end
		end
		tries += t
		if got < want then out.short = (out.short or "") .. string.format(" %s %d/%d", g, got, want) end
	end
	out.tries = tries
	return out
end
local function generate(kind, occ)
	local rng = Random.new(1501 + KIDX[kind])
	local list
	if kind == "Carts" or kind == "Crates" then
		list = genAnchored(kind, rng, occ)
	elseif kind == "CliffPines" then
		list = genCliff(rng, occ)
	else
		list = genBands(kind, rng, occ)
	end
	return list, rng
end

-- ===== 개체 만들기 =====
local function newModel(folder, name)
	local m = Instance.new("Model")
	m.Name = name
	m.ModelStreamingMode = ATOMIC
	m.Parent = folder
	return m
end
local function finish(m) m.PrimaryPart = m:FindFirstChildWhichIsA("BasePart") end
local function frame(p, rng) return CFrame.new(p.x, p.y or Y0, p.z) * CFrame.Angles(0, rad(rng:NextNumber(0, 360)), 0) end
local function tilt(rng, a) return CFrame.Angles(rad(rng:NextNumber(-a, a)), rad(rng:NextNumber(0, 90)), rad(rng:NextNumber(-a, a))) end
local function leaf(rng) return "Leaf" .. rng:NextInteger(1, 4) end
local BUILD = {}
BUILD.Trees = function(folder, i, p, rng)
	local m = newModel(folder, string.format("Tree_%02d", i))
	local fr = frame(p, rng)
	local th, tw = rng:NextNumber(4.4, 5.8), rng:NextNumber(1.5, 2)
	P(m, "Trunk", V(tw, th, tw), fr * CFrame.new(0, th / 2 - 0.05, 0), "Trunk")
	local cs = rng:NextNumber(7.2, 9.4)
	local ch = cs * 0.68
	local cy = th + ch / 2 - 1
	P(m, "Crown", V(cs, ch, cs), fr * CFrame.new(0, cy, 0) * tilt(rng, 8), leaf(rng), { shadow = cs >= 8 })
	for j = 1, 3 do
		local ss = rng:NextNumber(4, 5.6)
		local ang = rad((j - 1) * 120 + rng:NextNumber(-25, 25))
		local rr = rng:NextNumber(2.4, 3.2)
		P(m, "Leaf" .. j, V(ss, ss * 0.76, ss), fr * CFrame.new(rr * math.cos(ang), cy + rng:NextNumber(-1.2, 1.6), rr * math.sin(ang)) * tilt(rng, 12), leaf(rng))
	end
	finish(m)
end
local function buildPine(folder, name, p, rng, s)
	local m = newModel(folder, name)
	local fr = frame(p, rng)
	P(m, "Trunk", V(1.2 * s, 3.2 * s, 1.2 * s), fr * CFrame.new(0, 1.6 * s - 0.05, 0), "Trunk")
	local w1 = rng:NextNumber(5.8, 6.8) * s
	local c1 = rng:NextInteger(0, 1)
	local tiers = { { w1, 3 * s, 3.4 * s }, { w1 * 0.72, 2.8 * s, 5.6 * s }, { w1 * 0.46, 2.6 * s, 7.7 * s } }
	for t, d in ipairs(tiers) do
		P(m, "Tier" .. t, V(d[1], d[2], d[1]), fr * CFrame.new(0, d[3], 0) * CFrame.Angles(0, rad(rng:NextNumber(0, 90)), 0), "Pine" .. ((c1 + t) % 2 + 1))
	end
	finish(m)
end
BUILD.Pines = function(folder, i, p, rng) buildPine(folder, string.format("Pine_%02d", i), p, rng, 1) end
BUILD.CliffPines = function(folder, i, p, rng) buildPine(folder, string.format("CliffPine_%02d", i), p, rng, 1.6) end
BUILD.Bushes = function(folder, i, p, rng)
	local m = newModel(folder, string.format("Bush_%02d", i))
	local fr = frame(p, rng)
	local a = rng:NextNumber(2.8, 3.8)
	P(m, "BushA", V(a, a * 0.66, a), fr * CFrame.new(0, a * 0.33 - 0.05, 0) * tilt(rng, 8), leaf(rng))
	local b = a * rng:NextNumber(0.6, 0.78)
	local ang = rng:NextNumber(0, 6.283)
	P(m, "BushB", V(b, b * 0.7, b), fr * CFrame.new(a * 0.42 * math.cos(ang), b * 0.35 - 0.05, a * 0.42 * math.sin(ang)) * tilt(rng, 10), leaf(rng))
	finish(m)
end
BUILD.Grass = function(folder, i, p, rng)
	local m = newModel(folder, string.format("GrassTuft_%02d", i))
	local fr = frame(p, rng)
	for j = 1, 3 do
		local h = rng:NextNumber(1.7, 2.7)
		local ang = rad((j - 1) * 120 + rng:NextNumber(-30, 30))
		local rr, lean = rng:NextNumber(0.2, 0.5), rng:NextNumber(10, 24)
		local bf = fr * CFrame.new(rr * math.cos(ang), 0, rr * math.sin(ang)) * CFrame.Angles(0, rad(rng:NextNumber(0, 180)), rad(rng:NextNumber(-lean, lean)))
		P(m, "Blade" .. j, V(0.38, h, 0.8), bf * CFrame.new(0, h / 2 - 0.05, 0), "Tuft")
	end
	finish(m)
end
local FLOWER_COLORS = { "FlowerY", "FlowerP", "FlowerW", "FlowerB" }
BUILD.Flowers = function(folder, i, p, rng)
	local m = newModel(folder, string.format("Flower_%02d", i))
	local fr = frame(p, rng)
	local hs = rng:NextNumber(1.3, 2)
	P(m, "Stem", V(0.22, hs, 0.22), fr * CFrame.new(0, hs / 2 - 0.05, 0), "Stem")
	P(m, "Head", V(0.95, 0.95, 0.95), fr * CFrame.new(0, hs + 0.25, 0) * CFrame.Angles(rad(45), 0, rad(45)), FLOWER_COLORS[rng:NextInteger(1, 4)])
	finish(m)
end
local ROCK_COLORS = { Entrance = { "CliffA", "CliffB" }, Mid = { "CliffMidA", "CliffMidB" }, Deep = { "CliffDeepA", "CliffDeepB" } }
BUILD.Rocks = function(folder, i, p, rng)
	local m = newModel(folder, string.format("Rock_%02d", i))
	local fr = frame(p, rng)
	local cols = ROCK_COLORS[p.band]
	local sx, sy, sz = rng:NextNumber(3.2, 5), rng:NextNumber(2.2, 3.4), rng:NextNumber(3, 4.4)
	P(m, "Boulder", V(sx, sy, sz), fr * CFrame.new(0, sy / 2 - 0.35, 0) * tilt(rng, 8), cols[1])
	local cx, cy, cz = rng:NextNumber(1.6, 2.4), rng:NextNumber(1.2, 1.8), rng:NextNumber(1.6, 2.2)
	local off, ang = sx * 0.5 + 0.2, rng:NextNumber(0, 6.283)
	P(m, "Chip", V(cx, cy, cz), fr * CFrame.new(off * math.cos(ang), cy / 2 - 0.25, off * math.sin(ang)) * tilt(rng, 10), cols[2])
	finish(m)
end
BUILD.Carts = function(folder, i, p, rng)
	local m = newModel(folder, string.format("Cart_%02d", i))
	local fr = frame(p, rng)
	P(m, "Body", V(3.6, 1.5, 2.4), fr * CFrame.new(0, 1.65, 0), "Red")
	P(m, "RimN", V(3.8, 0.25, 0.25), fr * CFrame.new(0, 2.45, -1.2), "Gold")
	P(m, "RimS", V(3.8, 0.25, 0.25), fr * CFrame.new(0, 2.45, 1.2), "Gold")
	P(m, "RimE", V(0.25, 0.25, 2.6), fr * CFrame.new(1.8, 2.45, 0), "Gold")
	P(m, "RimW", V(0.25, 0.25, 2.6), fr * CFrame.new(-1.8, 2.45, 0), "Gold")
	local k = 0
	for _, wx in ipairs({ -1.1, 1.1 }) do
		for _, wz in ipairs({ -1.35, 1.35 }) do
			k += 1
			P(m, "Wheel" .. k, V(0.3, 1.5, 1.5), fr * CFrame.new(wx, 0.75, wz) * CFrame.Angles(0, rad(90), 0), "Wheel", { shape = "Cylinder" })
		end
	end
	local ore = (p.band == "Mid") and { "OreCoal", "OreCoalLight" } or { "OreStone", "OreStoneLight" }
	P(m, "Ore1", V(1.1, 0.9, 1.1), fr * CFrame.new(-0.7, 2.7, 0.2) * tilt(rng, 20), ore[1])
	P(m, "Ore2", V(0.9, 0.8, 0.9), fr * CFrame.new(0.8, 2.65, -0.3) * tilt(rng, 20), ore[2])
	finish(m)
end
BUILD.Crates = function(folder, i, p, rng)
	local ty, n = CRATE_TYPE[i], 0
	for j = 1, i do
		if CRATE_TYPE[j] == ty then n += 1 end
	end
	local m = newModel(folder, string.format("%s_%02d", ty, n))
	local fr = frame(p, rng)
	if ty == "Barrel" then
		D(m, "Barrel", 1.9, 2.5, fr * CFrame.new(0, 1.2, 0), "Wood", {})
		D(m, "Band", 2.05, 0.3, fr * CFrame.new(0, 1.4, 0), "Gold", {})
	else
		local s = rng:NextNumber(1.9, 2.4)
		P(m, "Crate", V(s, s, s), fr * CFrame.new(0, s / 2 - 0.05, 0), "WoodLight")
		P(m, "Band", V(s + 0.2, 0.3, s + 0.2), fr * CFrame.new(0, s * 0.75, 0), "WoodDark")
	end
	finish(m)
end
BUILD.Crystals = function(folder, i, p, rng)
	local m = newModel(folder, string.format("Crystal_%02d", i))
	local fr = frame(p, rng)
	local h1, h2 = rng:NextNumber(6, 8.6), rng:NextNumber(4.3, 5.9)
	local b1 = fr * CFrame.Angles(0, 0, rad(rng:NextNumber(-10, 10)))
	P(m, "Spike1", V(1.9, h1, 1.9), b1 * CFrame.new(0, h1 / 2 - 0.1, 0), "Crystal")
	local b2 = fr * CFrame.new(1.7, 0, 0.6) * CFrame.Angles(rad(rng:NextNumber(-12, 12)), 0, rad(-rng:NextNumber(14, 24)))
	P(m, "Spike2", V(1.3, h2, 1.3), b2 * CFrame.new(0, h2 / 2 - 0.1, 0), "Crystal")
	P(m, "Tip", V(1.2, 1.2, 1.2), b1 * CFrame.new(0, h1 + 0.3, 0) * CFrame.Angles(rad(45), 0, rad(45)), "CrystalTip", { material = Enum.Material.Neon })
	finish(m)
end

-- ===== 점검 =====
-- 개체 목록 { x, z }(모델 PrimaryPart 위치)의 최소 거리와 브리프 최소(OreSpawn 3, 길 9, 구조물 4, 마커 5, 구조 지점 3, Z5b 구역) 위반 수
local function verifyObjs(objs)
	local bad = { ore = 0, road = 0, struct = 0, marker = 0, rescue = 0, zone = 0 }
	local mn = { ore = math.huge, road = math.huge, struct = math.huge, marker = math.huge, rescue = math.huge }
	for _, o in ipairs(objs) do
		local x, z = o[1], o[2]
		local d1, d2, d3, d4, d5 = nearestOf(ob.spawns, x, z), roadDist(x, z), nearestBox(ob.structs, x, z), nearestBox(ob.markers, x, z), nearestOf(ob.rescue, x, z)
		mn.ore, mn.road, mn.struct, mn.marker, mn.rescue = math.min(mn.ore, d1), math.min(mn.road, d2), math.min(mn.struct, d3), math.min(mn.marker, d4), math.min(mn.rescue, d5)
		if d1 < 3 then bad.ore += 1 end
		if d2 < 9 then bad.road += 1 end
		if d3 < 4 then bad.struct += 1 end
		if d4 < 5 then bad.marker += 1 end
		if d5 < 3 then bad.rescue += 1 end
		if inZone(x, z, 0) then bad.zone += 1 end
	end
	return bad, mn
end
local function objsOf(folder)
	local objs = {}
	for _, m in ipairs(folder:GetChildren()) do
		local pp = m:IsA("Model") and m.PrimaryPart
		if pp then objs[#objs + 1] = { pp.Position.X, pp.Position.Z } end
	end
	return objs
end
local function partStats(folder)
	local nObj, nParts, nShadow, nBadShadow, nNeon = 0, 0, 0, 0, 0
	for _, m in ipairs(folder:GetChildren()) do
		nObj += 1
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				nParts += 1
				if d.Material == Enum.Material.Neon then nNeon += 1 end
				if d.CastShadow then
					nShadow += 1
					if math.max(d.Size.X, d.Size.Y, d.Size.Z) < 8 then nBadShadow += 1 end
				end
			end
		end
	end
	return nObj, nParts, nShadow, nBadShadow, nNeon
end
local function dupNames(root)
	local dup = 0
	for _, d in ipairs(root:GetDescendants()) do
		local seen = {}
		for _, c in ipairs(d:GetChildren()) do
			if seen[c.Name] then dup += 1 end
			seen[c.Name] = true
		end
	end
	return dup
end
local function fmtMin(v) return v == math.huge and "-" or string.format("%.1f", v) end
local function f2(v) return v == math.huge and "-" or string.format("%.2f", v) end
-- 새 규칙(W2-35) 점검 도우미: 모두 만들어진 부품으로 잰다
-- 잎 부품(줄기 Trunk 를 뺀 부품)의 가로세로 경계 상자와 모든 OreSpawn 중심 사이 최소 수평 거리, 가장 가까운 부품 이름
local function leafSpawnMin(folder)
	local best, who = math.huge, "-"
	for _, m in ipairs(folder:GetChildren()) do
		for _, d in ipairs(m:GetChildren()) do
			if d:IsA("BasePart") and d.Name ~= "Trunk" then
				local b = aabbOf(d)
				for i = 1, #ob.spawns do
					local dx = math.max(math.abs(ob.spawns[i][1] - b[1]) - b[3], 0)
					local dz = math.max(math.abs(ob.spawns[i][2] - b[2]) - b[4], 0)
					local dd = math.sqrt(dx * dx + dz * dz)
					if dd < best then best, who = dd, m.Name .. "/" .. d.Name end
				end
			end
		end
	end
	return best, who
end
-- 문 중심에서 개체 중심(PrimaryPart)까지 최소 거리
local function doorMin(folder)
	local best, who = math.huge, "-"
	for _, m in ipairs(folder:GetChildren()) do
		local pp = m:IsA("Model") and m.PrimaryPart
		if pp then
			for i = 1, #DOORS do
				local d = math.sqrt((pp.Position.X - DOORS[i][1]) ^ 2 + (pp.Position.Z - DOORS[i][2]) ^ 2)
				if d < best then best, who = d, m.Name end
			end
		end
	end
	return best, who
end
-- 길 중심선에서 개체 중심(PrimaryPart)까지 최소 거리
local function roadMinOf(folder)
	local best, who = math.huge, "-"
	for _, m in ipairs(folder:GetChildren()) do
		local pp = m:IsA("Model") and m.PrimaryPart
		if pp then
			local d = roadDist(pp.Position.X, pp.Position.Z)
			if d < best then best, who = d, m.Name end
		end
	end
	return best, who
end
-- 종류 하나의 새 규칙 점검. 반환: 통과 여부, 글(규칙 대상이 아니면 nil)
local function ruleReport(k, folder)
	if k == "Trees" or k == "Pines" then
		local d1, w1 = leafSpawnMin(folder)
		local d2, w2 = doorMin(folder)
		return d1 >= LEAF_GAP - 1e-3 and d2 >= DOOR_R - 1e-3,
			string.format("%s 잎 경계 상자 - OreSpawn(%d) 최소 수평 거리 %s(%s, 기준 >= %.1f), 문 중심 최소 거리 %s(%s, 기준 >= %d)", k, #ob.spawns, f2(d1), w1, LEAF_GAP, f2(d2), w2, DOOR_R)
	elseif k == "Grass" or k == "Flowers" then
		local need = (k == "Flowers") and RULE.Flowers.road or 9
		local r, w = roadMinOf(folder)
		local note = (k == "Flowers") and "꽃 PrimaryPart(줄기)는 자리 그대로라 자리 규칙값" or "풀 PrimaryPart(풀잎 하나)는 자리에서 벗어날 수 있어 브리프 최소값"
		return r >= need - 1e-3, string.format("%s 길 중심선 최소 거리(PrimaryPart) %s(%s, 기준 >= %.1f = %s. 자리 규칙은 %.1f)", k, f2(r), w, need, note, RULE[k].road)
	elseif k == "CliffPines" then
		local lo, hi, n = math.huge, -math.huge, 0
		for _, m in ipairs(folder:GetChildren()) do
			local tr = m:FindFirstChild("Trunk")
			if tr then
				n += 1
				local bottom = tr.Position.Y - tr.Size.Y / 2
				local g = bottom - cliffTop(tr.Position.X, tr.Position.Z, bottom)
				lo, hi = math.min(lo, g), math.max(hi, g)
			end
		end
		return n == KCOUNT.CliffPines and lo >= -0.05 - 1e-3 and hi <= 0.05 + 1e-3,
			string.format("CliffPines %d그루 줄기 바닥 - 그 자리 최고 윗면 최소 %.3f 최대 %.3f (기준 |차이| <= 0.05. 소품은 모두 바닥을 0.05 묻는다)", n, lo, hi)
	end
	return true, nil
end
-- 자리(중심) 기준 값(만들기 전 dry 와 만든 뒤 둘 다 쓴다). list = { { x, z, y } ... }
local function centerReport(k, list)
	local R = RULE[k]
	if k == "Trees" or k == "Pines" then
		local doorMn, cheb = math.huge, math.huge
		for _, p in ipairs(list) do
			for i = 1, #DOORS do doorMn = math.min(doorMn, math.sqrt((p.x - DOORS[i][1]) ^ 2 + (p.z - DOORS[i][2]) ^ 2)) end
			for i = 1, #ob.spawns do cheb = math.min(cheb, math.max(math.abs(ob.spawns[i][1] - p.x), math.abs(ob.spawns[i][2] - p.z))) end
		end
		return string.format("(자리) 문 중심 최소 거리 %s(>= %d), OreSpawn 까지 가로·세로 중 큰 쪽 최소 %s(>= 잎 최대 거리 %.2f + %.1f = %.2f)", f2(doorMn), DOOR_R, f2(cheb), R.leaf, LEAF_GAP, R.leaf + LEAF_GAP)
	elseif k == "Grass" or k == "Flowers" then
		local mn = math.huge
		for _, p in ipairs(list) do mn = math.min(mn, roadDist(p.x, p.z)) end
		return string.format("(자리) 길 중심선 최소 거리 %s(>= %.1f)", f2(mn), R.road)
	elseif k == "CliffPines" then
		local mx = 0
		for _, p in ipairs(list) do mx = math.max(mx, math.abs(p.y - cliffTop(p.x, p.z, p.y))) end
		return string.format("(자리) 절벽 소나무 자리 높이와 그 자리 최고 윗면의 차이 최대 %.3f(= 0)", mx)
	end
	return nil
end

local kind = ARGS.kind
local props = zone1:FindFirstChild("Props")
if kind == "verify" then
	if not props then return "FAIL Props 폴더가 없다" end
	local tObj, tParts, tShadow, tBad, tNeon, allObjs = 0, 0, 0, 0, 0, {}
	local nRuleFail = 0
	for _, k in ipairs(KINDS) do
		local f = props:FindFirstChild(k)
		if not f then
			log("FAIL %s 폴더 없음", k)
		else
			local nObj, nParts, nShadow, nBadShadow, nNeon = partStats(f)
			tObj, tParts, tShadow, tBad, tNeon = tObj + nObj, tParts + nParts, tShadow + nShadow, tBad + nBadShadow, tNeon + nNeon
			local objs = objsOf(f)
			local bad, mn = verifyObjs(objs)
			for _, o in ipairs(objs) do allObjs[#allObjs + 1] = o end
			log("%s: 개체 %d(기대 %d) 부품 %d(기대 %d) 그림자 켠 %d(8 미만인데 켠 %d) Neon %d / 최소 거리 OreSpawn %s 길 %s 구조물 %s 마커 %s 구조지점 %s / 위반 ore %d road %d struct %d marker %d rescue %d zone %d",
				k, nObj, KCOUNT[k], nParts, KCOUNT[k] * KPARTS[k], nShadow, nBadShadow, nNeon, fmtMin(mn.ore), fmtMin(mn.road), fmtMin(mn.struct), fmtMin(mn.marker), fmtMin(mn.rescue),
				bad.ore, bad.road, bad.struct, bad.marker, bad.rescue, bad.zone)
			local okR, txtR = ruleReport(k, f)
			if txtR then
				log("  %s 규칙(W2-35) %s", okR and "PASS" or "FAIL", txtR)
				if not okR then nRuleFail += 1 end
			end
		end
	end
	local extra = {}
	for _, c in ipairs(props:GetChildren()) do
		if not KIDX[c.Name] then extra[#extra + 1] = c.Name end
	end
	local b1, nContract = assertContract(props)
	local b2, nExt = assertNoExternalAssets(props)
	local hash, count = snapshot(props)
	log("Props 합계: 개체 %d(기대 182), 부품 %d(기대 572, 승인 범위 543~601), 그림자 켠 %d, 8 미만인데 켠 %d, Neon %d, 새 규칙(W2-35) 점검 실패 %d", tObj, tParts, tShadow, tBad, tNeon, nRuleFail)
	log("모르는 하위 폴더 %d, 이름 중복 %d, 계약 위반 %d(검사 %d 부품), 외부 에셋·허용 밖 클래스 %d(검사 %d), snapshot %s (인스턴스 %d)", #extra, dupNames(props), #b1, nContract, #b2, nExt, tostring(hash), count)
	for i = 1, math.min(#b1, 6) do log("  계약: %s", b1[i]) end
	for i = 1, math.min(#b2, 6) do log("  에셋: %s", b2[i]) end
	return table.concat(LOG, "\n")
end
assert(KIDX[kind] ~= nil, "알 수 없는 종류: " .. tostring(kind))

-- 우선순위가 앞선 종류의 자리를 계산해(만들지 않는다) 피할 자리 목록을 만든 뒤, 이 종류의 자리를 뽑는다
local occ = {}
for i = 1, PIDX[kind] - 1 do generate(PRIORITY[i], occ) end
local list, rng = generate(kind, occ)
local byBand = { Entrance = 0, Mid = 0, Deep = 0 }
for _, p in ipairs(list) do byBand[p.band] += 1 end
log("자리 %s: %d개(기대 %d), 구역별 입구 %d / 중층 %d / 심층 %d, 뽑기 시도 %d%s", kind, #list, KCOUNT[kind], byBand.Entrance, byBand.Mid, byBand.Deep, list.tries or 0, list.short and (", 모자란 곳:" .. list.short) or "")
if ARGS.dry then
	local bad, mn = verifyObjs((function() local t = {} for _, p in ipairs(list) do t[#t + 1] = { p.x, p.z } end return t end)())
	log("(자리만 계산) 최소 거리 OreSpawn %s 길 %s 구조물 %s 마커 %s 구조지점 %s / 위반 ore %d road %d struct %d marker %d rescue %d zone %d, 경과 %.2f초",
		fmtMin(mn.ore), fmtMin(mn.road), fmtMin(mn.struct), fmtMin(mn.marker), fmtMin(mn.rescue), bad.ore, bad.road, bad.struct, bad.marker, bad.rescue, bad.zone, os.clock() - (DEADLINE - 5))
	local cr = centerReport(kind, list)
	if cr then log(cr) end
	return table.concat(LOG, "\n")
end

kitBegin("50_props:" .. kind, KCOUNT[kind] * KPARTS[kind])
if not props then
	props = Instance.new("Folder")
	props.Name = "Props"
	props:SetAttribute("BuildKit", "50_props")
	props.Parent = zone1
end
local folder = rebuild(props, kind, "50_props")
for i, p in ipairs(list) do BUILD[kind](folder, i, p, rng) end
folder.Parent = props
kitEnd()

-- 자체 점검(방금 만든 폴더를 Studio 에서 다시 읽는다)
local nObj, nParts, nShadow, nBadShadow, nNeon = partStats(folder)
local bad, mn = verifyObjs(objsOf(folder))
local b1, nContract = assertContract(folder)
local b2, nExt = assertNoExternalAssets(folder)
local hash, count = snapshot(folder)
log("%s 개체 %d(기대 %d), 부품 %d(기대 %d), 그림자 켠 %d(최대 치수 8 미만인데 켠 %d), Neon %d, 이름 중복 %d", kind, nObj, KCOUNT[kind], nParts, KCOUNT[kind] * KPARTS[kind], nShadow, nBadShadow, nNeon, dupNames(folder))
log("최소 거리 OreSpawn %s(>=3) 길 %s(>=9) 구조물 %s(>=4) 마커 %s(>=5) 구조지점 %s(>=3), 위반 ore %d road %d struct %d marker %d rescue %d zone %d", fmtMin(mn.ore), fmtMin(mn.road), fmtMin(mn.struct), fmtMin(mn.marker), fmtMin(mn.rescue), bad.ore, bad.road, bad.struct, bad.marker, bad.rescue, bad.zone)
log("계약 위반 %d(검사 %d 부품), 외부 에셋·허용 밖 클래스 %d(검사 %d), snapshot %s (인스턴스 %d), 경과 %.2f초", #b1, nContract, #b2, nExt, tostring(hash), count, os.clock() - (DEADLINE - 5))
local okR, txtR = ruleReport(kind, folder)
if txtR then log("%s 규칙(W2-35) %s", okR and "PASS" or "FAIL", txtR) end
local crc = centerReport(kind, list)
if crc then log(crc) end
for i = 1, math.min(#b1, 6) do log("  계약: %s", b1[i]) end
for i = 1, math.min(#b2, 6) do log("  에셋: %s", b2[i]) end
return table.concat(LOG, "\n")
