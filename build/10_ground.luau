--!nocheck
-- 10_ground.luau : 존 1 지면 키트 (디자인팀, 웨이브 1 T05)
-- 만드는 것: 구역 바닥 슬랩 3, 문턱 2, 길 17(선분 9 + 이음 원판 8), 패치 흙 원판(활성 패치마다 2부품)
--   + Baseplate 색 OuterGround, Texture 삭제.
-- 부모: Workspace.Zone1.Ground (이 폴더만 지우고 다시 만든다). 부품 예산: 활성 패치 24개면 70, RESERVE_E07_E10 = false(26개)면 74.
-- 높이 사다리(레벨 디자인 §1.2): Baseplate 0, 슬랩 윗면 0.40, 길 0.50, 흙 바깥 0.52, 흙 안쪽 0.56, 문턱 0.56(길 0.50과 겹쳐 깜빡이지 않게 0.06 위).
-- 충돌: 슬랩·문턱만 CanCollide + CanQuery + 태그 Ground. 길과 흙 원판은 충돌·질의·태그 없는 장식(계획 3장 규칙 5).
-- 예비 패치(RESERVE_E07_E10 = true 일 때 E07·E10)는 흙 원판을 만들지 않는다. 복원은 스위치를 false 로 바꿔 이 키트와 60_ore_spawns 를 다시 실행한다.
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 한 번에 실행.

local reservePatches = RESERVE_E07_E10 and LAYOUT.Reserve or {}
local activePatchCount = 0
for _, pt in ipairs(LAYOUT.Patches) do
	if not reservePatches[pt[1]] then activePatchCount += 1 end
end
kitBegin("10_ground", 3 + 2 + 17 + activePatchCount * 2)

local zone1 = zone1Root()
local ground = rebuild(zone1, "Ground", "10_ground")
local GROUND = { collide = true, tag = "Ground" }

-- 1) 구역 바닥 슬랩 (두께 0.4, y 0 ~ 0.4). 슬랩은 폴리곤보다 크고 절벽 아래까지 들어간다(틈 방지)
local slabs = F(ground, "Slabs")
P(slabs, "G1_Grass", Vector3.new(200, 0.4, 167), at(0, 0.2, -39.5), "Grass", GROUND)
P(slabs, "G2_Lime", Vector3.new(148, 0.4, 88), at(0, 0.2, -167), "Lime", GROUND)
P(slabs, "G3_Slate", Vector3.new(212, 0.4, 115), at(0, 0.2, -268.5), "Slate", GROUND)

-- 2) 문턱: 슬랩이 맞닿는 문 중심선(z -123, -211)을 덮는다. 바위 문 56x6, 수정 문 60x6
local sills = F(ground, "Sills")
P(sills, "Sill_RockGate", Vector3.new(56, 0.16, 6), at(0, 0.48, -123), "StoneDark", GROUND)
P(sills, "Sill_CrystalGate", Vector3.new(60, 0.16, 6), at(0, 0.48, -211), "StoneDark", GROUND)

-- 3) 길 (모래, 윗면 0.5, 두께 0.1). 선분마다 직사각 슬랩(길이 + 3 겹침) + 이음 원판. 충돌·질의 없는 장식
local road = F(ground, "Road")
local R = LAYOUT.Road
for i = 1, #R - 1 do
	local a, b = R[i], R[i + 1]
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local len = math.sqrt(dx * dx + dz * dz)
	local mx, mz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
	local cf = CFrame.lookAt(ZONE.Origin * Vector3.new(mx, 0.45, mz), ZONE.Origin * Vector3.new(mx + dx, 0.45, mz + dz))
	P(road, string.format("Road_%02d", i), Vector3.new(LAYOUT.RoadWidths[i], 0.1, len + 3), cf, "Sand")
end
for i = 2, #R - 1 do
	local w = math.max(LAYOUT.RoadWidths[i - 1], LAYOUT.RoadWidths[i])
	D(road, string.format("RoadJoint_%02d", i - 1), w, 0.1, at(R[i][1], 0.45, R[i][2]), "Sand")
end
task.wait()

-- 4) 패치 흙 원판: 바깥 지름 19 x 0.12(윗면 0.52, Dirt), 안쪽 지름 12 x 0.16(윗면 0.56, DirtLight). 세 구역 모두 같은 갈색
local dirt = F(ground, "Dirt")
for _, pt in ipairs(LAYOUT.Patches) do
	if not reservePatches[pt[1]] then
		D(dirt, "Dirt_" .. pt[1] .. "_Outer", 19, 0.12, at(pt[4], 0.46, pt[5]), "Dirt")
		D(dirt, "Dirt_" .. pt[1] .. "_Inner", 12, 0.16, at(pt[4], 0.48, pt[5]), "DirtLight")
	end
end
ground.Parent = zone1
task.wait()

-- 5) Baseplate: 색 OuterGround, Texture 삭제 (위치·크기는 그대로)
local bp = workspace:FindFirstChild("Baseplate")
if bp then
	bp.Color = PAL.OuterGround
	for _ = 1, 16 do -- Texture 를 다 지울 때까지. 반복 상한을 둔다(새 규칙 9): Texture 가 16개를 넘는 일은 없다
		local tex = bp:FindFirstChildOfClass("Texture")
		if not tex then break end
		tex:Destroy()
	end
end

-- 자체 점검
kitEnd()
local bad1 = assertContract(ground)
local bad2 = assertNoExternalAssets(ground)
local hash, count = snapshot(ground)
log("계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, snapshot %s (인스턴스 %d), Baseplate Texture %d", #bad1, #bad2, tostring(hash), count, (bp and bp:FindFirstChildOfClass("Texture")) and 1 or 0)
for i = 1, math.min(#bad1, 8) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad2, 8) do log("  에셋: %s", bad2[i]) end
return table.concat(LOG, "\n")
