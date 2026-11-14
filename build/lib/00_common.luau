--!nocheck
-- lib/00_common.luau : 존 1 맵 키트 공용 라이브러리 (디자인팀, 웨이브 1 T05)
-- 실행 문자열 = 이 파일 + data/zone1_layout.luau + 키트 파일을 이 순서로 이어 붙인 것이다(레벨 디자인 §6.3).
--   Studio execute_luau 는 require 가 안 되므로 한 함수 안에 이어 붙여 실행한다. Edit 모드에서만(플레이 중 금지).
--   키트마다 자기 폴더(예: Workspace.Zone1.Ground)만 지우고 다시 만든다. 남의 폴더·공유 폴더는 건드리지 않는다.
-- 이 파일이 주는 것: CEO 답 스위치 3개, 팔레트, 헬퍼 P/D/M/F/at/signGui, 부품 예산 카운터, 공용 점검 함수
--   snapshot / assertNoExternalAssets / assertContract / rayGrid(deadline 선택) / assertNothingSecretInWorkspace (T08·T09·Z5b 재사용).
--   점검할 루트(폴더)가 nil 이면 그 검사는 SKIP 이다: snapshot → nil, 0 / assertNoExternalAssets·assertContract → {}, 0, "SKIP" / rayGrid → nil.
--   키트는 마지막에 return table.concat(LOG, "\n") 로 결과를 돌려준다.
-- 규칙: 월드 부품은 전부 Anchored, 충돌 있는 부품은 CanQuery true + 태그(Ground/Cliff/Structure), 장식은 충돌·질의 없음,
--   스크립트·Sound·MeshPart·Union·Texture 0, 색은 아래 Palettes.Meadow 이름으로만 쓴다.

-- ===== CEO 답 스위치 (워크플로가 답을 넣는다. 모든 키트가 같은 값을 쓴다) =====
local RESERVE_E07_E10 = true          -- Q6: true면 OreSpawn 192 + 예비 16(E07·E10, TempReserve, 태그 없음), false면 OreSpawn 208
local BUILD_CONSTRUCTION_FENCE = true -- Q11: false면 공사 울타리·표지·투명 벽 없이 Socket(PetCampYard)만
local BUILD_SHOP_STALL = true         -- Q17: false면 임시 가판(ShopStall) 생략 (Socket CoinEgg 는 그대로)

ARGS = ARGS or {}
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local rad = math.rad
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

-- ===== 팔레트 (레벨 디자인 §5.1. 색은 여기에만 두고 다른 곳은 이름으로 쓴다. 존 2~8은 이 표를 교체해 재색칠) =====
local Palettes = {
	Meadow = {
		Grass = rgb(95, 205, 85), GrassLight = rgb(125, 225, 95), GrassDark = rgb(70, 170, 75),
		Lime = rgb(168, 205, 92), Slate = rgb(118, 128, 165), OuterGround = rgb(76, 160, 86),
		Sand = rgb(232, 190, 120), Dirt = rgb(140, 100, 72), DirtLight = rgb(168, 124, 88),
		Cream = rgb(238, 218, 170), CreamLight = rgb(255, 236, 190), Cream2 = rgb(255, 245, 225), PlazaRim = rgb(196, 160, 110),
		Wood = rgb(160, 100, 55), WoodLight = rgb(205, 125, 60), WoodDark = rgb(110, 70, 45),
		StoneLight = rgb(190, 185, 215), StoneDark = rgb(150, 146, 176),
		Gold = rgb(255, 205, 60), Red = rgb(230, 75, 65), Blue = rgb(70, 150, 255),
		LanternGlow = rgb(255, 230, 120), PortalLocked = rgb(150, 40, 60), Iron = rgb(60, 60, 76),
		Skin = rgb(255, 214, 170), NpcPants = rgb(70, 70, 120), Steel = rgb(190, 200, 222), Brown = rgb(168, 106, 50),
		CliffA = rgb(150, 140, 175), CliffB = rgb(178, 168, 205), CliffC = rgb(120, 112, 150), CliffStrata = rgb(200, 150, 110),
		CliffMidA = rgb(176, 140, 120), CliffMidB = rgb(205, 165, 135), CliffMidC = rgb(140, 108, 95), CliffMidStrata = rgb(230, 190, 140),
		CliffDeepA = rgb(100, 92, 140), CliffDeepB = rgb(130, 120, 175), CliffDeepC = rgb(72, 64, 110), CliffDeepStrata = rgb(150, 120, 190),
		Trunk = rgb(160, 100, 55), Leaf1 = rgb(80, 200, 70), Leaf2 = rgb(100, 215, 85), Leaf3 = rgb(70, 185, 65), Leaf4 = rgb(110, 225, 95),
		Pine1 = rgb(85, 200, 90), Pine2 = rgb(60, 175, 75), Tuft = rgb(90, 200, 80), Stem = rgb(60, 160, 60),
		FlowerY = rgb(255, 220, 70), FlowerP = rgb(255, 120, 170), FlowerW = rgb(255, 255, 255), FlowerB = rgb(120, 190, 255),
		Crystal = rgb(40, 215, 255), CrystalTip = rgb(150, 240, 255),
		OreStone = rgb(196, 192, 220), OreStoneLight = rgb(222, 218, 240), OreStoneDark = rgb(160, 156, 188), OreStoneChip = rgb(180, 176, 204),
		OreCoal = rgb(58, 58, 76), OreCoalLight = rgb(78, 78, 100), OreCoalDark = rgb(38, 38, 52), OreCoalShine = rgb(150, 160, 190),
		OreCopperRock = rgb(96, 78, 88), OreCopperRockLight = rgb(118, 96, 108),
		OreCopperVein = rgb(255, 150, 64), OreCopperTip = rgb(255, 210, 140), OrePatina = rgb(70, 215, 190),
		Wheel = rgb(70, 70, 88),
		White = rgb(255, 255, 255), Ink = rgb(27, 22, 51), SkyPale = rgb(205, 228, 255),
	},
}
local ZONE = { Id = 1, Name = "초원 채석장", Origin = CFrame.identity, Palette = Palettes.Meadow }
local PAL = ZONE.Palette

-- ===== 로그와 부품 예산 카운터 =====
local LOG = {}
local function log(msg, ...)
	LOG[#LOG + 1] = select("#", ...) > 0 and string.format(msg, ...) or msg
end
local KitStats = { name = "?", parts = 0, hidden = 0, budget = 0 }
local function kitBegin(name, budget)
	KitStats.name, KitStats.parts, KitStats.hidden, KitStats.budget = name, 0, 0, budget or 0
end
local function kitEnd()
	local ok = KitStats.budget == 0 or KitStats.parts <= KitStats.budget
	log("KIT %s: parts=%d hidden=%d (예산 %d)%s", KitStats.name, KitStats.parts, KitStats.hidden, KitStats.budget, ok and "" or "  <-- 예산 초과")
	return ok
end

-- ===== 헬퍼 =====
local V = Vector3.new
-- 월드 좌표 CFrame (ZONE.Origin 적용). 회전은 도, CFrame.Angles(rx, ry, rz) 순서.
local function at(x, y, z, rx, ry, rz)
	return ZONE.Origin * CFrame.new(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
end
-- 로컬 프레임 fr 기준 CFrame (회전은 도)
local function rel(fr, x, y, z, rx, ry, rz)
	return fr * CFrame.new(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
end
-- 다각형 안쪽 판정(x, z 평면. poly = { {x, z}, ... })
local function inPoly(poly, x, z)
	local c = false
	local n = #poly
	for i = 1, n do
		local x1, z1 = poly[i][1], poly[i][2]
		local j = i % n + 1
		local x2, z2 = poly[j][1], poly[j][2]
		if (z1 > z) ~= (z2 > z) then
			local xi = x1 + (z - z1) * (x2 - x1) / (z2 - z1)
			if xi > x then c = not c end
		end
	end
	return c
end

-- 부품 하나. o: shape("Block" 기본/"Cylinder"/"Ball"/"Wedge"/"Corner"), material, collide(기본 false), query(기본 = collide),
--   tag, attrs, trans, shadow(기본 false), locked, hidden(투명 마커라 렌더 예산에서 뺀다)
local function P(parent, name, size, cf, color, o)
	o = o or {}
	local shape = o.shape or "Block"
	local p
	if shape == "Wedge" then
		p = Instance.new("WedgePart")
	elseif shape == "Corner" then
		p = Instance.new("CornerWedgePart")
	else
		p = Instance.new("Part")
		if shape == "Cylinder" then
			p.Shape = Enum.PartType.Cylinder
		elseif shape == "Ball" then
			p.Shape = Enum.PartType.Ball
		end
	end
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	local col = type(color) == "string" and PAL[color] or color
	assert(typeof(col) == "Color3", "팔레트에 없는 색: " .. tostring(color) .. " (부품 " .. name .. ")")
	p.Color = col
	p.Material = o.material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local collide = o.collide == true
	p.CanCollide = collide
	if o.query ~= nil then
		p.CanQuery = o.query
	else
		p.CanQuery = collide
	end
	p.CanTouch = false
	p.CastShadow = o.shadow == true
	p.Transparency = o.trans or 0
	if o.locked then p.Locked = true end
	if o.tag then CollectionService:AddTag(p, o.tag) end
	if o.attrs then
		for k, v in pairs(o.attrs) do p:SetAttribute(k, v) end
	end
	p.Parent = parent
	if o.hidden then
		KitStats.hidden += 1
	else
		KitStats.parts += 1
	end
	return p
end

-- 눕는 원판 또는 세운 원기둥: 축이 위(y)인 Cylinder. 지름 dia, 높이(두께) h, cf 는 중심.
local function D(parent, name, dia, h, cf, color, o)
	o = o or {}
	o.shape = "Cylinder"
	return P(parent, name, V(h, dia, dia), cf * CFrame.Angles(0, 0, rad(90)), color, o)
end

-- 부품 표: { 이름, 크기x, 크기y, 크기z, 위치x, 위치y, 위치z, 색, 옵션?, 회전x?, 회전y?, 회전z? } 를 프레임 fr 기준으로 만든다
local function parts(parent, fr, defs)
	for _, d in ipairs(defs) do
		P(parent, d[1], V(d[2], d[3], d[4]), rel(fr, d[5], d[6], d[7], d[10], d[11], d[12]), d[8], d[9])
	end
end

-- 투명 마커·볼륨(ZoneData 볼륨·마커·소켓·구조 지점, OreSpawn): Anchored, Transparency 1, 충돌·질의·접촉 끔, Locked. 렌더 예산에 안 센다.
local function marker(parent, name, size, cf, tag, attrs)
	return P(parent, name, size, cf, "White", { trans = 1, hidden = true, locked = true, tag = tag, attrs = attrs })
end

local function M(parent, name, o)
	o = o or {}
	local m = Instance.new("Model")
	m.Name = name
	if o.stream then m.ModelStreamingMode = o.stream end
	if o.attrs then
		for k, v in pairs(o.attrs) do m:SetAttribute(k, v) end
	end
	if o.tag then CollectionService:AddTag(m, o.tag) end
	m.Parent = parent
	return m
end

local function F(parent, name, kit)
	local f = Instance.new("Folder")
	f.Name = name
	if kit then f:SetAttribute("BuildKit", kit) end
	f.Parent = parent
	return f
end

local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if f and f:IsA("Folder") then return f end
	if f then f:Destroy() end
	f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- Workspace.Zone1 (공유 폴더. 지우지 않고 속성 Zone = 1 과 태그 MapRoot 만 붙인다)
local function zone1Root()
	local z = ensureFolder(workspace, "Zone1")
	z:SetAttribute("Zone", ZONE.Id)
	CollectionService:AddTag(z, "MapRoot")
	return z
end

-- 자기 폴더를 지운다(재실행 안전). 새 폴더는 호출한 쪽이 다 만든 뒤 Parent 한다.
local function rebuild(parent, name, kit)
	local old = parent:FindFirstChild(name)
	if old then old:Destroy() end
	local f = Instance.new("Folder")
	f.Name = name
	f:SetAttribute("BuildKit", kit)
	return f
end

-- 간판: 월드 SurfaceGui + TextLabel(UI 스펙 §3.4: GothamSSm Bold + 한글 폴백 + Ink 외곽선, TextScaled 금지, AutoLocalize false).
-- rows: { { name, text, key(StringKey), y0, y1(0~1 비율), size(픽셀), color?, stroke? } ... }
local FONT_BOLD = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local function signGui(part, face, guiName, pixelsPerStud, rows)
	local g = Instance.new("SurfaceGui")
	g.Name = guiName
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pixelsPerStud
	g.LightInfluence = 0
	g.AlwaysOnTop = false
	for _, r in ipairs(rows) do
		local t = Instance.new("TextLabel")
		t.Name = r.name
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromScale(r.x0 or 0, r.y0)
		t.Size = UDim2.fromScale((r.x1 or 1) - (r.x0 or 0), r.y1 - r.y0)
		t.FontFace = FONT_BOLD
		t.TextSize = r.size
		t.TextColor3 = r.color or PAL.White
		t.Text = r.text
		t.TextWrapped = true
		t.TextXAlignment = r.align or Enum.TextXAlignment.Center
		t.TextYAlignment = Enum.TextYAlignment.Center
		t.AutoLocalize = false
		t:SetAttribute("StringKey", r.key)
		local s = Instance.new("UIStroke")
		s.Color = PAL.Ink
		s.Thickness = r.stroke or 3
		s.Parent = t
		t.Parent = g
	end
	g.Parent = part
	return g
end

-- ===== 공용 점검 함수 (T08·T09·Z5b 가 재사용한다) =====
local CRC_T
local function crc32(s)
	if not CRC_T then
		CRC_T = {}
		for i = 0, 255 do
			local c = i
			for _ = 1, 8 do
				c = bit32.bxor(bit32.rshift(c, 1), if bit32.band(c, 1) == 1 then 0xEDB88320 else 0)
			end
			CRC_T[i] = c
		end
	end
	local r = 0xFFFFFFFF
	for i = 1, #s do
		r = bit32.bxor(CRC_T[bit32.bxor(bit32.band(r, 0xFF), string.byte(s, i))], bit32.rshift(r, 8))
	end
	return bit32.bxor(r, 0xFFFFFFFF)
end

local function nz(v)
	local r = math.floor(v * 1000 + 0.5) / 1000
	if r == 0 then r = 0 end
	return string.format("%.3f", r)
end

local function relPath(root, d)
	local parts = {}
	local cur = d
	for _ = 1, 256 do -- 부모를 따라 올라가는 반복은 깊이 상한을 둔다(새 규칙 9). 계층 깊이는 256 을 넘지 않는다
		if not cur or cur == root then break end
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(parts, "/")
end

local function describe(root, d)
	local rec = { relPath(root, d), d.ClassName }
	if d:IsA("BasePart") then
		local nums = {}
		for i, v in ipairs({ d.CFrame:GetComponents() }) do nums[i] = nz(v) end
		rec[#rec + 1] = "S" .. nz(d.Size.X) .. "," .. nz(d.Size.Y) .. "," .. nz(d.Size.Z)
		rec[#rec + 1] = "C" .. table.concat(nums, ",")
		rec[#rec + 1] = string.format("K%d,%d,%d", math.floor(d.Color.R * 255 + 0.5), math.floor(d.Color.G * 255 + 0.5), math.floor(d.Color.B * 255 + 0.5))
		rec[#rec + 1] = d.Material.Name .. "/T" .. nz(d.Transparency)
		rec[#rec + 1] = string.format("A%d%d%d%d%d", d.Anchored and 1 or 0, d.CanCollide and 1 or 0, d.CanQuery and 1 or 0, d.CanTouch and 1 or 0, d.CastShadow and 1 or 0)
		if d:IsA("Part") then rec[#rec + 1] = d.Shape.Name end
	elseif d:IsA("Model") then
		local pv = d:GetPivot()
		rec[#rec + 1] = "PP=" .. (d.PrimaryPart and d.PrimaryPart.Name or "-") .. "/SM=" .. d.ModelStreamingMode.Name
		rec[#rec + 1] = "PV" .. nz(pv.X) .. "," .. nz(pv.Y) .. "," .. nz(pv.Z)
	elseif d:IsA("TextLabel") then
		rec[#rec + 1] = "TX=" .. d.Text .. "/" .. tostring(d.TextSize)
	elseif d:IsA("SurfaceGui") then
		rec[#rec + 1] = "FACE=" .. d.Face.Name .. "/" .. tostring(d.PixelsPerStud)
	elseif d:IsA("Decal") then
		rec[#rec + 1] = "TEX=" .. d.Texture .. "/" .. d.Face.Name
	elseif d:IsA("Highlight") then
		rec[#rec + 1] = "HL=" .. tostring(d.Enabled) .. "/" .. tostring(d.FillTransparency)
	end
	local keys = {}
	for k in pairs(d:GetAttributes()) do keys[#keys + 1] = k end
	table.sort(keys)
	for _, k in ipairs(keys) do
		local v = d:GetAttribute(k)
		rec[#rec + 1] = "@" .. k .. "=" .. (type(v) == "number" and nz(v) or tostring(v))
	end
	local tags = CollectionService:GetTags(d)
	table.sort(tags)
	if #tags > 0 then rec[#rec + 1] = "#" .. table.concat(tags, ",") end
	return table.concat(rec, "|")
end

-- snapshot(root): 이름·클래스·CFrame·Size·속성·태그를 정렬해 합친 crc32 (재실행 같은 결과, 남의 폴더 변경 0 확인용). 반환: 해시(16진수 8자리), 인스턴스 수
--   root 가 nil 이면(점검할 폴더가 아직 없음) nil, 0 = SKIP
local function snapshot(root)
	if not root then return nil, 0 end
	local lines = { describe(root, root) }
	for _, d in ipairs(root:GetDescendants()) do
		lines[#lines + 1] = describe(root, d)
	end
	table.sort(lines)
	return string.format("%08x", crc32(table.concat(lines, "\n"))), #lines
end

-- assertNoExternalAssets(root, opts): 허용 목록 밖 클래스와 외부 에셋(rbxassetid://) 0.
--   반환: 위반 문자열 목록(비면 통과), 검사한 인스턴스 수, 상태("SKIP" 또는 nil).
--   root 가 nil 이면(점검할 폴더가 아직 없음) 검사하지 않고 {}, 0, "SKIP" 을 돌려준다. 호출한 쪽이 SKIP 으로 적는다.
--   기본 허용: Part, WedgePart, CornerWedgePart, Model, Folder, SurfaceGui, TextLabel, UIStroke,
--   NPC 의 Highlight(부모 Model 에 Head 가 있을 때), NPC Head 의 Decal(rbxasset://textures/face.png 만). 둘 다 합쳐 2개까지.
--   opts.allow = 더 허용할 클래스 이름 목록(예: T08 Tool 의 "Tool", "WeldConstraint", Z5b 의 "Attachment"), opts.deny = 금지할 클래스 목록(예: 광석 템플릿의 "Highlight").
--   외부 에셋 검사는 허용한 클래스를 포함해 모든 대상(root 자신과 자손)에서 TextureId·TextureID·Texture·Image·MeshId·SoundId 를 pcall 로 읽어
--   'rbxassetid' 가 들어 있으면 위반으로 센다(내장 rbxasset:// 는 괜찮다). 속성(Attribute) 문자열과 TextLabel 폰트 Family 도 같이 본다.
local EXT_BASE = { Part = true, WedgePart = true, CornerWedgePart = true, Model = true, Folder = true, SurfaceGui = true, TextLabel = true, UIStroke = true }
local EXT_ASSET_PROPS = { "TextureId", "TextureID", "Texture", "Image", "MeshId", "SoundId" }
local function assertNoExternalAssets(root, opts)
	if not root then return {}, 0, "SKIP" end
	opts = opts or {}
	local allow, deny = {}, {}
	for k in pairs(EXT_BASE) do allow[k] = true end
	for _, c in ipairs(opts.allow or {}) do allow[c] = true end
	for _, c in ipairs(opts.deny or {}) do deny[c] = true end
	local bad, nHL, nDecal = {}, 0, 0
	local list = root:GetDescendants()
	table.insert(list, 1, root)
	for _, d in ipairs(list) do
		local cn = d.ClassName
		local path = d:GetFullName()
		if d ~= root then
			if deny[cn] then
				bad[#bad + 1] = path .. " : 금지 클래스 " .. cn
			elseif cn == "Highlight" and not allow.Highlight then
				nHL += 1
				local par = d.Parent
				if not (par and par:IsA("Model") and par:FindFirstChild("Head")) then
					bad[#bad + 1] = path .. " : NPC 가 아닌 곳의 Highlight"
				end
			elseif cn == "Decal" and not allow.Decal then
				nDecal += 1
				if not (d.Parent and d.Parent.Name == "Head" and d.Texture == "rbxasset://textures/face.png") then
					bad[#bad + 1] = path .. " : NPC Head 의 rbxasset://textures/face.png 만 허용 (" .. d.Texture .. ")"
				end
			elseif not allow[cn] then
				bad[#bad + 1] = path .. " : 허용 목록에 없는 클래스 " .. cn
			end
		end
		if cn == "TextLabel" then
			local ok, fam = pcall(function() return d.FontFace.Family end)
			if ok and type(fam) == "string" and fam:find("rbxassetid") then
				bad[#bad + 1] = path .. " : 외부 폰트 " .. fam
			end
		end
		for _, prop in ipairs(EXT_ASSET_PROPS) do
			local ok, v = pcall(function()
				local x = d[prop]
				if typeof(x) == "Content" then return x.Uri end
				return x
			end)
			if ok and type(v) == "string" and v:find("rbxassetid", 1, true) then
				bad[#bad + 1] = path .. " : " .. prop .. " 에 외부 에셋 id"
			end
		end
		for k, v in pairs(d:GetAttributes()) do
			if type(v) == "string" and v:find("rbxassetid") then
				bad[#bad + 1] = path .. " : 속성 " .. k .. " 에 외부 에셋 id"
			end
		end
	end
	if nHL > 2 then bad[#bad + 1] = root:GetFullName() .. " : Highlight " .. nHL .. "개 (NPC 2명까지)" end
	if nDecal > 2 then bad[#bad + 1] = root:GetFullName() .. " : Decal " .. nDecal .. "개 (NPC 얼굴 2개까지)" end
	return bad, #list, nil
end

-- assertContract(root, opts): 계획 3장 규칙 3·5. Anchored, CanTouch false, 충돌 파트는 CanQuery true(또는 BarrierOnly 하나만, CanQuery false),
--   충돌 파트는 Ground/Cliff/Structure 중 하나. 태그 요구만 면제: 키오스크(Kiosk 폴더 아래)·NPC(Merchant 태그 Model, 이름이 Keeper 인 Model)·광석 Body·SpawnLocation·Baseplate.
--   Head 부품이 있다는 이유로는 면제하지 않는다. 다른 면제는 opts.exempt(part) 가 true 일 때만(예: T09·Z5b 가 정한 소품).
--   장식(충돌 없음)은 CanQuery false + 충돌 태그 없음. opts.decorQueryOk(part) 가 true 이면 장식의 CanQuery true 를 허용한다(광석 템플릿 등).
--   반환: 위반 목록, 검사한 BasePart 수, 상태. root 가 nil 이면(점검할 폴더가 아직 없음) 검사하지 않고 {}, 0, "SKIP" 을 돌려준다(정상이면 상태는 nil).
local COLL_TAGS = { Ground = true, Cliff = true, Structure = true }
local function tagExempt(d, opts)
	if d:IsA("SpawnLocation") or d.Name == "Baseplate" then return true end
	if opts and opts.exempt and opts.exempt(d) then return true end
	local cur = d.Parent
	for _ = 1, 256 do -- 부모를 따라 올라가는 반복은 깊이 상한을 둔다(새 규칙 9)
		if not cur or cur == workspace then break end
		if cur.Name == "Kiosk" and cur:IsA("Folder") then return true end
		if cur:IsA("Model") and (CollectionService:HasTag(cur, "Merchant") or cur.Name == "Keeper") then return true end
		if cur:IsA("Model") and string.sub(cur.Name, 1, 4) == "Ore_" and d.Name == "Body" then return true end
		cur = cur.Parent
	end
	return false
end
local function assertContract(root, opts)
	if not root then return {}, 0, "SKIP" end
	opts = opts or {}
	local bad, n = {}, 0
	local list = root:GetDescendants()
	if root:IsA("BasePart") then table.insert(list, 1, root) end
	for _, d in ipairs(list) do
		if d:IsA("BasePart") then
			n += 1
			local path = d:GetFullName()
			if not d.Anchored then bad[#bad + 1] = path .. " : Anchored=false" end
			if d.CanTouch and not d:IsA("SpawnLocation") and d.Name ~= "Baseplate" then bad[#bad + 1] = path .. " : CanTouch=true" end
			local tags = CollectionService:GetTags(d)
			local coll, barrier = 0, false
			for _, t in ipairs(tags) do
				if COLL_TAGS[t] then coll += 1 elseif t == "BarrierOnly" then barrier = true end
			end
			if d.CanCollide then
				if barrier then
					if d.CanQuery then bad[#bad + 1] = path .. " : BarrierOnly 인데 CanQuery=true" end
					if #tags ~= 1 then bad[#bad + 1] = path .. " : BarrierOnly 는 그 태그 하나만" end
				else
					if not d.CanQuery then bad[#bad + 1] = path .. " : CanCollide=true 인데 CanQuery=false (BarrierOnly 아님)" end
					if coll > 1 then bad[#bad + 1] = path .. " : 충돌 태그가 둘 이상" end
					if coll == 0 and not tagExempt(d, opts) then bad[#bad + 1] = path .. " : 충돌 파트에 Ground/Cliff/Structure 태그 없음" end
				end
			else
				if d.CanQuery and not (opts.decorQueryOk and opts.decorQueryOk(d)) then
					bad[#bad + 1] = path .. " : 장식(충돌 없음)인데 CanQuery=true"
				end
				if coll > 0 or barrier then bad[#bad + 1] = path .. " : 충돌 없는 파트에 충돌 태그 (" .. table.concat(tags, ",") .. ")" end
			end
		end
	end
	return bad, n
end

-- mapRoots: 태그 MapRoot 가 붙은 Workspace 폴더 + SpawnLocation + Baseplate (Core.MapRoots 와 같은 규칙)
local function mapRoots()
	local r = {}
	for _, inst in ipairs(CollectionService:GetTagged("MapRoot")) do
		if inst:IsDescendantOf(workspace) then r[#r + 1] = inst end
	end
	local sp = workspace:FindFirstChild("SpawnLocation")
	if sp then r[#r + 1] = sp end
	local bp = workspace:FindFirstChild("Baseplate")
	if bp then r[#r + 1] = bp end
	return r
end

local function zoneAreaPart()
	local zd = ServerStorage:FindFirstChild("ZoneData")
	local z1 = zd and zd:FindFirstChild("Zone1")
	return z1 and z1:FindFirstChild("PlayArea")
end

-- rayGrid(deadline): 4.4 BootCheck 와 같은 규칙. PlayArea x·z 2스터드 격자의 각 점에서 상자 윗면부터 아래로 상자 높이만큼
--   mapRoots 만 대상으로 Raycast. 맞은 것이 없는 지점이 구멍이다. 반환: 구멍 수, 검사한 점 수, 첫 구멍 몇 개, 첫 충돌 파트 태그별 개수
--   (ZoneData 의 PlayArea 가 없으면 nil = SKIP). mapRoots 에 Baseplate 가 들어 있어 지면이 비어도 Baseplate 가 맞는다: 지면 구멍은 99_validate 의
--   '지면 광선 격자(Baseplate 제외)'가 잡는다.
--   실제 시간 상한(계획 8장 (9), W1-89): deadline 은 선택 인자이고 os.clock() 기준 마감 시각(절대 값)이다. 한 번의 execute_luau 에서
--   격자 반복을 여러 개 돌리면 시작 때 마감 하나(예: os.clock() + 20)를 정해 모두에 같이 넘긴다. 안 넘기면 이 함수를 부른 시각 + 10초가
--   자체 마감이다. 행마다 검사해서 마감을 넘기면 error("watchdog: rayGrid") 로 끝낸다.
local function rayGrid(deadline)
	local limit = deadline or (os.clock() + 10)
	local area = zoneAreaPart()
	if not area then return nil end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = mapRoots()
	local c, s = area.Position, area.Size
	local top, h = c.Y + s.Y / 2, s.Y
	local holes, total, firstHoles, byTag = 0, 0, {}, {}
	local x0, z0 = c.X - s.X / 2, c.Z - s.Z / 2
	local nx, nz = math.floor(s.X / 2), math.floor(s.Z / 2)
	for iz = 0, nz do
		if os.clock() > limit then error("watchdog: rayGrid") end
		for ix = 0, nx do
			local x, z = x0 + ix * 2, z0 + iz * 2
			local hit = workspace:Raycast(Vector3.new(x, top, z), Vector3.new(0, -h, 0), params)
			total += 1
			if not hit then
				holes += 1
				if #firstHoles < 5 then firstHoles[#firstHoles + 1] = string.format("(%.0f,%.0f)", x, z) end
			else
				local key = "none"
				for _, t in ipairs(CollectionService:GetTags(hit.Instance)) do
					if COLL_TAGS[t] then key = t break end
				end
				byTag[key] = (byTag[key] or 0) + 1
			end
		end
		if iz % 20 == 19 then task.wait() end
	end
	return holes, total, firstHoles, byTag
end

-- assertNothingSecretInWorkspace(): SB-SV-09. Workspace 에 볼륨·마커·소켓 태그, 숨김 속성, 금지 이름이 있으면 목록으로 돌려준다.
local SECRET_TAGS = { PlayArea = true, BandZone = true, PlaceZone = true, GuideMarker = true, Socket = true }
local SECRET_ATTRS = { "Phase2Action", "Replaces", "Phase", "Place" }
local SECRET_NAMES = { SellZone = true, ShopZone = true, ZoneBounds = true, Triggers = true, Markers = true, Sockets = true, OreNodes = true }
local function assertNothingSecretInWorkspace()
	local bad = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d ~= workspace.Terrain and d ~= workspace.CurrentCamera then
			for _, t in ipairs(CollectionService:GetTags(d)) do
				if SECRET_TAGS[t] then bad[#bad + 1] = d:GetFullName() .. " : 태그 " .. t end
			end
			for _, a in ipairs(SECRET_ATTRS) do
				if d:GetAttribute(a) ~= nil then bad[#bad + 1] = d:GetFullName() .. " : 속성 " .. a end
			end
			if SECRET_NAMES[d.Name] then bad[#bad + 1] = d:GetFullName() .. " : 금지 이름 " .. d.Name end
		end
	end
	return bad
end
