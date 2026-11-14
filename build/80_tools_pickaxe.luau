--!nocheck
-- 80_tools_pickaxe.luau : 곡괭이 Tool 키트 (디자인팀, 웨이브 2 T08)
-- 만드는 것: ReplicatedStorage.Assets.Pickaxes.Pickaxe_01(낡은 곡괭이)·Pickaxe_02(돌 곡괭이) Tool 2개 (레벨 디자인 §4.1~§4.3, 계획 4.2·4.7).
--   Pickaxes 폴더는 공유 폴더라 지우지 않는다. 이 키트는 Pickaxe_01·Pickaxe_02 두 개만 지우고 다시 만든다(ReplicatedStorage.Assets 도 있으면 그대로 쓴다).
--   Tool: RequiresHandle = true, CanBeDropped = false, ManualActivationOnly = true, Grip = CFrame.new(0, -0.55, 0), ToolTip = 단계 이름,
--     속성 Tier(number)·DisplayName(string)·Kind = "Pickaxe". 부품 13 + WeldConstraint 12(Part0 = Handle, Part1 = 나머지 부품 하나씩, Handle 의 자식).
--   Handle 은 Block 0.30 x 2.50 x 0.30 이다(W2-01: Cylinder 는 축이 로컬 x 라서 Tool.Grip 이 자루를 따라가지 않는다). 손잡이 감김 부품(Grip, GripRing·GripBand,
--     Lash1~Lash3)도 Cylinder 가 아니라 Block 이고 회전이 없다(W2-29: 사각 자루의 대각 0.424 모서리가 원통 지름 0.38~0.40 밖으로 나와 나무색 세로줄이 보였다).
--     그래서 이 키트의 부품은 모두 Block 이다(Cylinder 0). 위치·회전은 ToolSpace(원점 = Handle 중심, y 자루 위, z 앞)다(레벨 디자인 §4.1).
--   모든 부품 Anchored = false, Massless = true, CanCollide·CanTouch·CanQuery = false, CastShadow = false (PR-12). 스크립트·Sound·Highlight·메시 없음.
--   용접은 부품 CFrame 을 모두 놓은 뒤에 만든다(W2-06: WeldConstraint 에는 C0·C1 이 없다). Edit 에서는 물리가 돌지 않으므로 움직여 보지 않고,
--     그래프(12개, Part0 = Handle, 고립 부품 0)와 Handle 기준 상대 CFrame 숫자로 점검한다. 손에서의 방향(Grip)은 T10 이 눈으로 확인한다.
--   buildPickaxe(tier)는 TIERS 표의 행으로 만든다. 3~16단계는 2주 차(레벨 디자인 §4.4)에 TIERS 에 행을 더해 같은 함수로 만든다.
-- 실행: lib/00_common + 이 파일을 이어 붙여 Edit 모드에서 실행(data/zone1_layout 은 필요 없다). ARGS.snap = true 이면 만들지 않고 snapshot 만 돌려준다.

local GRIP = CFrame.new(0, -0.55, 0) -- 레벨 디자인 §4.1(R15 기준)
local WOOD, FABRIC, PLASTIC, METAL = Enum.Material.Wood, Enum.Material.Fabric, Enum.Material.SmoothPlastic, Enum.Material.Metal

-- 부품 행: { 이름, 모양, 크기 x, y, z(엔진 Size), 위치 x, y, z, 색, 재질, 회전 x, y, z(도) }. 지금은 모두 Block 이다(감김 부품도 Block, 회전 0, W2-29).
--   모양 열은 남겨 둔다(3~16단계에서 다른 모양이 필요하면 쓴다. Cylinder 는 Size = (축 길이, 지름, 지름) 에 회전 z = 90 으로 세운다).
local TIERS = {
	{ name = "Pickaxe_01", display = "낡은 곡괭이", rows = {
		{ "Handle", "Block", 0.30, 2.50, 0.30, 0, 0, 0, rgb(148, 100, 60), WOOD },
		{ "Grip", "Block", 0.36, 0.65, 0.36, 0, -0.78, 0, rgb(74, 52, 38), FABRIC },
		{ "GripRing", "Block", 0.40, 0.06, 0.40, 0, -0.46, 0, rgb(46, 34, 26), PLASTIC },
		{ "Pommel", "Block", 0.40, 0.15, 0.40, 0, -1.28, 0, rgb(46, 34, 26), PLASTIC },
		{ "Socket", "Block", 0.42, 0.45, 0.45, 0, 1.03, 0, rgb(96, 98, 108), METAL },
		{ "ArmF1", "Block", 0.34, 0.31, 0.42, 0, 1.03, 0.40, rgb(150, 146, 150), METAL, 6 },
		{ "ArmF2", "Block", 0.28, 0.25, 0.37, 0, 0.96, 0.74, rgb(150, 146, 150), METAL, 18 },
		{ "ArmF3", "Block", 0.22, 0.18, 0.26, 0, 0.86, 0.97, rgb(196, 120, 76), METAL, 32 },
		{ "ArmB1", "Block", 0.34, 0.31, 0.42, 0, 1.03, -0.40, rgb(150, 146, 150), METAL, -6 },
		{ "ArmB2", "Block", 0.28, 0.25, 0.37, 0, 0.96, -0.74, rgb(150, 146, 150), METAL, -18 },
		{ "ArmB3", "Block", 0.22, 0.18, 0.32, 0, 0.84, -1.01, rgb(170, 166, 170), METAL, -32 },
		{ "ArmB4", "Block", 0.14, 0.10, 0.24, 0, 0.69, -1.19, rgb(200, 196, 200), METAL, -48 },
		{ "RustPatch", "Block", 0.36, 0.10, 0.34, 0, 1.24, 0.30, rgb(196, 120, 76), METAL, 6 },
	} },
	{ name = "Pickaxe_02", display = "돌 곡괭이", rows = {
		{ "Handle", "Block", 0.30, 2.50, 0.30, 0, 0, 0, rgb(178, 128, 74), WOOD },
		{ "Grip", "Block", 0.36, 0.70, 0.36, 0, -0.80, 0, rgb(205, 170, 110), FABRIC },
		{ "GripBand", "Block", 0.40, 0.07, 0.40, 0, -0.44, 0, rgb(120, 86, 56), PLASTIC },
		{ "Pommel", "Block", 0.42, 0.16, 0.42, 0, -1.29, 0, rgb(110, 100, 92), PLASTIC },
		{ "Hub", "Block", 0.56, 0.56, 0.60, 0, 1.00, 0, PAL.OreStoneDark, PLASTIC },
		{ "ArmF1", "Block", 0.50, 0.46, 0.50, 0, 1.02, 0.54, PAL.OreStone, PLASTIC, 10 },
		{ "ArmF2", "Block", 0.36, 0.34, 0.44, 0, 0.86, 0.99, PAL.OreStoneLight, PLASTIC, 34 },
		{ "ArmB1", "Block", 0.50, 0.46, 0.50, 0, 1.02, -0.54, PAL.OreStone, PLASTIC, -10 },
		{ "ArmB2", "Block", 0.36, 0.34, 0.44, 0, 0.86, -0.99, PAL.OreStoneLight, PLASTIC, -34 },
		{ "Lash1", "Block", 0.36, 0.07, 0.36, 0, 0.52, 0, rgb(214, 184, 124), FABRIC },
		{ "Lash2", "Block", 0.36, 0.07, 0.36, 0, 0.60, 0, rgb(214, 184, 124), FABRIC },
		{ "Lash3", "Block", 0.36, 0.07, 0.36, 0, 0.68, 0, rgb(214, 184, 124), FABRIC },
		{ "Chip", "Block", 0.14, 0.14, 0.14, 0, 1.32, 0, rgb(236, 234, 248), PLASTIC, 45, 0, 45 },
	} },
}

local function rowCFrame(d)
	return CFrame.new(d[6], d[7], d[8]) * CFrame.Angles(rad(d[11] or 0), rad(d[12] or 0), rad(d[13] or 0))
end

-- lib 의 P 는 늘 Anchored = true 로 만들고 Massless 옵션이 없다. 그래서 P 로 만든 뒤 Tool 부품 규칙으로 바꾼다.
-- P 는 이미 CanCollide·CanQuery·CanTouch·CastShadow = false 로 만든다(옵션 없음).
local function toolPart(tool, d)
	local p = P(tool, d[1], V(d[3], d[4], d[5]), rowCFrame(d), d[9], { shape = d[2], material = d[10] })
	p.Anchored = false
	p.Massless = true
	return p
end

local function buildPickaxe(tier)
	local spec = TIERS[tier]
	assert(spec, "buildPickaxe: 단계 " .. tostring(tier) .. " 는 아직 없다(3~16단계는 2주 차, 레벨 디자인 §4.4)")
	local tool = Instance.new("Tool")
	tool.Name = spec.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.ManualActivationOnly = true
	tool.Grip = GRIP
	tool.ToolTip = spec.display
	tool:SetAttribute("Tier", tier)
	tool:SetAttribute("DisplayName", spec.display)
	tool:SetAttribute("Kind", "Pickaxe")
	local made = {}
	for _, d in ipairs(spec.rows) do
		made[d[1]] = toolPart(tool, d)
	end
	-- 용접: 부품 CFrame 을 모두 놓은 뒤에 만든다(W2-06)
	local handle = made.Handle
	for _, d in ipairs(spec.rows) do
		if d[1] ~= "Handle" then
			local w = Instance.new("WeldConstraint")
			w.Name = "Weld_" .. d[1]
			w.Part0 = handle
			w.Part1 = made[d[1]]
			w.Parent = handle
		end
	end
	return tool
end

if ARGS.snap then
	local ra = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local h, n = snapshot(ra and ra:FindFirstChild("Pickaxes"))
	return string.format("Pickaxes=%s/%d", tostring(h), n)
end

kitBegin("80_tools_pickaxe", 26)
local repA = ensureFolder(game:GetService("ReplicatedStorage"), "Assets")
local pickF = ensureFolder(repA, "Pickaxes")
for tier = 1, #TIERS do
	local old = pickF:FindFirstChild(TIERS[tier].name)
	if old then old:Destroy() end
	buildPickaxe(tier).Parent = pickF
end

-- ===== 자체 점검 (읽어서 확인한다. 이름·속성은 따로 적은 기대값으로, 위치는 표 행으로 대조) =====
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
local EXPECT_NAMES = {
	"Handle Grip GripRing Pommel Socket ArmF1 ArmF2 ArmF3 ArmB1 ArmB2 ArmB3 ArmB4 RustPatch",
	"Handle Grip GripBand Pommel Hub ArmF1 ArmF2 ArmB1 ArmB2 Lash1 Lash2 Lash3 Chip",
}
local EXPECT_TIP = { "낡은 곡괭이", "돌 곡괭이" }
-- W2-29: 손잡이 감김 부품의 크기(따로 적은 기대값). 모두 Block 이고 Handle 기준 회전이 없다
local EXPECT_WIND = {
	{ Grip = { 0.36, 0.65, 0.36 }, GripRing = { 0.40, 0.06, 0.40 } },
	{ Grip = { 0.36, 0.70, 0.36 }, GripBand = { 0.40, 0.07, 0.40 }, Lash1 = { 0.36, 0.07, 0.36 }, Lash2 = { 0.36, 0.07, 0.36 }, Lash3 = { 0.36, 0.07, 0.36 } },
}
local summary, nTools, nPartsAll, nWeldsAll = {}, 0, 0, 0
for tier = 1, 2 do
	local spec = TIERS[tier]
	local t = pickF:FindFirstChild(spec.name)
	if not (t and t:IsA("Tool")) then
		bad("%s 없음(Tool 아님)", spec.name)
	else
		nTools += 1
		local tn = spec.name
		if not (t.RequiresHandle == true and t.CanBeDropped == false and t.ManualActivationOnly == true) then bad("%s Tool 속성(RequiresHandle·CanBeDropped·ManualActivationOnly) 위반", tn) end
		if t.ToolTip ~= EXPECT_TIP[tier] then bad("%s ToolTip 불일치", tn) end
		if not cfNear(t.Grip, CFrame.new(0, -0.55, 0)) then bad("%s Grip 이 CFrame.new(0, -0.55, 0) 아님", tn) end
		local nAttr = 0
		for _ in pairs(t:GetAttributes()) do nAttr += 1 end
		if nAttr ~= 3 or t:GetAttribute("Tier") ~= tier or t:GetAttribute("DisplayName") ~= EXPECT_TIP[tier] or t:GetAttribute("Kind") ~= "Pickaxe" then bad("%s 속성(Tier·DisplayName·Kind) 불일치(개수 %d)", tn, nAttr) end
		local handle = t:FindFirstChild("Handle")
		if not (handle and handle:IsA("Part") and handle.Shape == Enum.PartType.Block and (handle.Size - V(0.30, 2.50, 0.30)).Magnitude < 1e-4) then
			bad("%s Handle 이 Block 0.30x2.50x0.30 아님(W2-01)", tn)
		end
		if handle and not cfNear(handle.CFrame, CFrame.identity) then bad("%s Handle CFrame 이 원점이 아님", tn) end
		local parts, welds, others = {}, {}, 0
		for _, d in ipairs(t:GetDescendants()) do
			if d:IsA("BasePart") then
				parts[#parts + 1] = d
			elseif d:IsA("WeldConstraint") then
				welds[#welds + 1] = d
			else
				others += 1
			end
			if #CollectionService:GetTags(d) > 0 then bad("%s/%s 태그가 붙어 있음", tn, d.Name) end
		end
		if others > 0 then bad("%s 부품·WeldConstraint 말고 다른 클래스 %d", tn, others) end
		nPartsAll += #parts
		nWeldsAll += #welds
		if #parts ~= 13 or #welds ~= 12 then bad("%s 부품 %d·용접 %d (기대 13·12)", tn, #parts, #welds) end
		local names = {}
		for _, p in ipairs(parts) do
			names[#names + 1] = p.Name
			if p.Anchored or not p.Massless or p.CanCollide or p.CanTouch or p.CanQuery or p.CastShadow then bad("%s/%s 물리 플래그 위반(PR-12)", tn, p.Name) end
		end
		if norm(table.concat(names, " ")) ~= norm(EXPECT_NAMES[tier]) then bad("%s 부품 이름 불일치", tn) end
		local seen, partners = {}, {}
		for _, w in ipairs(welds) do
			if w.Part0 ~= handle or not w.Part1 or w.Part1 == handle or not w.Enabled then bad("%s/%s 용접 Part0·Part1·Enabled 위반", tn, w.Name) end
			if w.Part1 then
				if partners[w.Part1] then bad("%s Part1 중복 %s", tn, w.Part1.Name) end
				partners[w.Part1] = true
			end
		end
		if handle then seen[handle] = true end
		for _ = 1, 16 do -- 용접 그래프를 Handle 에서 퍼뜨려 본다(깊이 상한 16)
			local grew = false
			for _, w in ipairs(welds) do
				if w.Part0 and w.Part1 then
					if seen[w.Part0] and not seen[w.Part1] then seen[w.Part1] = true grew = true
					elseif seen[w.Part1] and not seen[w.Part0] then seen[w.Part0] = true grew = true end
				end
			end
			if not grew then break end
		end
		local isolated = 0
		for _, p in ipairs(parts) do
			if not seen[p] then isolated += 1 end
		end
		if isolated > 0 then bad("%s 고립 부품 %d", tn, isolated) end
		local maxPos, maxRot = 0, 1
		for _, d in ipairs(spec.rows) do
			local p = t:FindFirstChild(d[1])
			if not p then
				bad("%s/%s 없음", tn, d[1])
			else
				local rcf = handle.CFrame:ToObjectSpace(p.CFrame)
				local want = rowCFrame(d)
				maxPos = math.max(maxPos, (rcf.Position - want.Position).Magnitude)
				maxRot = math.min(maxRot, rcf.RightVector:Dot(want.RightVector), rcf.UpVector:Dot(want.UpVector), rcf.LookVector:Dot(want.LookVector))
				if not cfNear(rcf, want) then bad("%s/%s Handle 기준 상대 CFrame 이 표와 다름", tn, d[1]) end
				if p.Shape ~= Enum.PartType[d[2]] or p.Material ~= d[10] then bad("%s/%s 모양·재질 불일치", tn, d[1]) end
			end
		end
		-- W2-29: 모든 부품이 Block 이고, 감김 부품은 따로 적은 크기와 같고 Handle 기준 회전이 없다
		local nNotBlock, nWind = 0, 0
		for _, p in ipairs(parts) do
			if p.Shape ~= Enum.PartType.Block then nNotBlock += 1 end
		end
		if nNotBlock > 0 then bad("%s Block 이 아닌 부품 %d (모두 Block 이어야 한다, W2-29)", tn, nNotBlock) end
		for wn, ws in pairs(EXPECT_WIND[tier]) do
			local p = t:FindFirstChild(wn)
			if not (p and handle) then
				bad("%s/%s 없음(감김 부품)", tn, wn)
			else
				nWind += 1
				local rcf = handle.CFrame:ToObjectSpace(p.CFrame)
				if (p.Size - V(ws[1], ws[2], ws[3])).Magnitude > 1e-4 then bad("%s/%s 크기 %.2fx%.2fx%.2f 가 W2-29 값과 다름", tn, wn, p.Size.X, p.Size.Y, p.Size.Z) end
				if not cfNear(rcf, CFrame.new(rcf.Position)) then bad("%s/%s 에 회전이 있음(W2-29: 회전 0)", tn, wn) end
			end
		end
		summary[#summary + 1] = string.format("%s (%s): 부품 %d, 용접 %d, 고립 %d, Handle %s %.2fx%.2fx%.2f, Block 아닌 부품 %d, 감김 Block 확인 %d, 상대 CFrame 최대 오차 %.1e (회전 내적 최소 %.7f)", tn, spec.display, #parts, #welds, isolated,
			handle and handle.Shape.Name or "?", handle and handle.Size.X or 0, handle and handle.Size.Y or 0, handle and handle.Size.Z or 0, nNotBlock, nWind, maxPos, maxRot)
	end
end
local e1 = assertNoExternalAssets(pickF, { allow = { "Tool", "WeldConstraint" } })
local nBanned = 0
for _, d in ipairs(pickF:GetDescendants()) do
	if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Highlight") or d:IsA("MeshPart") or d:IsA("SpecialMesh") then nBanned += 1 end
end
if #e1 > 0 or nBanned > 0 then bad("외부 에셋·허용 밖 클래스 %d, 스크립트·Sound·Highlight·메시 %d", #e1, nBanned) end
if nTools ~= 2 or nPartsAll ~= 26 or nWeldsAll ~= 24 then bad("개수 불일치: Tool %d, 부품 %d, 용접 %d (기대 2, 26, 24)", nTools, nPartsAll, nWeldsAll) end
local hash, count = snapshot(pickF)
for _, line in ipairs(summary) do log(line) end
log("Tool %d, 부품 %d, 용접 %d, 외부 에셋·허용 밖 클래스 %d, 스크립트·Sound·Highlight·메시 %d", nTools, nPartsAll, nWeldsAll, #e1, nBanned)
log("점검 불일치 %d건 -> %s%s, snapshot Pickaxes %s (인스턴스 %d)", #problems, #problems == 0 and "OK" or "FAIL", okKit and "" or " (부품 예산 초과)", tostring(hash), count)
for i = 1, math.min(#problems, 12) do log("  불일치: %s", problems[i]) end
for i = 1, math.min(#e1, 6) do log("  에셋: %s", e1[i]) end
return table.concat(LOG, "\n")
