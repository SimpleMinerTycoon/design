--!nocheck
-- 블록 조립 곡괭이 레퍼런스 4종을 ServerStorage.ArtReference.PickaxeSamples에 만든다.
--   1 기본(철) · 4 최종 단계(크리스탈) · 5 불꽃 · 6 어둠의 낫 (2026-11-08 CEO 승인 샘플)
-- 진열용이라 실제로 손에 드는 크기의 약 2배다. 받침대와 이름표 포함. 다시 실행하면 지우고 새로 만든다.
-- 실행: Studio execute_luau(Edit) 또는 명령 모음에 붙여 넣기.

local ServerStorage = game:GetService("ServerStorage")
local ref = ServerStorage:FindFirstChild("ArtReference") or Instance.new("Folder")
ref.Name = "ArtReference"
ref.Parent = ServerStorage
local old = ref:FindFirstChild("PickaxeSamples")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "PickaxeSamples"

local Z0 = -14
local rad = math.rad
local CYL = Enum.PartType.Cylinder
local UPRIGHT = CFrame.Angles(0, 0, rad(90)) -- 원기둥 축 X -> Y
local DIAMOND = CFrame.Angles(rad(45), 0, rad(45))
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local function newPart(parent, name, size, cf, color, material, shape)
	local p = Instance.new("Part")
	if shape then p.Shape = shape end
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function shiny(p, r) p.Reflectance = r or 0.2 return p end

local function addLabel(adornee, text, offsetY)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.new(6, 0, 1.3, 0)
	gui.StudsOffset = Vector3.new(0, offsetY, 0)
	gui.LightInfluence = 0
	gui.Adornee = adornee
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = rgb(25, 28, 34)
	label.BackgroundTransparency = 0.2
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Text = text
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.06, 0)
	pad.PaddingRight = UDim.new(0.06, 0)
	pad.PaddingTop = UDim.new(0.12, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.Parent = label
	label.Parent = gui
	gui.Parent = adornee
end

-- 받침대(5x1x5) + 윗판, 윗면 높이 1.2
local function sampleModel(name, x, text, labelY)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = folder
	local ped = newPart(m, "Pedestal", Vector3.new(5, 1, 5), CFrame.new(x, 0.5, Z0), rgb(70, 74, 82), Enum.Material.Slate)
	ped.CanCollide = true
	newPart(m, "PedestalTop", Vector3.new(4.4, 0.2, 4.4), CFrame.new(x, 1.1, Z0), rgb(105, 110, 120), Enum.Material.Slate)
	addLabel(ped, text, labelY)
	local pick = Instance.new("Model")
	pick.Parent = m
	return m, pick
end

-- 휘어진 날: 마디를 이어 붙이며 끝으로 갈수록 가늘어지고 아래로 휜다
local function arms(head, startX, startY, segments, makeSeg)
	for _, s in ipairs({ -1, 1 }) do
		local cursor = head + Vector3.new(s * startX, startY, 0)
		for i, seg in ipairs(segments) do
			local a = rad(seg.angle)
			local dir = Vector3.new(s * math.cos(a), -math.sin(a), 0)
			local cf = CFrame.new(cursor + dir * (seg.len / 2)) * CFrame.Angles(0, 0, -s * a)
			makeSeg(s < 0 and "L" or "R", i, cf, seg)
			cursor += dir * seg.len
		end
	end
end

local function particle(parent, props)
	local pe = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do pe[k] = v end
	pe.Parent = parent
	return pe
end
local NS = NumberSequence.new
local NK = NumberSequenceKeypoint.new
local NR = NumberRange.new

------------------------------------------------------------------------
-- 1 기본 (철 곡괭이)
do
	local _, pick = sampleModel("Sample1_BlockPickaxe", -10, "1  기본 (블록 조립)", 7.9)
	pick.Name = "BlockPickaxe"
	local x, z, yb, L = -10, Z0, 1.8, 5
	local yt = yb + L
	local WOOD, GRIP, GRIP_DARK = rgb(150, 98, 55), rgb(70, 45, 30), rgb(45, 30, 20)
	local IRON_DARK, IRON, IRON_TIP = rgb(110, 115, 125), rgb(175, 180, 188), rgb(215, 220, 228)
	local handle = newPart(pick, "Handle", Vector3.new(L, 0.45, 0.45), CFrame.new(x, yb + L / 2, z) * UPRIGHT, WOOD, Enum.Material.Wood, CYL)
	newPart(pick, "Pommel", Vector3.new(0.62, 0.3, 0.62), CFrame.new(x, yb + 0.15, z), GRIP_DARK)
	newPart(pick, "Grip", Vector3.new(1.3, 0.55, 0.55), CFrame.new(x, yb + 0.95, z) * UPRIGHT, GRIP, Enum.Material.Fabric, CYL)
	newPart(pick, "GripRingLow", Vector3.new(0.12, 0.6, 0.6), CFrame.new(x, yb + 0.33, z) * UPRIGHT, GRIP_DARK, nil, CYL)
	newPart(pick, "GripRingHigh", Vector3.new(0.12, 0.6, 0.6), CFrame.new(x, yb + 1.57, z) * UPRIGHT, GRIP_DARK, nil, CYL)
	local head = Vector3.new(x, yt - 0.45, z)
	newPart(pick, "Socket", Vector3.new(0.9, 0.9, 0.75), CFrame.new(head), IRON_DARK, Enum.Material.Metal)
	arms(head, 0.42, 0.05, {
		{ len = 0.75, thick = 0.62, depth = 0.6, angle = 6, color = IRON },
		{ len = 0.65, thick = 0.5, depth = 0.5, angle = 18, color = IRON },
		{ len = 0.55, thick = 0.36, depth = 0.4, angle = 32, color = IRON },
		{ len = 0.4, thick = 0.2, depth = 0.26, angle = 48, color = IRON_TIP },
	}, function(side, i, cf, seg)
		newPart(pick, "Arm" .. side .. i, Vector3.new(seg.len + 0.08, seg.thick, seg.depth), cf, seg.color, Enum.Material.Metal)
	end)
	pick.PrimaryPart = handle
end

------------------------------------------------------------------------
-- 4 최종 단계 (크리스탈 날, 금 장식, 보석, 반짝이)
do
	local _, pick = sampleModel("Sample4_FinalPickaxe", -20, "4  최종 단계 (블록 조립)", 8.8)
	pick.Name = "FinalPickaxe"
	local x, z, yb, L = -20, Z0, 1.8, 5.4
	local yt = yb + L
	local DARK, GRIP, GOLD = rgb(38, 30, 55), rgb(95, 45, 150), rgb(255, 190, 60)
	local CRYSTAL, CORE, GEM, TIP = rgb(90, 215, 255), rgb(150, 245, 255), rgb(205, 90, 255), rgb(225, 252, 255)
	local handle = newPart(pick, "Handle", Vector3.new(L, 0.5, 0.5), CFrame.new(x, yb + L / 2, z) * UPRIGHT, DARK, nil, CYL)
	handle.Reflectance = 0.12
	newPart(pick, "Grip", Vector3.new(1.6, 0.6, 0.6), CFrame.new(x, yb + 1.15, z) * UPRIGHT, GRIP, Enum.Material.Fabric, CYL)
	for name, y in pairs({ BandGripLow = yb + 0.35, BandGripHigh = yb + 1.95, BandNeck = yt - 1.25 }) do
		shiny(newPart(pick, name, Vector3.new(0.14, 0.68, 0.68), CFrame.new(x, y, z) * UPRIGHT, GOLD, Enum.Material.Metal, CYL))
	end
	for i = 1, 3 do
		newPart(pick, "RuneRing" .. i, Vector3.new(0.07, 0.54, 0.54), CFrame.new(x, yb + 2.55 + (i - 1) * 0.55, z) * UPRIGHT, CORE, Enum.Material.Neon, CYL)
	end
	shiny(newPart(pick, "PommelCap", Vector3.new(0.3, 0.72, 0.72), CFrame.new(x, yb + 0.15, z) * UPRIGHT, GOLD, Enum.Material.Metal, CYL))
	newPart(pick, "PommelGem", Vector3.new(0.42, 0.42, 0.42), CFrame.new(x, yb - 0.12, z) * DIAMOND, GEM, Enum.Material.Neon)
	local head = Vector3.new(x, yt - 0.55, z)
	shiny(newPart(pick, "Socket", Vector3.new(1.1, 1.1, 0.85), CFrame.new(head), GOLD, Enum.Material.Metal))
	for _, s in ipairs({ -1, 1 }) do
		shiny(newPart(pick, s < 0 and "CollarL" or "CollarR", Vector3.new(0.16, 0.95, 0.95), CFrame.new(head + Vector3.new(s * 0.6, 0, 0)), GOLD, Enum.Material.Metal))
	end
	local gem = newPart(pick, "CoreGem", Vector3.new(0.62, 0.62, 1.05), CFrame.new(head) * CFrame.Angles(0, 0, rad(45)), GEM, Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Color = rgb(180, 120, 255)
	light.Brightness = 2.5
	light.Range = 12
	light.Parent = gem
	shiny(newPart(pick, "Crest", Vector3.new(0.7, 0.22, 0.7), CFrame.new(head + Vector3.new(0, 0.66, 0)), GOLD, Enum.Material.Metal))
	newPart(pick, "CrestGem", Vector3.new(0.34, 0.34, 0.34), CFrame.new(head + Vector3.new(0, 0.97, 0)) * DIAMOND, CORE, Enum.Material.Neon)
	arms(head, 0.66, 0.06, {
		{ len = 0.72, thick = 0.8, depth = 0.7, angle = 4 },
		{ len = 0.68, thick = 0.66, depth = 0.6, angle = 14 },
		{ len = 0.58, thick = 0.5, depth = 0.5, angle = 26 },
		{ len = 0.5, thick = 0.36, depth = 0.38, angle = 40 },
		{ len = 0.4, thick = 0.2, depth = 0.24, angle = 56, tip = true },
	}, function(side, i, cf, seg)
		if seg.tip then
			newPart(pick, "Blade" .. side .. i, Vector3.new(seg.len + 0.1, seg.thick, seg.depth), cf, TIP, Enum.Material.Neon)
			return
		end
		local shell = newPart(pick, "Blade" .. side .. i, Vector3.new(seg.len + 0.1, seg.thick, seg.depth), cf, CRYSTAL, Enum.Material.Glass)
		shell.Transparency = 0.3
		newPart(pick, "BladeCore" .. side .. i, Vector3.new(seg.len + 0.12, seg.thick * 0.38, seg.depth * 0.45), cf, CORE, Enum.Material.Neon)
		if i <= 3 then
			shiny(newPart(pick, "BladeSpine" .. side .. i, Vector3.new(seg.len + 0.1, 0.1, seg.depth * 0.7), cf * CFrame.new(0, seg.thick / 2 + 0.03, 0), GOLD, Enum.Material.Metal))
		end
	end)
	local zone = newPart(pick, "SparkleZone", Vector3.new(6.2, 1.6, 1), CFrame.new(head + Vector3.new(0, -0.2, 0)), Color3.new(1, 1, 1))
	zone.Transparency = 1
	zone.CastShadow = false
	particle(zone, {
		Name = "Sparkles", Rate = 14, Lifetime = NR(0.6, 1.2), Speed = NR(0.3, 1), SpreadAngle = Vector2.new(180, 180),
		Size = NS({ NK(0, 0.35), NK(1, 0) }), Transparency = NS({ NK(0, 0.1), NK(1, 1) }), LightEmission = 1,
		Color = ColorSequence.new(rgb(140, 240, 255), rgb(220, 130, 255)), Rotation = NR(0, 360), RotSpeed = NR(-90, 90),
	})
	pick.PrimaryPart = handle
end

------------------------------------------------------------------------
-- 5 불꽃 곡괭이 (용암 바위 날, 녹은 가장자리, 불꽃·불똥)
do
	local _, pick = sampleModel("Sample5_FirePickaxe", -30, "5  불꽃 곡괭이 (블록 조립)", 8.9)
	pick.Name = "FirePickaxe"
	local x, z, yb, L = -30, Z0, 1.8, 5.4
	local yt = yb + L
	local CHAR, ROCK, EMBER, HOT = rgb(30, 22, 20), rgb(70, 50, 42), rgb(255, 110, 20), rgb(255, 215, 90)
	local GRIP, IRON = rgb(120, 25, 18), rgb(45, 40, 40)
	local handle = newPart(pick, "Handle", Vector3.new(L, 0.5, 0.5), CFrame.new(x, yb + L / 2, z) * UPRIGHT, CHAR, Enum.Material.Wood, CYL)
	for i, c in ipairs({ { 2.4, 14 }, { 3.05, -18 }, { 3.7, 10 } }) do
		newPart(pick, "Crack" .. i, Vector3.new(0.07, 0.54, 0.54), CFrame.new(x, yb + c[1], z) * CFrame.Angles(rad(c[2]), 0, 0) * UPRIGHT, EMBER, Enum.Material.Neon, CYL)
	end
	newPart(pick, "Grip", Vector3.new(1.6, 0.6, 0.6), CFrame.new(x, yb + 1.15, z) * UPRIGHT, GRIP, Enum.Material.Fabric, CYL)
	for name, y in pairs({ BandGripLow = yb + 0.35, BandGripHigh = yb + 1.95, BandNeck = yt - 1.25 }) do
		newPart(pick, name, Vector3.new(0.14, 0.68, 0.68), CFrame.new(x, y, z) * UPRIGHT, IRON, Enum.Material.Metal, CYL)
	end
	newPart(pick, "PommelCap", Vector3.new(0.3, 0.72, 0.72), CFrame.new(x, yb + 0.15, z) * UPRIGHT, IRON, Enum.Material.Metal, CYL)
	newPart(pick, "PommelEmber", Vector3.new(0.42, 0.42, 0.42), CFrame.new(x, yb - 0.12, z) * DIAMOND, EMBER, Enum.Material.Neon)
	local head = Vector3.new(x, yt - 0.55, z)
	local socket = newPart(pick, "Socket", Vector3.new(1.1, 1.1, 0.85), CFrame.new(head), IRON, Enum.Material.Metal)
	newPart(pick, "FurnaceSlit", Vector3.new(0.72, 0.14, 0.9), CFrame.new(head + Vector3.new(0, -0.1, 0)), HOT, Enum.Material.Neon)
	for _, s in ipairs({ -1, 1 }) do
		newPart(pick, s < 0 and "CollarL" or "CollarR", Vector3.new(0.16, 0.95, 0.95), CFrame.new(head + Vector3.new(s * 0.6, 0, 0)), IRON, Enum.Material.Metal)
		newPart(pick, s < 0 and "FlameL" or "FlameR", Vector3.new(0.22, 0.55, 0.22), CFrame.new(head + Vector3.new(s * 0.24, 0.8, 0)) * CFrame.Angles(0, 0, rad(-s * 25)), EMBER, Enum.Material.Neon)
	end
	newPart(pick, "FlameC", Vector3.new(0.26, 0.85, 0.26), CFrame.new(head + Vector3.new(0, 0.95, 0)), HOT, Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 140, 50)
	light.Brightness = 3
	light.Range = 14
	light.Parent = socket
	local function addFire(part, size, heat)
		local f = Instance.new("Fire")
		f.Size = size
		f.Heat = heat
		f.Color = rgb(255, 110, 20)
		f.SecondaryColor = rgb(255, 220, 90)
		f.Parent = part
	end
	addFire(socket, 3.5, 8)
	arms(head, 0.66, 0.06, {
		{ len = 0.72, thick = 0.8, depth = 0.7, angle = 4 },
		{ len = 0.68, thick = 0.66, depth = 0.6, angle = 14 },
		{ len = 0.58, thick = 0.5, depth = 0.5, angle = 26 },
		{ len = 0.5, thick = 0.36, depth = 0.38, angle = 40, glow = EMBER },
		{ len = 0.4, thick = 0.2, depth = 0.24, angle = 56, glow = HOT },
	}, function(side, i, cf, seg)
		if seg.glow then
			local p = newPart(pick, "Blade" .. side .. i, Vector3.new(seg.len + 0.1, seg.thick, seg.depth), cf, seg.glow, Enum.Material.Neon)
			if i == 5 then addFire(p, 2, 6) end
			return
		end
		newPart(pick, "Blade" .. side .. i, Vector3.new(seg.len + 0.1, seg.thick, seg.depth), cf, ROCK, Enum.Material.CrackedLava)
		newPart(pick, "MoltenEdge" .. side .. i, Vector3.new(seg.len + 0.1, 0.12, seg.depth * 0.75), cf * CFrame.new(0, -seg.thick / 2 - 0.02, 0), EMBER, Enum.Material.Neon)
	end)
	local zone = newPart(pick, "FlameZone", Vector3.new(6, 1.2, 0.8), CFrame.new(head + Vector3.new(0, -0.2, 0)), Color3.new(1, 1, 1))
	zone.Transparency = 1
	zone.CastShadow = false
	particle(zone, {
		Name = "Flames", Texture = "rbxasset://textures/particles/fire_main.dds",
		Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 230, 120)), ColorSequenceKeypoint.new(0.35, rgb(255, 120, 20)), ColorSequenceKeypoint.new(1, rgb(150, 20, 5)) }),
		LightEmission = 0.35, LightInfluence = 0,
		Size = NS({ NK(0, 0.9), NK(0.4, 1.2), NK(1, 0.2) }), Transparency = NS({ NK(0, 0.15), NK(0.6, 0.35), NK(1, 1) }),
		Lifetime = NR(0.5, 0.9), Speed = NR(1.5, 3), Acceleration = Vector3.new(0, 4, 0), SpreadAngle = Vector2.new(15, 15),
		Rate = 40, Rotation = NR(0, 360), RotSpeed = NR(-60, 60),
	})
	particle(zone, {
		Name = "Embers", Texture = "rbxasset://textures/particles/fire_sparks_main.dds",
		Color = ColorSequence.new(rgb(255, 220, 120), rgb(255, 90, 20)), LightEmission = 1, LightInfluence = 0,
		Size = NS({ NK(0, 0.18), NK(1, 0) }), Lifetime = NR(1, 1.8), Speed = NR(1, 2.5), SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, 1.5, 0), Drag = 0.5, Rate = 12,
	})
	pick.PrimaryPart = handle
end

------------------------------------------------------------------------
-- 6 어둠의 낫 곡괭이 (낫 모양 날, 보라 날 빛, 빨간 눈과 뿔, 검보라 연기 오오라)
do
	local m, pick = sampleModel("Sample6_DarkScythePickaxe", -40, "6  어둠의 낫 곡괭이 (블록 조립)", 9.4)
	pick.Name = "DarkScythePickaxe"
	local x, z, yb, L = -40, Z0, 1.8, 5.8
	local yt = yb + L
	local VOID, SHADOW, PURPLE, CRIMSON, WRAP = rgb(18, 16, 24), rgb(48, 38, 64), rgb(150, 60, 255), rgb(230, 30, 70), rgb(45, 20, 60)
	local DEPTH = 0.32
	local handle = newPart(pick, "Handle", Vector3.new(L, 0.48, 0.48), CFrame.new(x, yb + L / 2, z) * UPRIGHT, VOID, Enum.Material.Metal, CYL)
	handle.Reflectance = 0.1
	for i, v in ipairs({ { 2.3, 16 }, { 2.9, -14 }, { 3.5, 18 }, { 4.1, -12 } }) do
		newPart(pick, "Vein" .. i, Vector3.new(0.06, 0.52, 0.52), CFrame.new(x, yb + v[1], z) * CFrame.Angles(rad(v[2]), 0, 0) * UPRIGHT, PURPLE, Enum.Material.Neon, CYL)
	end
	newPart(pick, "Grip", Vector3.new(1.6, 0.58, 0.58), CFrame.new(x, yb + 1.15, z) * UPRIGHT, WRAP, Enum.Material.Fabric, CYL)
	for name, y in pairs({ BandGripLow = yb + 0.35, BandGripHigh = yb + 1.95, BandNeck = yt - 1.3 }) do
		newPart(pick, name, Vector3.new(0.14, 0.66, 0.66), CFrame.new(x, y, z) * UPRIGHT, SHADOW, Enum.Material.Metal, CYL)
	end
	newPart(pick, "PommelCap", Vector3.new(0.3, 0.7, 0.7), CFrame.new(x, yb + 0.15, z) * UPRIGHT, SHADOW, Enum.Material.Metal, CYL)
	newPart(pick, "PommelGem", Vector3.new(0.42, 0.42, 0.42), CFrame.new(x, yb - 0.12, z) * DIAMOND, CRIMSON, Enum.Material.Neon)
	local head = Vector3.new(x, yt - 0.575, z)
	newPart(pick, "Socket", Vector3.new(1.0, 1.15, 0.8), CFrame.new(head), VOID, Enum.Material.Metal)
	local eye = newPart(pick, "Eye", Vector3.new(0.5, 0.5, 0.95), CFrame.new(head) * CFrame.Angles(0, 0, rad(45)), CRIMSON, Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Color = PURPLE
	light.Brightness = 2
	light.Range = 12
	light.Parent = eye
	for _, s in ipairs({ -1, 1 }) do
		local tilt = CFrame.Angles(0, 0, rad(-s * 28))
		newPart(pick, s < 0 and "HornL" or "HornR", Vector3.new(0.18, 0.62, 0.18), CFrame.new(head + Vector3.new(s * 0.3, 0.825, 0)) * tilt, VOID, Enum.Material.Metal)
		newPart(pick, s < 0 and "HornTipL" or "HornTipR", Vector3.new(0.12, 0.2, 0.12), CFrame.new(head + Vector3.new(s * 0.445, 1.1, 0)) * tilt, CRIMSON, Enum.Material.Neon)
	end
	-- 오른쪽: 길게 휘어 내려오는 낫 날 (안쪽에 보라 날 빛, 등에 가시)
	local cursor = head + Vector3.new(0.48, 0.1, 0)
	for i, seg in ipairs({
		{ len = 0.9, thick = 0.8, angle = -8 },
		{ len = 0.9, thick = 0.72, angle = 5 },
		{ len = 0.85, thick = 0.62, angle = 20 },
		{ len = 0.75, thick = 0.5, angle = 38 },
		{ len = 0.65, thick = 0.38, angle = 58 },
		{ len = 0.55, thick = 0.26, angle = 80 },
		{ len = 0.4, thick = 0.14, angle = 100, tip = true },
	}) do
		local a = rad(seg.angle)
		local dir = Vector3.new(math.cos(a), -math.sin(a), 0)
		local cf = CFrame.new(cursor + dir * (seg.len / 2)) * CFrame.Angles(0, 0, -a)
		if seg.tip then
			newPart(pick, "BladeTip", Vector3.new(seg.len + 0.1, seg.thick, DEPTH * 0.8), cf, CRIMSON, Enum.Material.Neon)
		else
			newPart(pick, "Blade" .. i, Vector3.new(seg.len + 0.12, seg.thick, DEPTH), cf, VOID, Enum.Material.Metal)
			newPart(pick, "Edge" .. i, Vector3.new(seg.len + 0.12, 0.1, DEPTH * 0.6), cf * CFrame.new(0, -seg.thick / 2 - 0.02, 0), PURPLE, Enum.Material.Neon)
			if i >= 2 and i <= 4 then
				newPart(pick, "Spike" .. i, Vector3.new(0.26, 0.26, DEPTH * 0.9), cf * CFrame.new(0, seg.thick / 2, 0) * CFrame.Angles(0, 0, rad(45)), SHADOW, Enum.Material.Metal)
			end
		end
		cursor += dir * seg.len
	end
	-- 왼쪽: 짧은 가시
	cursor = head + Vector3.new(-0.48, 0.05, 0)
	for i, seg in ipairs({
		{ len = 0.5, thick = 0.5, angle = 10 },
		{ len = 0.4, thick = 0.32, angle = 25 },
		{ len = 0.3, thick = 0.14, angle = 40, tip = true },
	}) do
		local a = rad(seg.angle)
		local dir = Vector3.new(-math.cos(a), -math.sin(a), 0)
		local cf = CFrame.new(cursor + dir * (seg.len / 2)) * CFrame.Angles(0, 0, a)
		newPart(pick, "Back" .. i, Vector3.new(seg.len + 0.1, seg.thick, DEPTH * 1.1), cf, seg.tip and CRIMSON or VOID, seg.tip and Enum.Material.Neon or Enum.Material.Metal)
		cursor += dir * seg.len
	end
	-- 오오라: 곡괭이 전체를 감싸는 연기 + 빛 조각 + 보라 테두리
	local minV, maxV = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in ipairs(pick:GetDescendants()) do
		if p:IsA("BasePart") then
			local h = p.Size / 2
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local w = p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
						minV = minV:Min(w)
						maxV = maxV:Max(w)
					end
				end
			end
		end
	end
	local zone = newPart(m, "AuraZone", (maxV - minV) + Vector3.new(0.4, 0.4, 0.6), CFrame.new((minV + maxV) / 2), Color3.new(1, 1, 1))
	zone.Transparency = 1
	zone.CastShadow = false
	particle(zone, {
		Name = "DarkAura", Texture = "rbxasset://textures/particles/smoke_main.dds",
		Color = ColorSequence.new(rgb(60, 15, 95), rgb(8, 3, 12)), LightEmission = 0, LightInfluence = 0,
		Size = NS({ NK(0, 1), NK(1, 2.6) }), Transparency = NS({ NK(0, 1), NK(0.25, 0.35), NK(1, 1) }),
		Lifetime = NR(1.2, 2.2), Speed = NR(0.2, 0.6), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, 0.6, 0),
		Rate = 34, Rotation = NR(0, 360), RotSpeed = NR(-30, 30), ZOffset = -0.6,
	})
	particle(zone, {
		Name = "Wisps", Color = ColorSequence.new(rgb(190, 110, 255), rgb(230, 40, 90)), LightEmission = 1, LightInfluence = 0,
		Size = NS({ NK(0, 0.25), NK(1, 0) }), Lifetime = NR(1, 1.6), Speed = NR(0.5, 1.2), SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, 1, 0), Rate = 10,
	})
	local hl = Instance.new("Highlight")
	hl.Name = "AuraOutline"
	hl.FillColor = PURPLE
	hl.FillTransparency = 0.88
	hl.OutlineColor = rgb(170, 80, 255)
	hl.OutlineTransparency = 0.1
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Adornee = pick
	hl.Parent = pick
	pick.PrimaryPart = handle
end

folder.Parent = ref
local counts = {}
for _, s in ipairs(folder:GetChildren()) do
	local n = 0
	for _, d in ipairs(s:GetDescendants()) do
		if d:IsA("BasePart") then n += 1 end
	end
	table.insert(counts, s.Name .. "=" .. n)
end
table.sort(counts)
return "PickaxeSamples rebuilt: " .. table.concat(counts, ", ")
