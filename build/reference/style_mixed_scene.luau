--!nocheck
-- 아트 방향 레퍼런스: '섞은 스타일'(로우폴리 모양 + 카툰 색) 예시 장면을
-- ServerStorage.ArtReference.StyleSamples.Mixed에 만든다. 기획안의 '로우폴리·카툰 믹스'에 가장 가까운 샘플(2026-11-08).
-- 광석 바위·크리스탈, 곡괭이, 광석 수레(팔각 바퀴), 각진 나무·소나무, 자갈·풀·꽃. 12x12 스터드 바닥.
-- 물체마다 검은 카툰 테두리(Highlight)가 들어 있고 기본은 꺼져 있다(Enabled=false).
-- 다시 실행하면 지우고 새로 만든다. 로우폴리·카툰 비교 장면은 reference/ 스크린샷으로 남겼다.

local ServerStorage = game:GetService("ServerStorage")
local ref = ServerStorage:FindFirstChild("ArtReference") or Instance.new("Folder")
ref.Name = "ArtReference"
ref.Parent = ServerStorage
local styles = ref:FindFirstChild("StyleSamples") or Instance.new("Folder")
styles.Name = "StyleSamples"
styles.Parent = ref
local old = styles:FindFirstChild("Mixed")
if old then old:Destroy() end

local ORIGIN = Vector3.new(8, 0, -42)
local rad = math.rad
local DIAMOND = CFrame.Angles(rad(45), 0, rad(45))
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local function P(parent, name, size, cf, color, collide)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = collide or false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
local function outline(m)
	local h = Instance.new("Highlight")
	h.Name = "ToonOutline"
	h.Enabled = false
	h.FillTransparency = 1
	h.OutlineColor = Color3.new(0, 0, 0)
	h.OutlineTransparency = 0
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = m
	h.Parent = m
end
local function label(adornee, title, subtitle, offsetY)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Label"
	gui.Size = UDim2.new(9, 0, 2.1, 0)
	gui.StudsOffset = Vector3.new(0, offsetY, 0)
	gui.LightInfluence = 0
	gui.Adornee = adornee
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = rgb(25, 28, 34)
	frame.BackgroundTransparency = 0.2
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.2, 0)
	corner.Parent = frame
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromScale(0.05, 0.08)
	t.Size = UDim2.fromScale(0.9, 0.5)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = title
	t.Parent = frame
	local s = Instance.new("TextLabel")
	s.BackgroundTransparency = 1
	s.Position = UDim2.fromScale(0.05, 0.6)
	s.Size = UDim2.fromScale(0.9, 0.32)
	s.Font = Enum.Font.Gotham
	s.TextScaled = true
	s.TextColor3 = rgb(210, 215, 225)
	s.Text = subtitle
	s.Parent = frame
	gui.Parent = adornee
end

-- 팔레트: 로우폴리 모양은 그대로 두고 색만 카툰처럼 밝게
local C = {
	dirt = rgb(165, 105, 60), grass = rgb(95, 205, 85),
	rock = { rgb(150, 140, 175), rgb(175, 165, 200), rgb(130, 120, 155), rgb(185, 175, 210), rgb(140, 130, 165) },
	crystal = rgb(40, 215, 255), crystalTip = rgb(150, 240, 255),
	wood = rgb(205, 125, 60), grip = rgb(225, 60, 60), steel = rgb(190, 200, 222), steelLight = rgb(230, 236, 248),
	cartBody = rgb(230, 75, 65), cartRim = rgb(255, 205, 60), wheel = rgb(70, 70, 88),
	trunk = rgb(160, 100, 55),
	leaves = { rgb(80, 200, 70), rgb(100, 215, 85), rgb(70, 185, 65), rgb(110, 225, 95) },
	pine = { rgb(60, 175, 75), rgb(85, 200, 90) },
	tuft = rgb(90, 200, 80), flowers = { rgb(255, 120, 170), rgb(255, 220, 70) },
}

local d = Instance.new("Model")
d.Name = "Mixed"
local G = ORIGIN.Y + 1.2
local function at(x, y, z) return Vector3.new(ORIGIN.X + x, G + y, ORIGIN.Z + z) end

local ground = model(d, "Ground")
P(ground, "Dirt", Vector3.new(12.4, 0.8, 12.4), CFrame.new(ORIGIN + Vector3.new(0, 0.4, 0)), C.dirt, true)
local grass = P(ground, "Grass", Vector3.new(12, 0.4, 12), CFrame.new(ORIGIN + Vector3.new(0, 1.0, 0)), C.grass, true)
outline(ground)

-- 각진 광석 바위 + 밝은 크리스탈
local rock = model(d, "OreRock")
local R = at(0.5, 0, -1)
for i, pc in ipairs({
	{ Vector3.new(0, 1.1, 0), Vector3.new(3.0, 2.4, 2.6), Vector3.new(8, 20, -6) },
	{ Vector3.new(-1.1, 0.8, 0.6), Vector3.new(2.0, 1.8, 2.0), Vector3.new(-12, 45, 10) },
	{ Vector3.new(1.2, 0.7, 0.5), Vector3.new(1.8, 1.5, 1.8), Vector3.new(15, -30, 12) },
	{ Vector3.new(0.3, 2.0, -0.3), Vector3.new(1.8, 1.4, 1.6), Vector3.new(-10, 60, 18) },
	{ Vector3.new(-0.4, 0.5, -1.0), Vector3.new(2.2, 1.2, 1.6), Vector3.new(6, -15, -8) },
}) do
	P(rock, "Rock" .. i, pc[2], CFrame.new(R + pc[1]) * CFrame.Angles(rad(pc[3].X), rad(pc[3].Y), rad(pc[3].Z)), C.rock[i])
end
for i, c in ipairs({
	{ Vector3.new(0.2, 2.1, 0.7), 1.6, 18, -10 },
	{ Vector3.new(-0.7, 1.8, 0.9), 1.1, 28, 28 },
	{ Vector3.new(0.9, 1.6, 0.9), 1.2, 22, -35 },
	{ Vector3.new(-1.4, 1.1, 1.2), 0.9, 38, 32 },
}) do
	local cf = CFrame.new(R + c[1]) * CFrame.Angles(rad(c[3]), 0, rad(c[4])) * CFrame.Angles(0, rad(45), 0)
	P(rock, "Crystal" .. i, Vector3.new(0.5, c[2], 0.5), cf * CFrame.new(0, c[2] / 2, 0), C.crystal)
	P(rock, "CrystalTip" .. i, Vector3.new(0.44, 0.44, 0.44), cf * CFrame.new(0, c[2] + 0.02, 0) * DIAMOND, C.crystalTip)
end
outline(rock)

-- 각진 곡괭이(손 크기), 바위에 기대 놓음
local pick = model(d, "Pickaxe")
local rootCF = CFrame.new(at(2.7, 0, 0.9)) * CFrame.Angles(0, rad(-20), rad(32))
local Lh = 2.6
local headCF = rootCF * CFrame.new(0, Lh - 0.22, 0)
P(pick, "Handle", Vector3.new(0.24, Lh, 0.24), rootCF * CFrame.new(0, Lh / 2, 0), C.wood)
P(pick, "Grip", Vector3.new(0.32, 0.75, 0.32), rootCF * CFrame.new(0, 0.48, 0), C.grip)
P(pick, "Socket", Vector3.new(0.46, 0.46, 0.38), headCF, C.steel)
for _, s in ipairs({ -1, 1 }) do
	local cursor = Vector3.new(s * 0.2, 0, 0)
	for i, seg in ipairs({ { 0.62, 0.32, 6 }, { 0.5, 0.24, 22 }, { 0.36, 0.14, 42 } }) do
		local len, thick, a = seg[1], seg[2], rad(seg[3])
		local dir = Vector3.new(s * math.cos(a), -math.sin(a), 0)
		P(pick, "Arm" .. i, Vector3.new(len + 0.04, thick, 0.28), headCF * CFrame.new(cursor + dir * (len / 2)) * CFrame.Angles(0, 0, -s * a), i == 3 and C.steelLight or C.steel)
		cursor += dir * len
	end
end
outline(pick)

-- 빨간 광석 수레, 팔각 바퀴
local cart = model(d, "OreCart")
local cartCF = CFrame.new(at(3.3, 0, 3.0)) * CFrame.Angles(0, rad(-20), 0)
P(cart, "Body", Vector3.new(2.4, 1.0, 1.5), cartCF * CFrame.new(0, 1.05, 0), C.cartBody)
for i, zz in ipairs({ 0.72, -0.72 }) do
	P(cart, "RimZ" .. i, Vector3.new(2.5, 0.18, 0.16), cartCF * CFrame.new(0, 1.58, zz), C.cartRim)
end
for i, xx in ipairs({ 1.18, -1.18 }) do
	P(cart, "RimX" .. i, Vector3.new(0.16, 0.18, 1.6), cartCF * CFrame.new(xx, 1.58, 0), C.cartRim)
end
for i, w in ipairs({ { 0.8, 0.8 }, { -0.8, 0.8 }, { 0.8, -0.8 }, { -0.8, -0.8 } }) do
	local wcf = cartCF * CFrame.new(w[1], 0.38, w[2])
	P(cart, "WheelA" .. i, Vector3.new(0.7, 0.7, 0.18), wcf, C.wheel)
	P(cart, "WheelB" .. i, Vector3.new(0.7, 0.7, 0.18), wcf * CFrame.Angles(0, 0, rad(45)), C.wheel)
	P(cart, "Hub" .. i, Vector3.new(0.26, 0.26, 0.24), wcf * CFrame.Angles(0, 0, rad(45)), C.cartRim)
end
for i, o in ipairs({ { -0.6, 0.1, 0.2, 0.55, C.rock[2] }, { 0.1, 0.15, -0.25, 0.6, C.rock[1] }, { 0.7, 0.1, 0.25, 0.5, C.rock[4] }, { -0.1, 0.35, 0.3, 0.42, C.crystal }, { 0.5, 0.3, -0.2, 0.38, C.crystal } }) do
	P(cart, "Ore" .. i, Vector3.new(o[4], o[4], o[4]), cartCF * CFrame.new(o[1], 1.55 + o[2], o[3]) * CFrame.Angles(rad(20 * i), rad(35 * i), rad(15 * i)), o[5])
end
outline(cart)

-- 각진 나무와 층층 소나무
local tree = model(d, "Tree")
local T = at(-3.6, 0, -3)
P(tree, "Trunk", Vector3.new(0.6, 2.6, 0.6), CFrame.new(T + Vector3.new(0, 1.3, 0)) * CFrame.Angles(0, rad(10), 0), C.trunk)
for i, c in ipairs({
	{ Vector3.new(0, 3.4, 0), Vector3.new(2.6, 2.2, 2.6), Vector3.new(12, 30, -8) },
	{ Vector3.new(-0.9, 3.0, 0.5), Vector3.new(1.8, 1.6, 1.8), Vector3.new(-15, 60, 14) },
	{ Vector3.new(0.9, 3.1, -0.3), Vector3.new(1.7, 1.5, 1.7), Vector3.new(20, -20, 10) },
	{ Vector3.new(0.2, 4.4, 0.2), Vector3.new(1.5, 1.3, 1.5), Vector3.new(-8, 15, 22) },
}) do
	P(tree, "Leaves" .. i, c[2], CFrame.new(T + c[1]) * CFrame.Angles(rad(c[3].X), rad(c[3].Y), rad(c[3].Z)), C.leaves[i])
end
outline(tree)
local pine = model(d, "Pine")
local T2 = at(4.4, 0, -3.8)
P(pine, "Trunk", Vector3.new(0.4, 1.4, 0.4), CFrame.new(T2 + Vector3.new(0, 0.7, 0)), C.trunk)
for i, t in ipairs({ { 1.6, 2.2, 0.9, 45 }, { 2.4, 1.6, 0.8, 20 }, { 3.1, 1.0, 0.7, 60 }, { 3.65, 0.5, 0.55, 10 } }) do
	P(pine, "Tier" .. i, Vector3.new(t[2], t[3], t[2]), CFrame.new(T2 + Vector3.new(0, t[1], 0)) * CFrame.Angles(0, rad(t[4]), 0), C.pine[(i % 2) + 1])
end
outline(pine)

-- 자갈, 풀, 각진 꽃
local deco = model(d, "Deco")
for i, pb in ipairs({ { -1.8, 2.2, 0.6 }, { 1.4, 4.2, 0.45 }, { -4.2, 1.2, 0.7 }, { 4.8, 0.2, 0.5 } }) do
	P(deco, "Pebble" .. i, Vector3.new(pb[3], pb[3] * 0.7, pb[3]), CFrame.new(at(pb[1], pb[3] * 0.25, pb[2])) * CFrame.Angles(rad(15 * i), rad(40 * i), rad(10 * i)), C.rock[(i % 5) + 1])
end
for i, tf in ipairs({ { -2.6, 4.3 }, { -4.8, -0.6 }, { 2.0, -4.6 }, { 0.6, 4.8 } }) do
	for j = -1, 1 do
		P(deco, "Tuft" .. i .. "_" .. j, Vector3.new(0.12, 0.6, 0.3), CFrame.new(at(tf[1] + j * 0.12, 0.25, tf[2])) * CFrame.Angles(0, rad(30 * i), rad(j * 22)), C.tuft)
	end
end
for i, f in ipairs({ { -1.2, 4.4 }, { -4.6, 2.6 }, { 4.6, -1.6 }, { 1.6, 2.4 } }) do
	P(deco, "Stem" .. i, Vector3.new(0.08, 0.5, 0.08), CFrame.new(at(f[1], 0.25, f[2])), rgb(60, 160, 60))
	P(deco, "Flower" .. i, Vector3.new(0.36, 0.36, 0.36), CFrame.new(at(f[1], 0.62, f[2])) * DIAMOND, C.flowers[(i % 2) + 1])
end
outline(deco)
label(grass, "섞은 스타일 (Mix)", "각진 모양 · 밝은 색", 7.6)

d.Parent = styles
local n = 0
for _, x in ipairs(d:GetDescendants()) do
	if x:IsA("BasePart") then n += 1 end
end
return "StyleSamples.Mixed rebuilt: parts=" .. n
