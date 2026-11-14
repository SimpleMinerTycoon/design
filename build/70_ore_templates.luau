--!nocheck
-- 70_ore_templates.luau : 광석 템플릿 키트 (디자인팀, 웨이브 2 T08)
-- 만드는 것: ServerStorage.Assets.Ores (이 폴더만 지우고 다시 만든다. ServerStorage.Assets 는 공유 폴더라 있으면 그대로 쓰고 없으면 만든다)
--   Ore_<Stone|Coal|Copper>_V1~V3 Model 9개 (레벨 디자인 §3.4, 계획 4.2·4.7). 부품 수(투명 Base 포함) 돌 5, 석탄 6, 구리 8, 합 57.
--   Model: PrimaryPart = Base, Base.PivotOffset = (0, -0.1, 0) 이라 피벗 = 바닥 중심, ModelStreamingMode = Atomic.
--     속성은 OreId(Stone/Coal/Copper)·Width(2.8/3.0/3.4)·HalfHeight(1.05/1.3/1.8)·Variant(1~3)뿐이다. 태그·스크립트·Sound·Highlight 없음.
--   부품: 전부 Anchored, CanTouch = false, CastShadow = false. Base 는 투명(Transparency 1)이고 충돌·질의·접촉을 끈다.
--     Body 만 CanCollide = true 이고, Base 를 뺀 부품은 CanQuery = true 다(W2-04). 재질은 SmoothPlastic, 구리 Vein·Tip 만 Neon, 석탄 Shine 만 Metal.
--   이름 붙은 부품(패키지 Z9 가 이름으로 숨긴다): 돌 Chip / 석탄 Shine1·Shine2·Facet2 / 구리 Patina·VeinC·VeinB·Tip.
-- 변형(결정적, 난수 없음): V2 = V1 의 x 를 뒤집고 y·z 회전의 부호를 반전한 거울상.
--   V3 = V1 을 y축으로 +120° 돌린 것(Base 는 그대로). 돌·석탄은 Facet1 과 Facet2 의 크기를, 구리는 VeinB 와 VeinC 의 크기를 서로 바꾼다.
-- 석탄 Shine1 은 Facet1 윗면 위에 올린다. 표의 숫자 위치는 Facet1 의 기울기를 계산하지 않아 판이 Facet1 안에 통째로 묻힌다(V1·V2 에서 꼭짓점 8/8).
--   그래서 위치를 Facet1 기준 (0, 높이/2 + 0.02, 0), 회전을 Facet1 과 같게 정했다(판 윗면이 Facet1 윗면보다 0.07 솟는다). Shine2 는 표 숫자 그대로(회전은 Body 와 같다).
-- 최저점(W2-04): 회전한 덩어리가 바닥에 살짝 묻히는 것은 설계다. 기준은 '모든 부품 최저점 >= -0.20'(Base 바닥 = 0).
--   HalfHeight 는 표 값 그대로이고 실제 윗점은 점검 줄에 숫자로 나온다.
-- 실행: lib/00_common + 이 파일을 이어 붙여 Edit 모드에서 실행(data/zone1_layout 은 필요 없다). ARGS.snap = true 이면 만들지 않고 snapshot 만 돌려준다.

local ATOMIC = Enum.ModelStreamingMode.Atomic
local SHINE_LIFT = 0.02 -- 석탄 Shine1 중심이 Facet1 윗면에서 위로 떨어진 거리
local FLOOR_MIN = -0.20 -- W2-04: 모든 부품 최저점 기준
local BASE = { trans = 1, hidden = true } -- 투명, 충돌·질의·접촉 끔(P 기본값)
local BODY = { collide = true, query = true } -- 충돌 O(플레이어가 걸리지만 미끄러진다), 질의 O
local DECOR = { query = true } -- 충돌 X, 질의 O(마우스·클릭 대상)
local METAL = { query = true, material = Enum.Material.Metal }
local NEON = { query = true, material = Enum.Material.Neon }

-- 부품 행: { 이름, 크기 x, y, z, 위치 x, y, z, 색(팔레트 이름), 옵션, 회전 x, y, z(도) }. 위치·회전은 피벗(바닥 중심)이 원점인 로컬 값이다.
-- on = "Facet1" 인 행은 그 부품 기준으로 위치·회전을 계산한다(위 설명).
local ORES = {
	{ id = "Stone", width = 2.8, half = 1.05, swap = { "Facet1", "Facet2" }, rows = {
		{ "Base", 2.0, 0.2, 2.0, 0, 0.1, 0, "White", BASE },
		{ "Body", 2.6, 1.5, 2.4, 0, 0.8, 0, "OreStone", BODY, 6, 22, -5 },
		{ "Facet1", 1.7, 1.3, 1.6, -0.55, 1.45, 0.25, "OreStoneLight", DECOR, -12, 48, 14 },
		{ "Facet2", 1.5, 1.1, 1.4, 0.70, 1.00, -0.50, "OreStoneDark", DECOR, 10, -30, 18 },
		{ "Chip", 0.8, 0.6, 0.8, 1.25, 0.40, 0.85, "OreStoneChip", DECOR, 20, 60, 10 },
	} },
	{ id = "Coal", width = 3.0, half = 1.3, swap = { "Facet1", "Facet2" }, rows = {
		{ "Base", 2.2, 0.2, 2.2, 0, 0.1, 0, "White", BASE },
		{ "Body", 2.8, 1.9, 2.6, 0, 1.0, 0, "OreCoal", BODY, -5, 35, 7 },
		{ "Facet1", 1.9, 1.6, 1.8, -0.5, 1.75, 0.2, "OreCoalLight", DECOR, 12, -20, -15 },
		{ "Facet2", 1.6, 1.4, 1.5, 0.8, 1.25, -0.6, "OreCoalDark", DECOR, -8, 55, 20 },
		{ "Shine1", 0.55, 0.10, 0.95, 0, 0, 0, "OreCoalShine", METAL, 0, 0, 0, on = "Facet1" },
		{ "Shine2", 0.40, 0.10, 0.55, 0.9, 1.7, 0.9, "OreCoalShine", METAL, -5, 35, 7 },
	} },
	{ id = "Copper", width = 3.4, half = 1.8, swap = { "VeinB", "VeinC" }, rows = {
		{ "Base", 2.6, 0.2, 2.6, 0, 0.1, 0, "White", BASE },
		{ "Body", 3.2, 1.8, 3.0, 0, 1.0, 0, "OreCopperRock", BODY, 4, 15, -6 },
		{ "Facet1", 2.0, 1.4, 1.9, -0.6, 1.9, 0.3, "OreCopperRockLight", DECOR, -8, 40, 12 },
		{ "VeinA", 0.7, 2.0, 0.7, 0.4, 2.3, 0.3, "OreCopperVein", NEON, 18, 30, -22 },
		{ "VeinB", 0.6, 1.6, 0.6, -1.0, 2.2, -0.6, "OreCopperVein", NEON, -22, -15, 28 },
		{ "VeinC", 0.55, 1.3, 0.55, 1.2, 1.7, -0.7, "OreCopperVein", NEON, 15, 60, 40 },
		{ "Tip", 0.45, 0.45, 0.45, 0.65, 3.25, 0.25, "OreCopperTip", NEON, 45, 0, 45 },
		{ "Patina", 0.9, 0.12, 0.7, -1.3, 1.35, 1.0, "OrePatina", DECOR, 10, 20, 8 },
	} },
}

-- V2·V3 의 부품 행을 V1 행에서 만든다(위 변형 규칙)
local function variantRows(ore, v)
	local out = {}
	for i, d in ipairs(ore.rows) do
		local r = table.clone(d)
		if v == 2 and d[1] ~= "Base" and not d.on then
			r[5] = -d[5]
			r[11] = -(d[11] or 0)
			r[12] = -(d[12] or 0)
		end
		out[i] = r
	end
	if v == 3 then
		local ra, rb
		for _, r in ipairs(out) do
			if r[1] == ore.swap[1] then ra = r elseif r[1] == ore.swap[2] then rb = r end
		end
		ra[2], ra[3], ra[4], rb[2], rb[3], rb[4] = rb[2], rb[3], rb[4], ra[2], ra[3], ra[4]
	end
	return out
end

local function buildOre(folder, ore, v)
	local m = M(folder, string.format("Ore_%s_V%d", ore.id, v), { stream = ATOMIC,
		attrs = { OreId = ore.id, Width = ore.width, HalfHeight = ore.half, Variant = v } })
	local frame = v == 3 and CFrame.Angles(0, rad(120), 0) or CFrame.identity
	local made = {}
	for _, d in ipairs(variantRows(ore, v)) do
		local size = V(d[2], d[3], d[4])
		local cf
		if d.on then
			local host = made[d.on]
			cf = host.cf * CFrame.new(0, host.size.Y / 2 + SHINE_LIFT, 0)
		else
			cf = rel(d[1] == "Base" and CFrame.identity or frame, d[5], d[6], d[7], d[10], d[11], d[12])
		end
		made[d[1]] = { part = P(m, d[1], size, cf, d[8], d[9]), size = size, cf = cf }
	end
	local base = made.Base.part
	base.PivotOffset = CFrame.new(0, -0.1, 0) -- 피벗 = 바닥 중심
	m.PrimaryPart = base
	return m
end

local function modelExtents(m) -- 피벗 기준 Base 를 뺀 부품의 최저·최고 y 와 최저 부품 이름
	local pv = m:GetPivot()
	local lo, hi, who = math.huge, -math.huge, "?"
	for _, d in ipairs(m:GetChildren()) do
		if d:IsA("BasePart") and d.Name ~= "Base" then
			local rcf = pv:ToObjectSpace(d.CFrame)
			local hs = d.Size / 2
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local y = rcf:PointToWorldSpace(V(sx * hs.X, sy * hs.Y, sz * hs.Z)).Y
						if y < lo then lo, who = y, d.Name end
						if y > hi then hi = y end
					end
				end
			end
		end
	end
	return lo, hi, who
end

if ARGS.snap then
	local a = ServerStorage:FindFirstChild("Assets")
	local h, n = snapshot(a and a:FindFirstChild("Ores"))
	return string.format("Ores=%s/%d", tostring(h), n)
end

kitBegin("70_ore_templates", 48) -- 렌더 부품(투명 Base 9 제외): (4 + 5 + 7) x 3
local assets = ensureFolder(ServerStorage, "Assets")
local ores = rebuild(assets, "Ores", "70_ore_templates")
for _, ore in ipairs(ORES) do
	for v = 1, 3 do
		buildOre(ores, ore, v)
	end
end
ores.Parent = assets

-- ===== 자체 점검 (읽어서 확인한다. 만드는 데 쓴 표를 다시 쓰지 않고 따로 적은 기대값, 거울·회전 식으로 대조) =====
local okKit = kitEnd()
local problems = {}
local function bad(fmt, ...)
	problems[#problems + 1] = string.format(fmt, ...)
end
local function norm(s)
	local t = string.split(s, " ")
	table.sort(t)
	return table.concat(t, " ")
end
local function near(a, b) return math.abs(a - b) < 1e-4 end
local function cfNear(a, b)
	return (a.Position - b.Position).Magnitude < 1e-4 and a.RightVector:Dot(b.RightVector) > 0.999999
		and a.UpVector:Dot(b.UpVector) > 0.999999 and a.LookVector:Dot(b.LookVector) > 0.999999
end
local function mirrorCF(cf) -- x = 0 평면 거울상
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
	return CFrame.new(-x, y, z, r00, -r01, -r02, -r10, r11, r12, -r20, r21, r22)
end
local EXPECT_NAMES = { Stone = "Base Body Facet1 Facet2 Chip", Coal = "Base Body Facet1 Facet2 Shine1 Shine2", Copper = "Base Body Facet1 VeinA VeinB VeinC Tip Patina" }
local EXPECT_ATTR = { Stone = { 2.8, 1.05 }, Coal = { 3.0, 1.3 }, Copper = { 3.4, 1.8 } }
local Z9_NAMES = { Stone = "Chip", Coal = "Shine1 Shine2 Facet2", Copper = "Patina VeinC VeinB Tip" }
local lowAll, lowWho = math.huge, ""
local summary, nModels, nParts, nTagged = {}, 0, 0, 0
for _, ore in ipairs(ORES) do
	local first = {} -- V1 부품의 CFrame·크기(V2·V3 비교용)
	for v = 1, 3 do
		local nm = string.format("Ore_%s_V%d", ore.id, v)
		local m = ores:FindFirstChild(nm)
		if not (m and m:IsA("Model")) then
			bad("%s 없음(Model 아님)", nm)
		else
			nModels += 1
			local base = m:FindFirstChild("Base")
			if not base or m.PrimaryPart ~= base then bad("%s PrimaryPart 가 Base 아님", nm) end
			if m.ModelStreamingMode ~= Enum.ModelStreamingMode.Atomic then bad("%s Atomic 아님", nm) end
			local nAttr = 0
			for _ in pairs(m:GetAttributes()) do nAttr += 1 end
			if nAttr ~= 4 or m:GetAttribute("OreId") ~= ore.id or m:GetAttribute("Variant") ~= v
				or m:GetAttribute("Width") ~= EXPECT_ATTR[ore.id][1] or m:GetAttribute("HalfHeight") ~= EXPECT_ATTR[ore.id][2] then
				bad("%s 속성 불일치(개수 %d)", nm, nAttr)
			end
			local pv = m:GetPivot()
			if pv.Position.Magnitude > 1e-5 or not cfNear(pv, CFrame.identity) then bad("%s 피벗이 바닥 중심(원점)이 아님: y=%.4f", nm, pv.Position.Y) end
			if base and not (near(base.PivotOffset.Y, -0.1) and near(base.PivotOffset.X, 0) and near(base.PivotOffset.Z, 0)) then bad("%s Base.PivotOffset 이 (0, -0.1, 0) 아님", nm) end
			if base and not near(base.Position.Y - base.Size.Y / 2, 0) then bad("%s Base 바닥이 0 아님", nm) end
			local names, nKids = {}, 0
			for _, c in ipairs(m:GetChildren()) do
				nKids += 1
				if c:IsA("BasePart") then names[#names + 1] = c.Name end
			end
			if nKids ~= #names or norm(table.concat(names, " ")) ~= norm(EXPECT_NAMES[ore.id]) then bad("%s 부품 이름 불일치: %s", nm, table.concat(names, ",")) end
			for _, z in ipairs(string.split(Z9_NAMES[ore.id], " ")) do
				if not m:FindFirstChild(z) then bad("%s Z9 이름 %s 없음", nm, z) end
			end
			if #CollectionService:GetTags(m) > 0 then nTagged += 1 end
			for _, d in ipairs(m:GetChildren()) do
				if d:IsA("BasePart") then
					nParts += 1
					local isBase, isBody = d.Name == "Base", d.Name == "Body"
					if not d.Anchored or d.CanTouch or d.CastShadow then bad("%s/%s Anchored·CanTouch·CastShadow 위반", nm, d.Name) end
					if d.CanCollide ~= isBody then bad("%s/%s CanCollide 위반(Body 만 true)", nm, d.Name) end
					if d.CanQuery == isBase then bad("%s/%s CanQuery 위반(Base 만 false)", nm, d.Name) end
					if (d.Transparency == 1) ~= isBase then bad("%s/%s 투명 위반(Base 만 투명)", nm, d.Name) end
					if #CollectionService:GetTags(d) > 0 then nTagged += 1 end
					if v == 1 then
						first[d.Name] = { cf = d.CFrame, size = d.Size }
					elseif first[d.Name] and d.Name ~= "Base" then
						local f = first[d.Name]
						if v == 2 and not (cfNear(d.CFrame, mirrorCF(f.cf)) and (d.Size - f.size).Magnitude < 1e-4) then bad("%s/%s 가 V1 의 거울상이 아님", nm, d.Name) end
						if v == 3 and d.Name ~= "Shine1" then
							local want = f.size
							if d.Name == ore.swap[1] then want = first[ore.swap[2]].size elseif d.Name == ore.swap[2] then want = first[ore.swap[1]].size end
							if not (cfNear(d.CFrame, CFrame.Angles(0, rad(120), 0) * f.cf) and (d.Size - want).Magnitude < 1e-4) then bad("%s/%s 가 V1 을 y축 +120° 돌린 것이 아님", nm, d.Name) end
						end
					end
				end
			end
			local lo, hi, who = modelExtents(m)
			if lo < FLOOR_MIN then bad("%s 최저점 %.3f (%s) < %.2f", nm, lo, who, FLOOR_MIN) end
			if lo < lowAll then lowAll, lowWho = lo, nm .. "/" .. who end
			summary[#summary + 1] = string.format("%s 부품 %d 최저 %.3f(%s) 윗점 %.3f", nm, #names, lo, who, hi)
		end
	end
end
-- 석탄 Shine1 이 Facet1 윗면 위(Facet1 기준 (0, 높이/2 + 0.02, 0), 같은 회전)에 있는지
for v = 1, 3 do
	local m = ores:FindFirstChild("Ore_Coal_V" .. v)
	local f, s = m and m:FindFirstChild("Facet1"), m and m:FindFirstChild("Shine1")
	if f and s then
		local rcf = f.CFrame:ToObjectSpace(s.CFrame)
		if not (near(rcf.Position.Y - f.Size.Y / 2, SHINE_LIFT) and near(rcf.Position.X, 0) and near(rcf.Position.Z, 0) and cfNear(rcf, CFrame.new(0, rcf.Position.Y, 0))) then
			bad("Ore_Coal_V%d Shine1 이 Facet1 윗면 위가 아님", v)
		end
	end
end
local c1 = assertContract(ores, { decorQueryOk = function() return true end })
local c2 = assertNoExternalAssets(ores, { deny = { "Highlight" } })
local nScript, nOther = 0, 0
for _, d in ipairs(ores:GetDescendants()) do
	if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Highlight") then nScript += 1 end
	if not (d:IsA("Model") or d:IsA("Part")) then nOther += 1 end
end
if #ores:GetChildren() ~= 9 or nModels ~= 9 or nParts ~= 57 then bad("개수 불일치: 폴더 자식 %d, 모델 %d, 부품 %d (기대 9, 9, 57)", #ores:GetChildren(), nModels, nParts) end
if #c1 > 0 or #c2 > 0 or nScript > 0 or nOther > 0 or nTagged > 0 then
	bad("계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, 스크립트·Sound·Highlight %d, 그 밖 클래스 %d, 태그 붙은 것 %d", #c1, #c2, nScript, nOther, nTagged)
end
local hash, count = snapshot(ores)
for _, line in ipairs(summary) do log(line) end
log("최저점 %.3f (%s), 기준 %.2f 이상. 템플릿 %d, 부품 %d. 계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, 스크립트·Sound·Highlight %d, 태그 %d", lowAll, lowWho, FLOOR_MIN, nModels, nParts, #c1, #c2, nScript, nTagged)
log("점검 불일치 %d건 -> %s%s, snapshot Ores %s (인스턴스 %d)", #problems, #problems == 0 and "OK" or "FAIL", okKit and "" or " (부품 예산 초과)", tostring(hash), count)
for i = 1, math.min(#problems, 12) do log("  불일치: %s", problems[i]) end
for i = 1, math.min(#c1, 6) do log("  계약: %s", c1[i]) end
for i = 1, math.min(#c2, 6) do log("  에셋: %s", c2[i]) end
return table.concat(LOG, "\n")
