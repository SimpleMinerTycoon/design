--!nocheck
-- 40_landmarks.luau : 존 1 랜드마크 키트 (디자인팀, 웨이브 2 T09)
-- 만드는 것(Workspace.Zone1.Landmarks, 이 폴더만 지우고 다시 만든다. 레벨 디자인 §2.6, 합 66부품. 전부 Model, Atomic):
--   RockGate 16 (바위 문, z -123, 기둥 x ±17, 갈색 지층 바위, 횃불 2, 간판 world.door.mid)
--   CrystalGate 21 (수정 문, z -211, 기둥 x ±17, 보라 슬레이트 + 하늘색 수정, 간판 world.door.deep)
--   CrystalSpire 15 (수정 첨탑, (0, -304), 높이 약 30) + SpirePlaza 2 (앞 원형 광장 지름 30)
--   GreatOak 12 (큰 참나무, (-66, -26), 높이 약 20)
-- 충돌: 문 기둥 몸통 블록 12개만 CanCollide + CanQuery + 태그 Structure(그림자 켬). 보·간판·줄·횃불·수정 가시·잎·첨탑은 충돌·질의·태그 없는 장식.
-- 그림자: 문 기둥 12, 문 보 2, 첨탑 중심 1, 큰 참나무 잎 7 = 22개만 CastShadow(그림자를 켜는 부품 표는 부록 파일). 나머지는 끈다.
-- 높이: 문은 문턱 윗면 0.56 위에, 첨탑·참나무는 구역 바닥 윗면 0.40(첨탑은 앞 광장 안쪽 윗면 0.60) 위에 선다. Neon 9(횃불 불꽃 2, 수정 끝 4, 첨탑 끝 3), PointLight 없음.
-- 첨탑 앞 광장 윗면: 레벨 디자인 §2.6 은 0.52 이지만 길(0.50)과 0.02 차이라 깜빡일 수 있어 §1.2 규칙(0.04 이내로 겹치는 면 금지)을 따라 0.56(바깥)·0.60(안쪽)으로 올렸다.
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 한 번 실행한다. 반복 없음, 대기는 맨 끝 점검 앞 한 번.

kitBegin("40_landmarks", 66)
local zone1 = zone1Root()
local lm = rebuild(zone1, "Landmarks", "40_landmarks")
local ATOMIC = Enum.ModelStreamingMode.Atomic
local SOLID = { collide = true, tag = "Structure", shadow = true }
local SHADOW = { shadow = true }
local function neon() return { material = Enum.Material.Neon } end
local function signRows(text, key) return { { name = "Text", text = text, key = key, y0 = 0.06, y1 = 0.94, size = 72 } } end

-- ===== 바위 문 (z -123). 원점 = 문턱 윗면 (0, 0.56, -123). 북쪽(-z)으로 지나간다. 간판은 스폰 쪽(+z) 면 =====
local rgFr = at(0, 0.56, -123)
local rock = M(lm, "RockGate", { stream = ATOMIC })
parts(rock, rgFr, {
	{ "PillarW_1", 5.6, 6, 5.6, -17, 3, 0, "CliffMidA", SOLID, 0, 12, 0 },
	{ "PillarW_2", 4.8, 6, 4.8, -17, 9, 0, "CliffMidB", SOLID, 0, -18, 0 },
	{ "PillarW_3", 4.0, 4, 4.0, -17, 14, 0, "CliffMidC", SOLID, 0, 27, 0 },
	{ "PillarE_1", 5.6, 6, 5.6, 17, 3, 0, "CliffMidA", SOLID, 0, -10, 0 },
	{ "PillarE_2", 4.8, 6, 4.8, 17, 9, 0, "CliffMidB", SOLID, 0, 16, 0 },
	{ "PillarE_3", 4.0, 4, 4.0, 17, 14, 0, "CliffMidC", SOLID, 0, -30, 0 },
	{ "Beam", 40, 3.2, 5.2, 0, 17.6, 0, "CliffMidStrata", SHADOW },
	{ "BeamEndW", 3.4, 2, 5.6, -18.5, 17.6, 0, "CliffMidC" },
	{ "BeamEndE", 3.4, 2, 5.6, 18.5, 17.6, 0, "CliffMidC" },
	{ "Sign", 22, 3.6, 0.5, 0, 12.9, 1.5, "WoodLight" },
	{ "RopeW", 0.25, 1.3, 0.25, -8.5, 15.35, 1.5, "WoodDark" },
	{ "RopeE", 0.25, 1.3, 0.25, 8.5, 15.35, 1.5, "WoodDark" },
})
signGui(rock:FindFirstChild("Sign"), Enum.NormalId.Back, "Board", 40, signRows("중층 · 석탄이 나와요", "world.door.mid"))
-- 횃불 2: 기둥 가운데 블록의 스폰 쪽(+z) 면에 붙인다(블록 좌표계 기준이라 회전해도 면에 딱 붙는다). 불꽃은 Neon(빛은 Neon만, PointLight 금지)
for _, t in ipairs({ { "W", -17, -18 }, { "E", 17, 16 } }) do
	local bf = rel(rgFr, t[2], 9, 0, 0, t[3], 0)
	P(rock, "Torch" .. t[1], V(0.3, 1.6, 0.3), bf * CFrame.new(0, -0.6, 2.5), "WoodDark")
	P(rock, "Flame" .. t[1], V(0.7, 1, 0.7), bf * CFrame.new(0, 0.55, 2.5), "LanternGlow", neon())
end
rock.WorldPivot = rgFr

-- ===== 수정 문 (z -211). 원점 = 문턱 윗면 (0, 0.56, -211) =====
local cgFr = at(0, 0.56, -211)
local crys = M(lm, "CrystalGate", { stream = ATOMIC })
parts(crys, cgFr, {
	{ "PillarW_Base", 5, 6, 5, -17, 3, 0, "CliffDeepC", SOLID, 0, 14, 0 },
	{ "PillarW_Body1", 4.2, 5, 4.2, -17, 8.5, 0, "CliffDeepA", SOLID, 0, -22, 0 },
	{ "PillarW_Body2", 3.4, 4, 3.4, -17, 13, 0, "CliffDeepB", SOLID, 0, 30, 0 },
	{ "PillarE_Base", 5, 6, 5, 17, 3, 0, "CliffDeepC", SOLID, 0, -12, 0 },
	{ "PillarE_Body1", 4.2, 5, 4.2, 17, 8.5, 0, "CliffDeepA", SOLID, 0, 20, 0 },
	{ "PillarE_Body2", 3.4, 4, 3.4, 17, 13, 0, "CliffDeepB", SOLID, 0, -28, 0 },
	{ "Beam", 40, 3, 5, 0, 16.5, 0, "CliffDeepA", SHADOW },
	{ "TopCrystal1", 0.9, 2.4, 0.9, -8, 19.1, 0, "Crystal", nil, 0, 20, 8 },
	{ "TopCrystal2", 0.9, 2.4, 0.9, 0, 19.2, 0, "Crystal", nil, 0, 50, -5 },
	{ "TopCrystal3", 0.9, 2.4, 0.9, 8, 19.1, 0, "Crystal", nil, 0, 70, -9 },
	{ "Sign", 22, 3.6, 0.5, 0, 12.2, 1.5, "CliffDeepC" },
	{ "RopeW", 0.25, 1, 0.25, -8.5, 14.5, 1.5, "StoneDark" },
	{ "RopeE", 0.25, 1, 0.25, 8.5, 14.5, 1.5, "StoneDark" },
})
signGui(crys:FindFirstChild("Sign"), Enum.NormalId.Back, "Board", 40, signRows("심층 · 구리가 나와요", "world.door.deep"))
-- 기둥 위 수정 가시 2 + Neon 끝 큐브 2 (기둥마다). 두 가시는 ±12도로 벌어진다
for _, s in ipairs({ { "W", -17 }, { "E", 17 } }) do
	for k, sp in ipairs({ { -0.9, 12 }, { 0.9, -12 } }) do
		local base = rel(cgFr, s[2] + sp[1], 15, 0, 0, 0, sp[2])
		P(crys, "Spike" .. s[1] .. k, V(1.2, 7, 1.2), base * CFrame.new(0, 3.5, 0), "Crystal")
		P(crys, "Tip" .. s[1] .. k, V(0.8, 0.8, 0.8), base * CFrame.new(0, 7.3, 0) * CFrame.Angles(rad(45), 0, rad(45)), "CrystalTip", neon())
	end
end
crys.WorldPivot = cgFr

-- ===== 수정 첨탑 (0, -304)과 앞 원형 광장. 광장 윗면 바깥 0.56·안쪽 0.60(위 머리 주석 참고), 첨탑은 안쪽 윗면 0.60 위에 선다 =====
local plz = M(lm, "SpirePlaza", { stream = ATOMIC })
D(plz, "Outer", 30, 0.12, at(0, 0.50, -304), "StoneLight")
D(plz, "Inner", 20, 0.12, at(0, 0.54, -304), "StoneDark")
plz.WorldPivot = at(0, 0.6, -304)
local spFr = at(0, 0.6, -304)
local spire = M(lm, "CrystalSpire", { stream = ATOMIC })
parts(spire, spFr, {
	{ "Core", 5.5, 26, 5.5, 0, 13, 0, "Crystal", SHADOW },
	{ "Cap", 3.8, 6, 3.8, 0, 27, 0, "CrystalTip", nil, 0, 45, 0 },
})
P(spire, "TipTop", V(1.4, 1.4, 1.4), spFr * CFrame.new(0, 30.3, 0) * CFrame.Angles(rad(45), 0, rad(45)), "CrystalTip", neon())
-- 곁가시 6: 중심에서 3.6 떨어진 바닥에서 바깥으로 10~20도 기울어 선다. 높이 14~20
local SHARD_H = { 14, 18, 20, 15, 19, 16 }
local SHARD_TILT = { 12, 18, 20, 10, 16, 14 }
local SHARD_COLOR = { "Crystal", "CrystalTip", "Crystal", "Crystal", "CrystalTip", "Crystal" }
for i = 1, 6 do
	local a = rad(20 + (i - 1) * 60)
	local base = spFr * CFrame.new(3.6 * math.cos(a), 0, 3.6 * math.sin(a)) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, -rad(SHARD_TILT[i]))
	P(spire, "Shard" .. i, V(3, SHARD_H[i], 3), base * CFrame.new(0, SHARD_H[i] / 2, 0), SHARD_COLOR[i])
	if i == 3 or i == 5 then
		P(spire, "Tip" .. i, V(1.1, 1.1, 1.1), base * CFrame.new(0, SHARD_H[i] + 0.3, 0) * CFrame.Angles(rad(45), 0, rad(45)), "CrystalTip", neon())
	end
end
-- 바닥 바위 4: 상자 SpireBack (0, -314) 반경 10을 비우려고 첨탑 남쪽·옆에 둔다
for i, r in ipairs({ { 35, "CliffDeepA", 4.6, 2.6, 3.8, 20 }, { 150, "CliffDeepB", 4.2, 2.2, 3.6, -35 }, { 205, "CliffDeepC", 4.4, 2.4, 3.6, 50 }, { 335, "CliffDeepA", 4.0, 2.0, 3.4, -15 } }) do
	local a = rad(r[1])
	P(spire, "Rock" .. i, V(r[3], r[4], r[5]), spFr * CFrame.new(7.8 * math.cos(a), r[4] / 2 - 0.2, 7.8 * math.sin(a)) * CFrame.Angles(0, rad(r[6]), 0), r[2])
end
spire.WorldPivot = spFr

-- ===== 큰 참나무 (-66, -26). 줄기 1 + 잎 덩어리 7 + 뿌리 돌 4. 원점 = 구역 바닥 윗면 =====
local oakFr = at(-66, 0.4, -26)
local oak = M(lm, "GreatOak", { stream = ATOMIC })
parts(oak, oakFr, {
	{ "Trunk", 3, 8, 3, 0, 4, 0, "Trunk", nil, 0, 8, 0 },
	{ "Leaf1", 10, 7, 10, 0, 13.5, 0, "Leaf1", SHADOW, 8, 20, -6 },
	{ "Leaf2", 8.5, 6, 8.5, -4.5, 11, 1.5, "Leaf2", SHADOW, -10, 50, 12 },
	{ "Leaf3", 8.5, 6, 8.5, 4.8, 11.5, -1.2, "Leaf3", SHADOW, 12, -25, -10 },
	{ "Leaf4", 8, 5.5, 8, 0.8, 10.5, 4.6, "Leaf4", SHADOW, -14, 70, 8 },
	{ "Leaf5", 8, 5.5, 8, -1, 10.8, -4.8, "Leaf1", SHADOW, 10, 10, 14 },
	{ "Leaf6", 7.4, 5, 7.4, 0.4, 17, 0.6, "Leaf4", SHADOW, -6, 35, 10 },
	{ "Leaf7", 7, 4.6, 7, -5.8, 14.5, -3.4, "Leaf2", SHADOW, 9, -40, 7 },
})
for i, r in ipairs({ { 30, "CliffA", 2.6, 1.5, 2.2, 15 }, { 100, "CliffB", 2.2, 1.3, 2.0, -25 }, { 230, "CliffC", 2.4, 1.4, 2.0, 40 }, { 300, "CliffA", 2.0, 1.2, 1.8, -10 } }) do
	local a = rad(r[1])
	P(oak, "RootStone" .. i, V(r[3], r[4], r[5]), oakFr * CFrame.new(3.4 * math.cos(a), r[4] / 2 - 0.1, 3.4 * math.sin(a)) * CFrame.Angles(0, rad(r[6]), 0), r[2])
end
oak.WorldPivot = oakFr
lm.Parent = zone1
task.wait()

-- ===== 자체 점검 =====
kitEnd()
local WANT = { RockGate = 16, CrystalGate = 21, CrystalSpire = 15, SpirePlaza = 2, GreatOak = 12 }
local total, nShadow, nNeon, nCollide, nBadCount = 0, 0, 0, 0, 0
local countText = {}
for _, m in ipairs(lm:GetChildren()) do
	local n = 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
			if d.CastShadow then nShadow += 1 end
			if d.Material == Enum.Material.Neon then nNeon += 1 end
			if d.CanCollide then nCollide += 1 end
		end
	end
	total += n
	if WANT[m.Name] ~= n then nBadCount += 1 end
	countText[#countText + 1] = m.Name .. "=" .. n
end
table.sort(countText)
log("부품 수 %s (기대 CrystalGate=21 CrystalSpire=15 GreatOak=12 RockGate=16 SpirePlaza=2), 합 %d(기대 66), 어긋난 모델 %d", table.concat(countText, " "), total, nBadCount)
log("충돌 부품 %d(기대 12, 문 기둥 몸통), 그림자 켠 부품 %d(기대 22), Neon %d(기대 9)", nCollide, nShadow, nNeon)
local labels = {}
for _, d in ipairs(lm:GetDescendants()) do
	if d:IsA("TextLabel") then labels[#labels + 1] = d.Parent.Parent.Parent.Name .. "." .. d.Name .. "=" .. tostring(d:GetAttribute("StringKey")) end
end
table.sort(labels)
log("간판 TextLabel %d: %s", #labels, table.concat(labels, ", "))
-- 상자 OakBack (-74, -22): 잎·뿌리 돌 중 가장 가까운 파트 중심까지 거리(Z5b 검사는 반경 3 안 파트 0)
local nearest, nearestName = math.huge, "-"
for _, d in ipairs(oak:GetDescendants()) do
	if d:IsA("BasePart") and d.Position.Y < 4 then
		local dist = (Vector2.new(d.Position.X, d.Position.Z) - Vector2.new(-74, -22)).Magnitude
		if dist < nearest then nearest, nearestName = dist, d.Name end
	end
end
log("OakBack(-74,-22)에서 가장 가까운 낮은 참나무 파트(높이 4 미만): %s %.1f", nearestName, nearest)
local bad1 = assertContract(lm)
local bad2 = assertNoExternalAssets(lm)
local hash, count = snapshot(lm)
log("계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, snapshot %s (인스턴스 %d)", #bad1, #bad2, tostring(hash), count)
for i = 1, math.min(#bad1, 8) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad2, 8) do log("  에셋: %s", bad2[i]) end
return table.concat(LOG, "\n")
