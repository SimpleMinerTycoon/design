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
-- 종류별 규칙: patch = 패치 중심에서 최소 거리, road = 길 중심선, struct = 구조물, edge = 절벽(걷는 영역 가장자리) 안쪽 최소, edgeMax = 최대,
--   rad = 점유 반지름, gap = 간격 여유(두 개체 중심 사이 = 반지름 합 + 여유)
local RULE = {
	Trees = { patch = 14, road = 11, struct = 6, edge = 7, edgeMax = 40, rad = 4.6, gap = 1.5 },
	Pines = { patch = 12, road = 10, struct = 5, edge = 6, edgeMax = 40, rad = 3.4, gap = 1 },
	Bushes = { patch = 11.5, road = 9.5, struct = 4, edge = 4, rad = 2, gap = 0.8 },
	Grass = { patch = 11, road = 9, struct = 4, edge = 3.5, rad = 0.9, gap = 0.4 },
	Flowers = { patch = 11, road = 9, struct = 4, edge = 3.5, rad = 0.6, gap = 0.3 },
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
					out[#out + 1] = { x = wp.X, y = wp.Y, z = wp.Z, band = g }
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

local kind = ARGS.kind
local props = zone1:FindFirstChild("Props")
if kind == "verify" then
	if not props then return "FAIL Props 폴더가 없다" end
	local tObj, tParts, tShadow, tBad, tNeon, allObjs = 0, 0, 0, 0, 0, {}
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
		end
	end
	local extra = {}
	for _, c in ipairs(props:GetChildren()) do
		if not KIDX[c.Name] then extra[#extra + 1] = c.Name end
	end
	local b1, nContract = assertContract(props)
	local b2, nExt = assertNoExternalAssets(props)
	local hash, count = snapshot(props)
	log("Props 합계: 개체 %d(기대 182), 부품 %d(기대 572, 승인 범위 543~601), 그림자 켠 %d, 8 미만인데 켠 %d, Neon %d", tObj, tParts, tShadow, tBad, tNeon)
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
for i = 1, math.min(#b1, 6) do log("  계약: %s", b1[i]) end
for i = 1, math.min(#b2, 6) do log("  에셋: %s", b2[i]) end
return table.concat(LOG, "\n")
