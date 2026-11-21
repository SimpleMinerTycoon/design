--!nocheck
-- 45_secrets.luau : 존 1 숨은 상자 키트 (디자인팀, 웨이브 3 Z5b, 패키지 Z5)
-- 만드는 것: Workspace.Zone1.Secrets (이 폴더만 지우고 다시 만든다. Workspace.Zone1 은 공유 폴더라 지우거나 다시 만들지 않는다)
--   <CacheId> Model 4 (OakBack, NorthEastLedge, MidWestShoulder, SpireBack): 태그 Cache, 속성 CacheId(이름과 같다), PrimaryPart = Chest, Atomic
--     Chest(Part 1, 자식 PromptAttachment) + Lid(Model, 피벗 = 뒤쪽 경첩 중앙) + Glint1·Glint2(Neon 0.6) + Deco1~5   (상자 하나 10부품)
--   <CacheId>_Rocks(Folder) 4: 가림 바위 1~2개(합 6부품). Secrets 바로 아래에 둔다.
--   NorthEastLedge_Steps(Folder): Ledge(바위 턱, 윗면 5.0) + Step1~4(디딤돌). 태그 Ground, CanCollide, CanQuery true (Structure 가 아니다: 지면 광선과 사망 지점 부활이 Ground 를 요구한다)
-- 상자·바위·Glint·Deco 는 모두 장식이다: Anchored, 충돌·질의·접촉 끔, 태그 없음, CastShadow 끔, 투명 0. ProximityPrompt·스크립트·Sound 는 없다(프롬프트는 Z5a 가 서버에서 만든다).
-- 합계 51부품(상자 40 + 바위 6 + 턱 1 + 디딤돌 4), Neon 8(Glint). 렌더 예산 목표 45~55.
-- 상자 모양(로컬 프레임: 원점 = 상자 바닥 중심, +Z = 앞(열리는 쪽), -Z = 뒤(경첩), 모델 전체가 같은 프레임):
--   Chest 3.2 x 1.5 x 2.2 (중심 y 0.75) / Lid: LidTop 3.4 x 0.6 x 2.4 (y 1.5~2.1) + LidRidge 3.0 x 0.2 x 1.6 (y 2.1~2.3) / 피벗 = (0, 1.5, -1.1) = 뒤쪽 경첩 선의 중앙.
--   뚜껑 열기: Lid:PivotTo(Lid:GetPivot() * CFrame.Angles(math.rad(-105), 0, 0)) = 피벗 X축이 경첩 축이고, -105도로 돌리면 앞쪽이 위로 열린다.
--   PromptAttachment 월드 위치 = Lid 경계 상자 중심 + (0, 1.5, 0) (상자 바닥 + 3.4). Glint1 = Lid 경계 상자 중심 + (0, 3.0, 0), Glint2 = + (0.5, 3.8, 0).
--   서버는 상자 위치를 Cache:GetPivot() 으로 읽는다(= Chest 중심. Chest.PivotOffset 은 기본이다).
-- 자리(W3-50, x z): OakBack (-74, -22) 바닥 0.40 / NorthEastLedge (78, -100) 바닥 5.00(턱 윗면) / MidWestShoulder (-58, -186) 바닥 0.40 / SpireBack (-2.5, -318) 바닥 0.56(첨탑 앞 광장 바깥 판 윗면).
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 실행. ARGS.snap = true 이면 만들지 않고 snapshot 해시만 돌려준다.
-- 웨이브 3(W3-01): 새 폴더를 DataModel 밖에서 다 만든 뒤 옛 Secrets 를 지우고 새 폴더를 붙이는 일을 양보 없이 한 번에 한다.

if ARGS.snap then
	local h, n = snapshot(workspace:FindFirstChild("Zone1") and workspace.Zone1:FindFirstChild("Secrets"))
	return string.format("Secrets %s/%d", tostring(h), n)
end

kitBegin("45_secrets", 55)
local zone1 = zone1Root()
local ATOMIC = Enum.ModelStreamingMode.Atomic
local GROUND = { collide = true, tag = "Ground" }
local secrets = Instance.new("Folder")
secrets.Name = "Secrets"
secrets:SetAttribute("BuildKit", "45_secrets")

-- 상자 하나의 치수(로컬 프레임). 모든 상자가 같다
local BODY = V(3.2, 1.5, 2.2)
local LID_TOP, LID_RIDGE = V(3.4, 0.6, 2.4), V(3.0, 0.2, 1.6)
local HINGE = { y = 1.5, z = -1.1 } -- 뒤쪽 경첩 선: 몸통 윗면(y 1.5)과 몸통 뒷면(z -1.1)이 만나는 선의 중앙
local GLINT = V(0.6, 0.6, 0.6)

-- 상자 자리. front = 앞쪽(+Z)이 향하는 방향(도, 월드 +z 에서 +x 쪽으로 잰다. 0 = +z, 90 = +x). 길·디딤돌 쪽을 보게 한다
local CACHES = {
	{ id = "OakBack", x = -74, z = -22, y0 = 0.40, front = 70, body = "Wood", lid = "WoodLight", ridge = "Wood", strap = "Iron", plate = "Gold", trim = "WoodDark" },
	{ id = "NorthEastLedge", x = 78, z = -100, y0 = 5.00, front = 285, body = "Brown", lid = "WoodLight", ridge = "Brown", strap = "Steel", plate = "Gold", trim = "WoodDark" },
	{ id = "MidWestShoulder", x = -58, z = -186, y0 = 0.40, front = 75, body = "WoodDark", lid = "Wood", ridge = "WoodDark", strap = "Gold", plate = "Red", trim = "Wood" },
	{ id = "SpireBack", x = -2.5, z = -318, y0 = 0.56, front = 0, body = "StoneDark", lid = "StoneLight", ridge = "StoneDark", strap = "Crystal", plate = "CrystalTip", trim = "CliffDeepC" },
}

local chestInfo = {}
for _, c in ipairs(CACHES) do
	local fr = at(c.x, c.y0, c.z, 0, c.front, 0) -- 원점 = 상자 바닥 중심, +Z = 앞
	local m = M(secrets, c.id, { stream = ATOMIC, tag = "Cache", attrs = { CacheId = c.id } })
	local chest = P(m, "Chest", BODY, rel(fr, 0, BODY.Y / 2, 0), c.body)
	m.PrimaryPart = chest
	-- 뚜껑 모델: 피벗 = 뒤쪽 경첩 선의 중앙, 방향은 Chest 와 같다
	local lid = M(m, "Lid")
	P(lid, "LidTop", LID_TOP, rel(fr, 0, BODY.Y + LID_TOP.Y / 2, 0), c.lid)
	P(lid, "LidRidge", LID_RIDGE, rel(fr, 0, BODY.Y + LID_TOP.Y + LID_RIDGE.Y / 2, 0), c.ridge)
	lid.WorldPivot = rel(fr, 0, HINGE.y, HINGE.z)
	-- 반짝이: 뚜껑 경계 상자 중심 위. 금빛 Neon 정육면체 0.6 둘
	local lidCenter = lid:GetBoundingBox().Position
	P(m, "Glint1", GLINT, CFrame.new(lidCenter + V(0, 3.0, 0)), "Gold", { material = Enum.Material.Neon })
	P(m, "Glint2", GLINT, CFrame.new(lidCenter + V(0.5, 3.8, 0)), "Gold", { material = Enum.Material.Neon })
	-- 장식 5: Deco1 자물쇠 판(뚜껑과 몸통 사이 앞면), Deco2·3 쇠띠, Deco4 밑동 테두리(색 trim), Deco5 열쇠 구멍
	P(m, "Deco1", V(0.7, 0.8, 0.2), rel(fr, 0, 1.45, 1.2), c.plate)
	P(m, "Deco2", V(0.4, 1.15, 2.4), rel(fr, -1.1, 0.775, 0), c.strap)
	P(m, "Deco3", V(0.4, 1.15, 2.4), rel(fr, 1.1, 0.775, 0), c.strap)
	P(m, "Deco4", V(3.4, 0.2, 2.4), rel(fr, 0, 0.1, 0), c.trim)
	P(m, "Deco5", V(0.16, 0.34, 0.1), rel(fr, 0, 1.4, 1.35), "Ink")
	-- 서버가 프롬프트를 붙일 자리: Chest 아래 Attachment. 월드 위치 = 뚜껑 경계 상자 중심 + (0, 1.5, 0)
	local att = Instance.new("Attachment")
	att.Name = "PromptAttachment"
	att.Position = chest.CFrame:PointToObjectSpace(lidCenter + V(0, 1.5, 0))
	att.Parent = chest
	local np = 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then np += 1 end
	end
	chestInfo[#chestInfo + 1] = string.format("%s Chest 중심 (%.2f, %.2f, %.2f) 바닥 y %.2f 앞 %d도 부품 %d", c.id, chest.Position.X, chest.Position.Y, chest.Position.Z, c.y0, c.front, np)
end

-- 가림 바위: <CacheId>_Rocks 폴더(Secrets 바로 아래). 상자마다 1~2개, 합 6. 장식(충돌·질의 없음)이라 길을 막지 않고 프롬프트 시선도 막지 않는다
--   x z, 크기, 돌린 각(yaw 도, 기울임 도 x z), 색. 바닥에서 0.35 묻는다.
local ROCKS = {
	OakBack = {
		{ "Rock1", -77.5, -17.5, V(3.8, 2.6, 3.2), 25, 6, -5, "CliffA", 0.40 },
		{ "Rock2", -71.5, -16.0, V(3.2, 2.2, 2.8), -20, -5, 6, "CliffB", 0.40 },
	},
	NorthEastLedge = {
		{ "Rock1", 69.0, -93.5, V(3.6, 2.4, 3.0), 15, 5, -6, "CliffB", 0.40 },
	},
	MidWestShoulder = {
		{ "Rock1", -53.0, -181.5, V(3.8, 2.6, 3.2), 30, -6, 5, "CliffMidA", 0.40 },
		{ "Rock2", -54.5, -190.5, V(3.2, 2.2, 2.8), -25, 5, 5, "CliffMidB", 0.40 },
	},
	SpireBack = {
		{ "Rock1", -7.0, -314.5, V(3.6, 2.4, 3.0), 20, 5, -5, "CliffDeepB", 0.56 },
	},
}
for _, c in ipairs(CACHES) do
	local folder = F(secrets, c.id .. "_Rocks")
	for _, r in ipairs(ROCKS[c.id]) do
		local size = r[4]
		P(folder, r[1], size, at(r[2], r[9] + size.Y / 2 - 0.35, r[3], r[6], r[5], r[7]), r[8])
	end
end

-- 바위 턱과 디딤돌(NorthEastLedge_Steps): 턱 10 x 4.6 x 8 (중심 (78, 2.7, -100), 윗면 5.0). 디딤돌 3 x 3, 서쪽(길 쪽)으로 z -100 선을 따라 x 59·63·67·71.
--   Step1(59)부터 턱 쪽으로 올라가며 윗면이 1.3 · 2.3 · 3.3 · 4.2 이고 턱 윗면은 5.0 이다(지면 0.4 -> 1.3 -> 2.3 -> 3.3 -> 4.2 -> 5.0, 한 칸 1.0 이하). 디딤돌 사이 간격 1.0.
--   디딤돌은 바닥에서 0.1 묻는다(바닥 0.3). 태그 Ground(Structure 가 아니다), CanCollide, CanQuery true.
local steps = F(secrets, "NorthEastLedge_Steps")
P(steps, "Ledge", V(10, 4.6, 8), at(78, 2.7, -100), "CliffA", GROUND)
local STEP_X, STEP_TOP = { 59, 63, 67, 71 }, { 1.3, 2.3, 3.3, 4.2 }
for i = 1, 4 do
	local t = STEP_TOP[i] - 0.3
	P(steps, "Step" .. i, V(3, t, 3), at(STEP_X[i], 0.3 + t / 2, -100), "StoneLight", GROUND)
end

-- 바꿔 끼우기(W3-01): 같은 이름의 옛 폴더를 지우고 새 폴더를 붙인다(양보 없음)
local old = zone1:FindFirstChild("Secrets")
if old then old:Destroy() end
secrets.Parent = zone1

-- 자체 점검
local okBudget = kitEnd()
local bad1 = assertContract(secrets)
local bad2 = assertNoExternalAssets(secrets, { allow = { "Attachment" } })
local h1, c1 = snapshot(secrets)
local nCache, nAtt, nGlint, nNeon, nDeco, nRock, nStep, nPrompt, nScript = 0, 0, 0, 0, 0, 0, 0, 0, 0
for _, d in ipairs(secrets:GetDescendants()) do
	if d:IsA("Model") and CollectionService:HasTag(d, "Cache") then nCache += 1 end
	if d:IsA("Attachment") and d.Name == "PromptAttachment" then nAtt += 1 end
	if d:IsA("BasePart") then
		if string.sub(d.Name, 1, 5) == "Glint" then nGlint += 1 end
		if d.Material == Enum.Material.Neon then nNeon += 1 end
		if string.sub(d.Name, 1, 4) == "Deco" then nDeco += 1 end
		if string.sub(d.Name, 1, 4) == "Rock" then nRock += 1 end
		if string.sub(d.Name, 1, 4) == "Step" then nStep += 1 end
	end
	if d:IsA("ProximityPrompt") then nPrompt += 1 end
	if d:IsA("LuaSourceContainer") or d:IsA("Sound") then nScript += 1 end
end
log("Secrets 계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, 예산 %s", #bad1, #bad2, okBudget and "안" or "초과")
log("Cache %d, PromptAttachment %d, Glint %d(Neon %d), Deco %d, 바위 %d, 디딤돌 %d, ProximityPrompt %d, 스크립트·Sound %d", nCache, nAtt, nGlint, nNeon, nDeco, nRock, nStep, nPrompt, nScript)
log("snapshot Secrets %s (인스턴스 %d)", tostring(h1), c1)
for _, s in ipairs(chestInfo) do log("  %s", s) end
for i = 1, math.min(#bad1, 6) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad2, 6) do log("  에셋: %s", bad2[i]) end
return table.concat(LOG, "\n")
