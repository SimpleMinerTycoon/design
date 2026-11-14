--!nocheck
-- 90_lighting.luau : 존 1 조명·하늘·대기 키트 (디자인팀, 웨이브 2 T09)
-- 하는 일: 레벨 디자인 §5.2 표 값을 Lighting 속성과 자식(Atmosphere, Sky, Bloom, SunRays, DepthOfField, ColorCorrection)에 쓰고,
--   pcall 로 다시 읽어 표와 대조한다. 다시 실행해도 같은 결과다(ColorCorrection 은 이름을 고정해 하나만 둔다).
-- 하지 않는 것: Lighting.Technology 는 읽지도 쓰지도 않는다(CEO 수동, Q13). LightingStyle·PrioritizeLightingQuality 는 읽어서 보고만 한다(W2-11).
--   Sky 하늘 텍스처는 그대로 둔다. SpawnLocation 색은 30_plaza 가 한다.
-- 실행: lib/00_common + 이 파일을 이어 붙여 Edit 모드에서 한 번 실행한다(data/zone1_layout 은 필요 없다). 반복·대기 없음.

local Lighting = game:GetService("Lighting")
kitBegin("90_lighting", 0)

-- 자식은 클래스로 찾는다(Studio 기본 이름 Atmosphere, Sky, Bloom, SunRays, DepthOfField). 고정 이름 ColorCorrection 의 중복은 하나만 남긴다
local function one(class)
	local found
	for _, c in ipairs(Lighting:GetChildren()) do
		if c.ClassName == class then
			if not found then
				found = c
			elseif c.Name == "ColorCorrection" then
				c:Destroy()
			end
		end
	end
	return found
end
local atmos, sky, bloom, sunrays, dof = one("Atmosphere"), one("Sky"), one("BloomEffect"), one("SunRaysEffect"), one("DepthOfFieldEffect")
local cc = one("ColorCorrectionEffect")
local ccNew = false
if not cc then
	cc = Instance.new("ColorCorrectionEffect")
	ccNew = true
end
cc.Name = "ColorCorrection"
if ccNew then cc.Parent = Lighting end

-- §5.2 표: { 대상, 이름표, 속성, 값 }
local PLAN = {
	{ Lighting, "Lighting", "ClockTime", 13.5 },
	{ Lighting, "Lighting", "Brightness", 3 },
	{ Lighting, "Lighting", "Ambient", rgb(118, 124, 150) },
	{ Lighting, "Lighting", "OutdoorAmbient", rgb(140, 146, 170) },
	{ Lighting, "Lighting", "ColorShift_Top", rgb(255, 244, 214) },
	{ Lighting, "Lighting", "EnvironmentDiffuseScale", 0.5 },
	{ Lighting, "Lighting", "EnvironmentSpecularScale", 0 },
	{ Lighting, "Lighting", "ShadowSoftness", 0.25 },
	{ Lighting, "Lighting", "ExposureCompensation", 0.1 },
	{ atmos, "Atmosphere", "Density", 0.28 },
	{ atmos, "Atmosphere", "Offset", 0.2 },
	{ atmos, "Atmosphere", "Color", rgb(205, 228, 255) },
	{ atmos, "Atmosphere", "Decay", rgb(255, 232, 205) },
	{ atmos, "Atmosphere", "Glare", 0.2 },
	{ atmos, "Atmosphere", "Haze", 0.9 },
	{ sky, "Sky", "StarCount", 0 },
	{ sky, "Sky", "SunAngularSize", 14 },
	{ bloom, "Bloom", "Intensity", 0.45 },
	{ bloom, "Bloom", "Size", 24 },
	{ bloom, "Bloom", "Threshold", 1.8 },
	{ sunrays, "SunRays", "Enabled", false },
	{ dof, "DepthOfField", "Enabled", false },
	{ cc, "ColorCorrection", "Enabled", true },
	{ cc, "ColorCorrection", "Saturation", 0.18 },
	{ cc, "ColorCorrection", "Contrast", 0.06 },
	{ cc, "ColorCorrection", "TintColor", rgb(255, 250, 242) },
}

local function c255(c) return math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) end
local function same(a, b)
	if typeof(a) == "Color3" and typeof(b) == "Color3" then
		local r1, g1, b1 = c255(a)
		local r2, g2, b2 = c255(b)
		return r1 == r2 and g1 == g2 and b1 == b2
	elseif type(a) == "number" and type(b) == "number" then
		return math.abs(a - b) <= 1e-4
	end
	return a == b
end
local function fmt(v)
	if typeof(v) == "Color3" then return string.format("(%d,%d,%d)", c255(v)) end
	if type(v) == "number" then return string.format("%.4g", v) end
	return tostring(v)
end

local bad, readBack = 0, {}
for _, r in ipairs(PLAN) do
	local inst, label, prop, want = r[1], r[2], r[3], r[4]
	local verdict, gotText
	if not inst then
		verdict, gotText = "FAIL", "대상 없음"
		bad += 1
	else
		local okW, errW = pcall(function() inst[prop] = want end)
		local okR, got = pcall(function() return inst[prop] end)
		if not okW then
			verdict, gotText = "FAIL", "쓰기 실패 " .. string.sub(string.gsub(tostring(errW), "[\128-\255]+", "?"), 1, 60)
			bad += 1
		elseif not okR then
			verdict, gotText = "FAIL", "읽기 실패"
			bad += 1
		elseif same(got, want) then
			verdict, gotText = "PASS", fmt(got)
		else
			verdict, gotText = "FAIL", fmt(got)
			bad += 1
		end
		if okR then readBack[#readBack + 1] = label .. "." .. prop .. "=" .. fmt(got) end
	end
	log("%s %s.%s 기대 %s 읽은 값 %s", verdict, label, prop, fmt(want), gotText)
end

-- 읽기 전용 보고(쓰지 않는다): 계획의 ShadowMap 에 해당하는 조합(W2-11)
local okS, style = pcall(function() return Lighting.LightingStyle end)
local okP, prio = pcall(function() return Lighting.PrioritizeLightingQuality end)
log("읽기 전용: LightingStyle = %s, PrioritizeLightingQuality = %s", okS and style.Name or "읽을 수 없음", okP and tostring(prio) or "읽을 수 없음")
if not (okS and style == Enum.LightingStyle.Soft and okP and prio == true) then
	log("[CEO 요청] LightingStyle 이 Soft 가 아니거나 PrioritizeLightingQuality 가 true 가 아니다. 쓰지 않았다. 읽은 값을 위 줄에 적었다")
end

local ccCount = 0
for _, c in ipairs(Lighting:GetChildren()) do
	if c.ClassName == "ColorCorrectionEffect" then ccCount += 1 end
end
table.sort(readBack)
log("조명 §5.2 대조: 항목 %d, 불일치 %d, ColorCorrectionEffect %d개(이름 %s, 새로 만듦 %s), 읽은 값 해시 %08x", #PLAN, bad, ccCount, cc.Name, tostring(ccNew), crc32(table.concat(readBack, ";")))
kitEnd()
return table.concat(LOG, "\n")
