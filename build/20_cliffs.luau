--!nocheck
-- 20_cliffs.luau : 존 1 절벽 경계 키트 (디자인팀, 웨이브 1 T05)
-- 만드는 것(Workspace.Zone1.Cliffs, 이 폴더만 지우고 다시 만든다. 레벨 디자인 §2.5, 부록 C):
--   Colliders: 변 조각 박스(변을 약 24스터드씩 나눈 70조각) + 볼록 꼭짓점 모서리 박스. 태그 Cliff, CanCollide + CanQuery
--   Faces: 면 장식 140 (조각마다 회전 블록 2: 암석 덩어리 + 밝은 지층 줄무늬). 충돌·질의 없는 장식
--   Caps: 모자 70 (광장·입구는 잔디색, 그 밖은 바위색). 충돌·질의 없는 장식
--   Barriers: BUILD_CONSTRUCTION_FENCE 이면 공사 울타리 뒤 투명 벽 2 (태그 BarrierOnly 하나만, CanCollide true + CanQuery false)
-- 높이: 광장 26, 입구 30, 중층 38, 심층 46, 문 옆 짧은 벽 +4, 북쪽 벽 54, 조각마다 ±3 (결정적 산술, 난수 없음).
-- 충돌 박스는 걸을 수 있는 폴리곤 바깥에 붙인다(안쪽 면이 변과 맞닿음). 오목(reflex) 꼭짓점에서는 조각 끝을 늘이지 않는다
--   (늘이면 문 목처럼 좁은 곳으로 박스가 튀어나와 걷는 폭이 줄어든다). 볼록 꼭짓점은 4스터드씩 늘려 겹치고 모서리 박스로 메운다.
-- 자체 점검: 변 중점 바깥 2스터드는 콜라이더 안, 변을 따라 안쪽 0.4스터드는 콜라이더 밖(걷는 폭이 줄지 않음)을 GetPartBoundsInRadius 로 본다.
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 실행.

kitBegin("20_cliffs", 306)
local zone1 = zone1Root()
local cliffs = rebuild(zone1, "Cliffs", "20_cliffs")
local colliders = F(cliffs, "Colliders")
local faces = F(cliffs, "Faces")
local caps = F(cliffs, "Caps")

local POLY = LAYOUT.Polygon
local N = #POLY
local T = 18
-- 변마다 { 팔레트 묶음, 기본 높이 } (부록 C #0~#25 순서)
local EDGE = {
	{ "A", 26 }, { "A", 26 }, { "A", 30 }, { "A", 30 }, { "Mid", 42 }, { "Mid", 38 }, { "Mid", 38 }, { "Mid", 38 },
	{ "Deep", 50 }, { "Deep", 46 }, { "Deep", 46 }, { "Deep", 46 }, { "Deep", 54 }, { "Deep", 46 }, { "Deep", 46 }, { "Deep", 46 },
	{ "Deep", 50 }, { "Mid", 38 }, { "Mid", 38 }, { "Mid", 38 }, { "Mid", 42 }, { "A", 30 }, { "A", 30 }, { "A", 26 }, { "A", 26 }, { "A", 26 },
}
local SETS = {
	A = { body = "CliffA", deco = "CliffB", strata = "CliffStrata", cap = "GrassDark" },
	Mid = { body = "CliffMidA", deco = "CliffMidB", strata = "CliffMidStrata", cap = "CliffMidC" },
	Deep = { body = "CliffDeepA", deco = "CliffDeepB", strata = "CliffDeepStrata", cap = "CliffDeepC" },
}

-- 변 정보: 방향 u, 바깥 법선 n (영역 안쪽으로 향하면 뒤집는다 - 오목한 문 목에서도 안전한 점-다각형 판정)
local edges = {}
local area2 = 0
for i = 1, N do
	local a, b = POLY[i], POLY[i % N + 1]
	area2 += a[1] * b[2] - b[1] * a[2]
end
for i = 1, N do
	local a, b = POLY[i], POLY[i % N + 1]
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local len = math.sqrt(dx * dx + dz * dz)
	local ux, uz = dx / len, dz / len
	local nx, nz = -uz, ux
	if inPoly(POLY, (a[1] + b[1]) / 2 + nx * 2, (a[2] + b[2]) / 2 + nz * 2) then nx, nz = -nx, -nz end
	edges[i] = { ax = a[1], az = a[2], ux = ux, uz = uz, nx = nx, nz = nz, len = len }
end
-- 꼭짓점 i (= 변 i 의 시작점)가 오목인가: 이전 변·이 변 방향의 외적 부호가 다각형 방향과 반대이면 오목
local reflex = {}
local reflexCount = 0
for i = 1, N do
	local p, c = edges[(i - 2) % N + 1], edges[i]
	reflex[i] = ((p.ux * c.uz - p.uz * c.ux) * area2) < 0
	if reflex[i] then reflexCount += 1 end
end

local function faceCF(px, py, pz, nx, nz)
	return ZONE.Origin * CFrame.lookAt(V(px, py, pz), V(px + nx, py, pz + nz))
end

local nCol, nCap, nFace = 0, 0, 0
for i = 1, N do
	local e = edges[i]
	local set = SETS[EDGE[i][1]]
	local base = EDGE[i][2]
	local segs = math.ceil(e.len / 24)
	local segLen = e.len / segs
	for k = 1, segs do
		local t = e.len * (k - 0.5) / segs
		local cx, cz = e.ax + e.ux * t, e.az + e.uz * t
		local H = base + ((i * 7 + k * 3) % 7) - 3
		local extA = (k == 1 and reflex[i]) and 0 or 4
		local extB = (k == segs and reflex[i % N + 1]) and 0 or 4
		local L = segLen + extA + extB
		local shift = (extB - extA) / 2
		local px, pz = cx + e.ux * shift + e.nx * (T / 2), cz + e.uz * shift + e.nz * (T / 2)
		P(colliders, string.format("C_%02d_%d", i, k), V(L, H, T), faceCF(px, H / 2, pz, e.nx, e.nz), set.body, { collide = true, tag = "Cliff", shadow = true })
		nCol += 1
		P(caps, string.format("Cap_%02d_%d", i, k), V(L - 2, 1, T + 2), faceCF(px, H + 0.5, pz, e.nx, e.nz), set.cap)
		nCap += 1
		for j = 1, 2 do
			local w = 11 + (i * 5 + j * 3) % 6
			local hh = 9 + (i * 3 + j * 5) % 7
			local d = 6 + (i + j) % 4
			local off = ((j == 1) and -0.22 or 0.22) * segLen
			local dcx = cx + e.ux * off + e.nx * (d / 2 - 3)
			local dcz = cz + e.uz * off + e.nz * (d / 2 - 3)
			local yaw = ((j == 1) and 1 or -1) * (5 + (i + k) % 6)
			local cy = (j == 1) and (hh / 2 + 1.5) or (H * 0.6)
			local size = (j == 1) and V(w, hh, d) or V(w + 4, 2.6, d)
			P(faces, string.format("F_%02d_%d_%d", i, k, j), size, faceCF(dcx, cy, dcz, e.nx, e.nz) * CFrame.Angles(0, rad(yaw), 0), (j == 1) and set.deco or set.strata)
			nFace += 1
		end
	end
	if i % 6 == 0 then task.wait() end
end
-- 볼록 꼭짓점 모서리 박스 (틈 방지). 축 정렬 T x (높이+2) x T
local nCorner = 0
for i = 1, N do
	if not reflex[i] then
		local p, c = edges[(i - 2) % N + 1], edges[i]
		local Hc = math.max(EDGE[(i - 2) % N + 1][2], EDGE[i][2]) + 2
		P(colliders, string.format("Corner_%02d", i), V(T, Hc, T), at(c.ax + (p.nx + c.nx) * (T / 2), Hc / 2, c.az + (p.nz + c.nz) * (T / 2)),
			SETS[EDGE[i][1]].body, { collide = true, tag = "Cliff", shadow = true })
		nCorner += 1
	end
end
task.wait()

-- 공사 울타리 뒤 투명 벽: 울타리가 낮아서(3.2) 점프로 넘는 것을 막는다. 절벽 안으로 3스터드 파고들어 틈이 없다
if BUILD_CONSTRUCTION_FENCE then
	local barriers = F(cliffs, "Barriers")
	local B = { collide = true, query = false, tag = "BarrierOnly", trans = 1, hidden = true }
	P(barriers, "Barrier_CampWest", V(0.6, 20, 57), at(42.7, 10, 14.5), "White", B)
	P(barriers, "Barrier_CampNorth", V(57, 20, 0.6), at(70.5, 10, -13.3), "White", B)
end
cliffs.Parent = zone1
task.wait()

-- 자체 점검
KitStats.parts = nCol + nCorner + nCap + nFace
kitEnd()
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { colliders }
local function hits(x, y, z, r)
	return #workspace:GetPartBoundsInRadius(ZONE.Origin * V(x, y, z), r, params)
end
local outsideBad, insideBad, sampled = 0, 0, 0
for i = 1, N do
	local e = edges[i]
	-- 변 중점에서 바깥 2스터드는 콜라이더 안이어야 한다
	if hits(e.ax + e.ux * e.len / 2 + e.nx * 2, 5, e.az + e.uz * e.len / 2 + e.nz * 2, 0.3) == 0 then outsideBad += 1 end
	-- 변을 따라 안쪽 0.4스터드는 콜라이더 밖이어야 한다 (걷는 폭이 줄지 않음). 양 끝 점은 이웃 변의 벽 면에 닿으므로 뺀다
	local steps = math.max(2, math.floor(e.len / 4))
	for s = 1, steps - 1 do
		local t = e.len * s / steps
		sampled += 1
		if hits(e.ax + e.ux * t - e.nx * 0.4, 5, e.az + e.uz * t - e.nz * 0.4, 0.3) > 0 then insideBad += 1 end
	end
end
-- 볼록 꼭짓점 바깥 2스터드(두 법선 합의 방향)도 콜라이더 안이어야 한다
local cornerBad = 0
for i = 1, N do
	if not reflex[i] then
		local p, c = edges[(i - 2) % N + 1], edges[i]
		local sx, sz = p.nx + c.nx, p.nz + c.nz
		local m = math.sqrt(sx * sx + sz * sz)
		if hits(c.ax + sx / m * 2, 5, c.az + sz / m * 2, 0.3) == 0 then cornerBad += 1 end
	end
end
local bad1 = assertContract(cliffs)
local bad2 = assertNoExternalAssets(cliffs)
local hash, count = snapshot(cliffs)
log("변 %d, 조각(콜라이더) %d, 모서리 박스 %d (오목 꼭짓점 %d 는 생략), 면 장식 %d, 모자 %d", N, nCol, nCorner, reflexCount, nFace, nCap)
log("닫힘 점검: 변 중점 바깥 2스터드가 콜라이더 밖인 곳 %d, 볼록 꼭짓점 바깥 %d, 안쪽 0.4스터드가 콜라이더에 걸린 곳 %d / 표본 %d", outsideBad, cornerBad, insideBad, sampled)
log("계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, snapshot %s (인스턴스 %d)", #bad1, #bad2, tostring(hash), count)
for i = 1, math.min(#bad1, 8) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad2, 8) do log("  에셋: %s", bad2[i]) end
return table.concat(LOG, "\n")
